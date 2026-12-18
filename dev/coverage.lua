-- Measures which code of the package the regression tests run: `l3build check -c config-coverage` loads it (see config-coverage.lua).
--
-- `instrument` puts a probe, `\directlua{stridi_cov(<n>)}`, in the unpacked package, in these places:
--   - at the start of each function of the package (\cs_new…:Npn/Nn/cpn/cn, \prg_new…_conditional);
--   - at the start of each T and F branch of each call to a conditional;
--   - at the start of each case of \str_case, \int_case and the others;
--   - at the start of each `.code` key and each `/utils/exec`.
-- \directlua is expandable and expands to nothing, so a probe is safe in expandable code too.
-- Each probe writes its number to coverage.hits the first time that it runs in a test.
-- `report` then lists the probes that no test ran, with their lines in the .dtx.
--
-- NOTE: some code has no probe:
--   - definitions whose code is expanded (:Npe, :cpe), and redefinitions of TikZ internals, which are data that TikZ reads;
--   - `.style` keys, which have no code;
--   - ternaries in fp expressions, the parts of \bool_lazy_…, and the number of times that a loop runs.
-- NOTE: a probe that ran shows that a test ran its code, not that a .tlg checks what the code does.

local coverage = {}

local probe_file = "coverage-probe.lua"
local probes_file = "coverage-probes.tsv"
local skipped_file = "coverage-skipped.tsv"
local hits_file = "coverage.hits"
local report_file = "coverage.txt"

-- The code of each probe: it records the number of the probe, with the name of the test.
local probe_code = [[
local seen = {}
local out = io.open("coverage.hits", "a")
function stridi_cov(n)
  if not seen[n] then
    seen[n] = true
    out:write(tex.jobname, " ", n, "\n")
    out:flush()
  end
end
]]

local function read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("a")
  f:close()
  return s
end

local function write(path, s)
  local f = assert(io.open(path, "wb"))
  f:write(s)
  f:close()
end

-- Tokens with the catcodes of expl3: letters include _, : and @; spaces and comments are dropped.
local function tokenize(src)
  local toks, i, n, line = {}, 1, #src, 1
  local function letter(c) return c:match("^[A-Za-z_:@]$") ~= nil end
  while i <= n do
    local c = src:sub(i, i)
    if c == "%" then
      i = src:find("\n", i, true) or n + 1
    elseif c == "\\" then
      local j = i + 1
      if j <= n and letter(src:sub(j, j)) then
        while j <= n and letter(src:sub(j, j)) do j = j + 1 end
      else
        if src:sub(j, j) == "\n" then line = line + 1 end
        j = j + 1
      end
      toks[#toks + 1] = { kind = "cs", text = src:sub(i + 1, j - 1), s = i, e = j, line = line }
      i = j
    elseif c == " " or c == "\t" or c == "\r" or c == "\n" then
      if c == "\n" then line = line + 1 end
      i = i + 1
    elseif c == "#" then
      local j = i
      while src:sub(j, j) == "#" do j = j + 1 end
      if src:sub(j, j):match("%d") then j = j + 1 end
      toks[#toks + 1] = { kind = "par", text = src:sub(i, j - 1), s = i, e = j, line = line }
      i = j
    else
      local kind = (c == "{" and "bg") or (c == "}" and "eg") or "ch"
      toks[#toks + 1] = { kind = kind, text = c, s = i, e = i + 1, line = line }
      i = i + 1
    end
  end
  return toks
end

local function match_braces(toks)
  local stack, m = {}, {}
  for k, t in ipairs(toks) do
    if t.kind == "bg" then
      stack[#stack + 1] = k
    elseif t.kind == "eg" then
      local o = assert(table.remove(stack), "unbalanced } on line " .. t.line)
      m[o], m[k] = k, o
    end
  end
  assert(#stack == 0, "unbalanced {")
  return m
end

local definers = {}
for _, v in ipairs({ "new", "set", "gset" }) do
  for _, p in ipairs({ "", "_protected" }) do
    for _, np in ipairs({ "", "_nopar" }) do definers["cs_" .. v .. p .. np] = "cs" end
    definers["prg_" .. v .. p .. "_conditional"] = "prg"
  end
end

local cases = {}
for _, b in ipairs({ "str", "int", "tl", "token", "dim", "fp", "cs", "bool" }) do
  cases[b .. "_case"], cases[b .. "_case_e"] = true, true
end

-- Functions whose argument is a conditional, not a call of it.
local not_calls = {
  ["cs_generate_variant:Nn"] = true,
  ["prg_generate_conditional_variant:Nnn"] = true,
  ["cs_new_eq:NN"] = true,
  ["cs_set_eq:NN"] = true,
  ["cs_gset_eq:NN"] = true,
  ["prg_new_eq_conditional:NNn"] = true,
  ["cs_if_exist:NTF"] = true,
  ["cs_meaning:N"] = true,
  ["cs_show:N"] = true,
}

-- Docstrip copies each line of code from the .dtx, with @@ for the prefix: find the line in the .dtx of each line of the .sty.
local function dtx_lines(sty, dtx)
  local function lines(s)
    local t = {}
    for l in (s .. "\n"):gmatch("(.-)\n") do t[#t + 1] = l end
    return t
  end
  local function norm(x)
    x = x:gsub("_@@", "__stridi"):gsub("\\@@", "\\__stridi"):gsub("@@", "__stridi")
    return (x:gsub("%s+", ""))
  end
  local s, d, map, at = lines(sty), lines(dtx), {}, 1
  local nd = {}
  for i, l in ipairs(d) do nd[i] = norm(l) end
  for i, l in ipairs(s) do
    local nl = l:gsub("%s+", "")
    if nl ~= "" then
      for j = at, #d do
        if nd[j] == nl then
          map[i], at = j, j + 1
          break
        end
      end
    end
  end
  return map
end

local function display(name)
  return (name or "top level"):gsub("\\__stridi_", "\\@@_")
end

function coverage.instrument(dir, module)
  local sty = dir .. "/" .. module .. ".sty"
  local src = read(sty)
  local toks = tokenize(src)
  local m = match_braces(toks)
  local probes, inserts, defs, skipped = {}, {}, {}, {}
  local function skip(why, k, name)
    skipped[#skipped + 1] = { why = why, line = toks[k].line, name = name or "\\" .. toks[k].text }
  end

  local function arg(k)
    local t = toks[k]
    if not t or t.kind == "eg" then return nil end
    if t.kind == "bg" then return { s = k, e = m[k], braced = true } end
    return { s = k, e = k, braced = false }
  end

  local function arg_text(a)
    if a.braced then
      return (src:sub(toks[a.s].e, toks[a.e].s - 1):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    local t = toks[a.s]
    return t.kind == "cs" and "\\" .. t.text or t.text
  end

  local function add(a, kind, name, detail)
    local id = #probes + 1
    probes[id] = { kind = kind, name = name, detail = detail or "", line = toks[a.s].line }
    local code = "\\directlua{stridi_cov(" .. id .. ")}"
    if a.braced then
      inserts[#inserts + 1] = { pos = toks[a.s].e, seq = #inserts, text = code }
    else
      inserts[#inserts + 1] = { pos = toks[a.s].s, seq = #inserts, text = "{" .. code }
      inserts[#inserts + 1] = { pos = toks[a.s].e, seq = #inserts, text = "}" }
    end
  end

  -- Definitions: a probe at the start of the code of each function of the package.
  for k, t in ipairs(toks) do
    local base, sig = t.text:match("^(.-):(.*)$")
    local family = t.kind == "cs" and base and definers[base]
    if family then
      local name = arg(k + 1)
      local first, rest = sig:sub(1, 1), sig:sub(2)
      local params = rest:sub(1, 1) == "p"
      if params then rest = rest:sub(2) end
      if name and (first == "N" or first == "c") and (rest == "n" or rest == "e" or rest == "x" or rest == "nn") then
        local j = name.e + 1
        if params then
          while toks[j] and toks[j].kind ~= "bg" do j = j + 1 end
        end
        if family == "prg" then j = m[j] + 1 end
        local body = arg(j)
        local fname = arg_text(name)
        if body and body.braced then
          defs[#defs + 1] = { s = body.s, e = body.e, name = fname }
          if rest:sub(-1) ~= "n" then
            skip("definitions with expanded code", k, fname)
          elseif not fname:find("__stridi_", 1, true) then
            skip("redefinitions of code of others", k, fname)
          else
            add(body, "function", fname)
          end
        else
          skip("constructs that the scanner can't read", k)
        end
      else
        skip("constructs that the scanner can't read", k)
      end
    end
  end

  local function enclosing(k)
    local best
    for _, d in ipairs(defs) do
      if d.s < k and k < d.e and (not best or d.s > best.s) then best = d end
    end
    return best and best.name
  end

  -- Calls: a probe at the start of each branch and of each case.
  for k, t in ipairs(toks) do
    if t.kind == "cs" then
      local base, sig = t.text:match("^(.-):(%a*)$")
      local prev = toks[k - 1] and toks[k - 1].kind == "cs" and toks[k - 1].text
      local prev2 = toks[k - 2] and toks[k - 2].kind == "cs" and toks[k - 2].text
      local argument = (prev and not_calls[prev]) or (prev2 and prev2:match("_eq:NN$"))
      if base and not argument then
        local branches
        if sig:sub(-2) == "TF" then
          branches = "TF"
        elseif sig:sub(-1) == "T" or sig:sub(-1) == "F" then
          branches = sig:sub(-1)
        end
        local fn = enclosing(k)
        if cases[base] then
          local value = arg(k + 1)
          local list = arg(value.e + 1)
          local j = list.s + 1
          while j < list.e do
            local key = arg(j)
            local code = arg(key.e + 1)
            add(code, "case", fn, "{" .. arg_text(key) .. "} of \\" .. t.text)
            j = code.e + 1
          end
          j = list.e + 1
          for b in (branches or ""):gmatch(".") do
            local a = arg(j)
            add(a, b, fn, "\\" .. t.text)
            j = a.e + 1
          end
        elseif branches and sig:sub(1, #sig - #branches):find("[wpD]") then
          skip("constructs that the scanner can't read", k)
        elseif branches then
          local j, ok = k + 1, true
          for _ = 1, #sig - #branches do
            local a = arg(j)
            if not a then ok = false break end
            j = a.e + 1
          end
          for b in branches:gmatch(".") do
            local a = ok and arg(j)
            if not a then
              skip("constructs that the scanner can't read", k)
              break
            end
            add(a, b, fn, "\\" .. t.text)
            j = a.e + 1
          end
        end
      end
    end
  end

  -- Keys: a probe at the start of each `.code` and each `/utils/exec`.
  local at = {}
  for k, t in ipairs(toks) do at[t.s] = k end
  local function brace_after(p)
    local q = src:find("%S", p)
    if src:sub(q, q) ~= "=" then return nil end
    q = src:find("%S", q + 1)
    return src:sub(q, q) == "{" and at[q] or nil
  end
  local p = 1
  while true do
    local s, e = src:find("/.code", p, true)
    if not s then break end
    local after = e + 1
    if src:sub(after):match("^~%d~args") then after = after + 7 end
    local k = brace_after(after)
    if k then
      local b = s
      while b > 1 and not src:sub(b - 1, b - 1):match("[%s,{}=]") do b = b - 1 end
      add(arg(k), "key", (src:sub(b, s - 1):gsub("~", " ")))
    end
    p = e + 1
  end
  p = 1
  while true do
    local s, e = src:find("/utils/exec", p, true)
    if not s then break end
    local k = brace_after(e + 1)
    if k then add(arg(k), "exec", enclosing(k), "/utils/exec") end
    p = e + 1
  end

  -- Insert the probes, and load their code first.
  table.sort(inserts, function(a, b) return a.pos < b.pos or (a.pos == b.pos and a.seq < b.seq) end)
  local out, last = { "\\directlua{dofile(\"" .. probe_file .. "\")}\n" }, 1
  for _, ins in ipairs(inserts) do
    out[#out + 1] = src:sub(last, ins.pos - 1)
    out[#out + 1] = ins.text
    last = ins.pos
  end
  out[#out + 1] = src:sub(last)
  write(sty, table.concat(out))
  write(dir .. "/" .. probe_file, probe_code)

  local map = dtx_lines(src, read(module .. ".dtx"))
  local rows = {}
  for id, pr in ipairs(probes) do
    rows[#rows + 1] = table.concat({ id, pr.kind, map[pr.line] or "?", display(pr.name), pr.detail }, "\t")
  end
  write(dir .. "/" .. probes_file, table.concat(rows, "\n") .. "\n")
  rows = {}
  for _, sk in ipairs(skipped) do
    rows[#rows + 1] = table.concat({ sk.why, map[sk.line] or "?", display(sk.name) }, "\t")
  end
  write(dir .. "/" .. skipped_file, table.concat(rows, "\n") .. "\n")
  return 0
end

function coverage.report(dir, module)
  local f = io.open(dir .. "/" .. probes_file, "rb")
  if not f then return end
  local probes = {}
  for l in f:lines() do
    local id, kind, line, name, detail = l:match("^(%d+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
    probes[tonumber(id)] = { id = tonumber(id), kind = kind, line = tonumber(line) or 0, name = name, detail = detail }
  end
  f:close()
  local hit, tests = {}, {}
  local h = io.open(dir .. "/" .. hits_file, "rb")
  if h then
    for l in h:lines() do
      local job, id = l:match("^(%S+) (%d+)$")
      if job then
        hit[tonumber(id)], tests[job] = true, true
      end
    end
    h:close()
  end
  local ntests = 0
  for _ in pairs(tests) do ntests = ntests + 1 end

  local groups = {
    { "functions", { ["function"] = true } },
    { "branches", { T = true, F = true, case = true } },
    { "keys", { key = true, exec = true } },
  }
  local lines = { "Coverage of the package by " .. ntests .. (ntests == 1 and " test file" or " test files") .. ", on LuaTeX:" }
  local all, allhit = 0, 0
  for _, g in ipairs(groups) do
    local n, nh = 0, 0
    for id, pr in ipairs(probes) do
      if g[2][pr.kind] then
        n = n + 1
        if hit[id] then nh = nh + 1 end
      end
    end
    all, allhit = all + n, allhit + nh
    lines[#lines + 1] = string.format("  %-10s %4d / %4d  %5.1f%%", g[1], nh, n, n > 0 and 100 * nh / n or 100)
  end
  lines[#lines + 1] = string.format("  %-10s %4d / %4d  %5.1f%%", "all", allhit, all, all > 0 and 100 * allhit / all or 100)

  local missed = {}
  for id, pr in ipairs(probes) do
    if not hit[id] then missed[#missed + 1] = pr end
  end
  table.sort(missed, function(a, b) return a.line < b.line or (a.line == b.line and a.id < b.id) end)
  if #missed > 0 then
    lines[#lines + 1] = ""
    lines[#lines + 1] = "No test runs this code (line of " .. module .. ".dtx, what, where):"
    for _, pr in ipairs(missed) do
      local what
      if pr.kind == "function" then
        what = "the function " .. pr.name
      elseif pr.kind == "key" then
        what = "the key " .. pr.name
      elseif pr.kind == "case" then
        what = "case " .. pr.detail .. ", in " .. pr.name
      elseif pr.kind == "exec" then
        what = "/utils/exec, in " .. pr.name
      else
        what = pr.kind .. " branch of " .. pr.detail .. ", in " .. pr.name
      end
      lines[#lines + 1] = string.format("  %5d  %s", pr.line, what)
    end
  end
  -- What has no probe, so that new code without probes doesn't hide in the totals.
  local skipped, order = {}, {}
  local sf = io.open(dir .. "/" .. skipped_file, "rb")
  if sf then
    for l in sf:lines() do
      local why, line = l:match("^([^\t]*)\t([^\t]*)\t")
      if why then
        if not skipped[why] then
          skipped[why] = {}
          order[#order + 1] = why
        end
        table.insert(skipped[why], line)
      end
    end
    sf:close()
  end
  if #order > 0 then
    lines[#lines + 1] = ""
    lines[#lines + 1] = "No probe in these (lines of " .. module .. ".dtx):"
    for _, why in ipairs(order) do
      lines[#lines + 1] = string.format("  %s: %s", why, table.concat(skipped[why], ", "))
    end
  end
  local text = table.concat(lines, "\n") .. "\n"
  write(dir .. "/" .. report_file, text)
  print("\n" .. text)
  print("This report is also in " .. dir .. "/" .. report_file .. ".")
end

return coverage

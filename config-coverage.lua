-- `l3build check -c config-coverage`: run the regression tests on LuaTeX, with a probe in each function and branch of the package, then list the code that no test runs (see dev/coverage.lua).
-- The logs must still match the .tlg files, so the check also shows that the probes change nothing.

local coverage = dofile("dev/coverage.lua")

checkengines = { "luatex" }

-- NOTE: l3build calls this after it copies the unpacked package into testdir, which it sets to build/test-config-coverage after this file.
function checkinit_hook()
  return coverage.instrument(testdir, module)
end

local check = target_list.check.func
target_list.check.func = function(names)
  -- NOTE: with --rerun, l3build keeps testdir, so clear the probes that ran before.
  os.remove(testdir .. "/coverage.hits")
  local errorlevel = check(names)
  coverage.report(testdir, module)
  return errorlevel
end

-- NOTE: the probes need LuaTeX, and the .tlg files come from the package without them.
target_list.save.func = function()
  print("Save the .tlg files with the default configuration: l3build save <test>")
  return 1
end

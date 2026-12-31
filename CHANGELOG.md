# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Open the manual with a tutorial, in place of its first example: two pages that draw one diagram, the map that takes x to h(f(x), g(x)), one step at a time. The rest of the manual follows as the reference, and the manual has a table of contents.
- Add a gallery to the manual, between the tutorial and the reference: fifteen diagrams with their code, from the zigzag equation to the wiring of the fast Fourier transform. Each one shows something that the tutorial leaves out, such as coordinates, other shapes, a boundary as a box, two kinds of wires on one boundary, feedback, or wires in a loop.
- Rewrite the section of the manual on boundaries, which now holds all that the manual says of them. A table shows the ways to choose the boundary of a `\wires`, each key has a short entry with an example, `use boundary` and `boundary=none` included, and the example of `same boundary` shows what the key does: it drew the same picture without it.
- Rewrite the section of the manual on wires in the same form: a table shows what an item of `\wires` can be, from one wire to nested groups, and the rules have labels in the margin. A new example shows `bend left`, `out` and `in`, and the one on keys shows how they add up from the call to a group to a wire.
- Rewrite the section of the manual on anchors left out: a table of what each end gets, with and without a flow, replaces a list of four steps. It said that a wire from the `apex` of a triangle turns to the flow: this holds only where the `apex` points at a slant.
- Give ports a section of their own in the manual, after the one on boxes. It has a table of the two orders of ports, and the shapes that can have ports, by the library of TikZ that they need. The example of ports on a hexagon says which library to load: it failed if copied alone.
- Print the implementation as a PDF of its own, `string-diagrams-code.pdf`. The manual, `string-diagrams.pdf`, goes from 123 pages to 32.
- **Breaking:** give a box the shape `rectangle`, and remove the shape `string diagrams box`, which was a copy of it: write `shape=rectangle` in place of `shape=string diagrams box`. The `box` key works as before, but `every rectangle node` now reaches boxes too, as it reaches any other rectangle (#42).

### Fixed

- Expand the end of a wire as a whole, as TikZ does with a coordinate, so that a macro, as the variable of a `\foreach`, can hold the node and the anchor together: with `\s` set to `f.north`, `\draw (g.south) to[wire] (\s);`, `\wires{ g.south = \s }` and `\wires{ \s = g.south }` gave "Wire end `\s' is on a node that doesn't exist", since the package looked for the dot before it expanded `\s`. A macro that holds only a node or only an anchor worked already, except `@` where a call has to recognize it, as in `\wires{ f = \s }`. The errors about a wrong end now show the value of the macro, not its name.
- Find the boundary of a call when a style in its keys names it, as `\wires[boundary={mystyle}]{ f.south = @.south }` with `mystyle/.style={draw, name=B}`, or when `name/.expanded` does: the loose ends of the call gave "Wire end `@.south' is on a node that doesn't exist", and a call with `same boundary` after it was an error too, since the package read only a `name` written in the keys themselves.
- Let a wire start at a coordinate without an anchor, as it can end at one: with `\coordinate (i) at (0,1.2);`, `\wires{ i = f.north }`, `\wires{ f = i, i = @ }` with a `wire flow`, `\draw (i) to[wire] (f.north);` and `\path (i) edge[wire] (f.north);` gave "Wire end `i.center' is not on the border of its node", since TikZ gives a coordinate at the start of a path as its point, and the package took that for its `center` (#40).
- Keep loose ends apart that leave alike, side by side: in a tall diagram, two copies wired to `@.north` by their `west` both ended at the corner of the boundary, at one point, with no message. An end that leaves its node aslant, or along the side, now comes closer to the corner as its drift grows, and never gets there, so all such ends move a little: the fork of a single copy gets narrower. Its wire no longer swings past its end and back, unless the wire sets a looseness or a distance. In a rotated picture without `transform shape`, a loose end that leaves straight now ends straight across from its node: it ended up to 6pt beside it (#41).

## [0.7.0] - 2026-12-22

### Changed

- Rotate, mirror and scale a boundary with its picture under `transform shape`, as TikZ does with every other node: the boundary fits its nodes in the frame of the picture, so its sides keep their names along the picture, and loose ends reach them straight. TikZ's `fit` makes every node upright on the page, so the boundary stayed upright while its nodes rotated, and loose ends went to its sides on the page, through the boxes. This holds for every boundary: of a call, made by hand, and with a `fit` of one's own; one around the picture so far goes around the four corners of the picture so far. Under `transform shape`, the margins of a boundary now scale with the picture, as the inner sep of every node does there (#24).
- Read the other end of a wire by the name of its anchor, in the frame of its node, when the package picks a bare end across from it: on a rotated or mirrored node, `f.north.1 = g` reaches the south side of `g`, and `f.north east = g` reaches `g.south west`, as on a node that isn't rotated. The package took the side that faced the way the anchor was drawn, so rotating a node moved the far ends of its wires, and in a rotated picture `g = @.north` was an error, since the north of the boundary counted as a slant. So the `apex` of a triangle rotated with `rotate` points east, as in the frame of the triangle, and a bare end across from it takes its west side: `shape border rotate` turns the apex in that frame (#24).
- Without a flow, aim an end without anchor at the opposite of a corner or an angle that the wire leaves at a slant: `f.north east = g` reaches `g.south west`, and `s.60 = g` reaches `g.240`. The end took the side that the axis separating the two ends more gave, so a small move of `g` near a diagonal changed it (#27). With a flow, such a wire still turns to the axis of the flow. Between a node and one that holds it, as `f.north east = @`, such a wire without a flow is now an error that asks for an anchor or a flow, as a bare wire there is: the positions of the two nodes give no direction, and a corner of the boundary would join the loose ends that reach it.
- Make a wire between a node and one that holds it, with no anchors and no flow, as the loose end `@ = f`, an error that asks for an anchor or a flow. The package took its direction from the centers of the two nodes, but such a wire runs from the inner node out to the border, so `@ = f, f = @` put both loose ends of `f` on one side, and `@ = f, f = g, g = @` ran them through the other box (#27). The error replaces the one for two bare ends on nodes with the same center, which only such wires reached.
- Draw the wires and ports of nodes other than plain boxes faster: a page of 40 shaped nodes with ports and 144 wires takes about 37% less time, since the package squares numbers by products, not by powers, which l3fp computes through exponentials and logarithms.
- Read the list of wires of `\wires` faster: the package tests a name for a group with a regular expression only when its string holds a comma, an equals sign or a brace, which a name nearly never does.
- Draw wires faster: the test of whether the picture turns, mirrors or scales unevenly, which a wire runs several times, keeps its answer for the transformation it saw last.
- Add a pitfall of TikZ to the manual: a picture inside a node on a wire, as a `\tikz` in its label, takes the keys of the wire, so its `to` paths become wires; draw it in a box first, with `\savebox`.
- Show in the manual how to draw an arrow in the middle of a wire: two styles on the `decorations.markings` library of TikZ, `->-` and `-<-`, where the last one on a wire wins. The tip points the way the wire runs, from the end before `=` to the end after it. The package has no key for it (#20).

### Fixed

- Say in the manual how to rotate or mirror a diagram: with `transform shape`, its nodes, the names of their anchors, their ports and its boundaries rotate or mirror with the picture, so the diagram draws as the same diagram; without it, TikZ keeps the nodes upright, so the names of their anchors stay on the page. This replaces the known limitation that asked for an anchor on every end of a wire in a rotated or mirrored picture. The manual also says that a mirrored node reverses the order of its ports on the page (#24).
- Correct the manual on wires that turn back: a wire to a target behind the flow, and a wire between opposite sides of one node, as the feedback loop `f.north.1 = f.south.1` or the bare `f = f` with a flow, go back through their nodes, not round them. The manual's way to send such a wire round, `f = [out=60, in=120, looseness=2.5] f`, was an error without a flow: the manual now gives angles to a wire with anchors, as in `f.north.1 = [out=45, in=-45, looseness=4] f.south.1`, and shows such a feedback loop in an example, or anchors on one side of two nodes, as in `f.east = g.east` (#28).
- Stop a loose end that leaves its node slanted, as from `f.north east`, at the corner of the side of the boundary that it reaches, as `north east` for `@.north`, on a boundary of any shape, as on a rectangle: on a disk, an ellipse or a polygon, such a loose end from a node in the outer half drifted past the shape to its east or west point, beside the node, and its wire looped (#39). Ends that drifted past such a corner without a loop, as on a rounded rectangle or a diamond, stop there too.
- Say in the manual that "the call on line N" in the error for a port beyond a count that a call gave is the line where that call ends.
- Say in the manual that only a wire to `@` warns about a node outside the boundary of its call, not a wire to the boundary by its name.
- Keep a shading or a pattern from the styles for all the nodes of a picture, such as `every node/.style={top color=red}`, off a boundary, as their strokes and fills already are: the boundary of each call was shaded over its diagram, and hid its boxes.
- Keep the calls of a picture inside a node, as a `\tikz` in a label, apart from those of the picture around it, as TikZ keeps its bounding box apart: such a call made the next `same boundary` of the picture around it an error, "no call comes before it in this picture", and made the call that drew the label warn again about a node outside its boundary.
- Expand the values of the keys of the package when they are given, as TikZ expands names, so that the variable of a `\foreach` works there: `ports={\s=2}` named no side, and then broke every later port `north.2` of the document with "Undefined control sequence"; `port order=\o`, `wire flow=\f`, `box math=\v` and `same boundary=\v` were errors that quoted the variable; and `beside` or `beyond` in `label={[beside]\s.1:…}` or a `pin` did nothing.
- Keep the labels and pins of a node, and whether it is a boundary, with the node, not with its name: in a pic or a `\foreach` that names its box `f` each time, the boundary of each call went around the labels of every earlier `f` too, a call that named a node by its `alias` left its labels out, and a box made after a boundary of the same name was taken for a boundary.
- Say in the manual that a boundary without a name, from `boundary={…}` on a call, also goes to the calls with `same boundary` after it, not to its call only.
- Correct the manual on wires across the boundary beside a box: the boundary of a call goes around a `\coordinate` that the call wires, so the example uses one. Only a boundary around the picture so far, as one made by hand, can miss it.
- Correct the pitfall of nodes on a path in the manual: after a node, the next edge starts at that node, but a `to` starts at the coordinate before it.
- Say in the manual that a label at a port of a boundary, as in `boundary={ports={north=1}, label=north.1:$A$}`, needs `ports` in the keys of the boundary too: the call counts the ports of its boundary only after it makes it.
- Correct the manual on tagged PDF: without `alt`, LaTeX marks the drawing of a picture as decoration, but tags the texts of its nodes, as the labels of boxes and wires. The manual now also gives the `artifact` key, which marks all of the picture as decoration.
- Correct the manual on sides at 45 degrees: only a side that rises to the right, as the north west side of a diamond, has no reading order, so two ports on it are an error; a side that falls to the right reads from top left to bottom right.
- Start every `edge[wire]` of a path at the coordinate before it, as in `\path (B.north.1) edge[wire] (c.north.1) edge[wire] (d.north.1);`: when `B` held the targets, the second edge could start on the north side of `B` right above `d`, since the `wire` key took `B.north`, an anchor that it had resolved for itself, for the start. A wire right after one that reaches a side straight across now always starts at a point, which is an error, as it was unless the point lay at the anchor of the side.
- Keep the `ports` of a node away from the nodes inside it: the nodes in the cells of a `\matrix[ports={north=2}]`, or in a picture in the text of a node with ports, took those ports, so a box there got ports it wasn't given, and a dot gave the error "Node … gets no ports on `north'".
- Take the vertical axis on an exact diagonal for every wire that takes its side from the axis that separates its two ends more. Without a flow, `f = g` reached the south side of `g`, but from an anchor without an opposite, as in `f.side 5 = g` on a regular polygon, the wire reached the west side of `g`: it now reaches the south side too. A wire from a corner of a square or round boundary to the boundary itself, as `@.north east = @`, is on an exact diagonal too, so it now reaches the south side, not the west side.
- Expand the anchor of the target of a wire, as TikZ does, so that the variable of a `\foreach` works there as the anchor written out does: with `\s` set to `north`, `f.north east = @.\s` in `\wires` and `\path (f.north) edge[wire] (B.\s);` to a boundary `B` ran to the middle of its side, not straight across, and with `\s` set to `north east`, `g = f.\s` took the west side of `g`, not its `south west` corner. The errors about an anchor that the target lacks, or that is off the border, quoted the variable, and now show its value.
- Draw diagrams before `\begin{document}`, as in a box saved in the preamble with `\sbox`, and in `\AtBeginDocument`: one plain wire gave about 65 low-level errors of TeX, and a wire at a port gave "Node … has no port north.1", since the package runs its code with the hooks of LaTeX on commands of pgf and TikZ, which LaTeX adds only as the document begins.

## [0.6.0] - 2026-12-19

Wires now attach to nodes of any shape of TikZ, at any anchor on their border, and leave it square, on rotated nodes too. The new `ports` key opens ports on the sides of boxes and of many other shapes, and calls of `\wires` count the ports they use. So boxes need no counts, and the counts of `box`, as in `box=1/0/1/0`, are gone: an error says what to write instead. Boundaries of any shape now hold their nodes.

### Added

- Let wires start and end at any anchor on the border of a node, of any shape of TikZ: an angle, as in `s.30`, or an anchor of the shape, as the `apex` of an `isosceles triangle`. A wire leaves the border square, and leaves a corner along the line halfway between its two sides (#19).
- Add the `ports` key, which opens ports on the sides of a node of a shape that the package knows: a box, a rectangle, a diamond, a regular polygon, a star, an isosceles triangle, a trapezium, a kite, a semicircle, a circular sector up to 180 degrees, a chamfered rectangle, a cylinder or a dart. Name a side by any anchor on it, as in `ports={north=3, side 4=2}`, and refer to a port by any anchor of its side and its number, as in `h.side 4.1`. Ports run in reading order along each side, as on boxes before (see `port order`). A curved side, as the arc of a semicircle, spreads its ports along its length. `ports` works on a node only: on a picture or a scope it would reach every node, dots and boundaries included, so it is an error there. Several `ports` keys on one node add up, as those of `label` do: a side named again takes the later count, and a count of 0 closes a side. A node can be placed by one of its own ports, and a boundary can have them (#25).
- Let a call of `\wires` give a count to each side whose ports it uses, if the side has none: the highest number of a port of that side in the call. So boxes that `\wires` wires need no counts of ports, as `box=2/0/1/0` gave them before. A count never changes once given, and outside `\wires`, as in a label of a port or a `to[wire]`, a port needs one already (#25, #29).
- Add the `port order` key, which sets how the ports of each side run. With `reading`, the default, they run from left to right, or from top to bottom on a side that faces more east or west than north or south, so that opposite sides run the same way. A curved side takes the line between its two corners. A side at 45 degrees, as a side of a diamond, has no reading order: two ports or more on it are an error, and run counterclockwise. With `counterclockwise`, the ports of every side run counterclockwise. The order follows the frame of the node, and a node keeps the order in force when it is made (#30).

### Changed

- Take the directions of wires from the border of their nodes as drawn, in place of the names of their anchors. Sides, corners and ports of boxes and dots give the same wires as before. Wires now leave rotated nodes square to their sides, and leave their anchors as drawn in rotated and mirrored pictures; there, bare ends and the flow still go by the frame of the picture. In a picture scaled more along one axis than the other, a wire now leaves a corner at 45 degrees on the page, as drawn.
- Report a wire end that is off the border of its node, such as `center`, with "Wire end … is not on the border of its node", in place of "… is not on a side".
- Let a loose end to a side of a boundary that isn't a rectangle, such as a disk, reach its border straight across, in place of stopping at the rectangle between its `south west` and `north east` anchors.
- Tell whether a node holds another by its border, in place of the rectangle between its `south west` and `north east` anchors, unless it is a box or a rectangle that isn't rotated, mirrored or scaled unevenly. A disk, a triangle or a boundary of any other shape now holds the nodes inside it: a node near its edge no longer gets "not inside the boundary", its wires to the boundary no longer face out, and a bare end to it is no longer an error. In rotated and mirrored pictures, boundaries now hold their nodes too, so loose ends reach their sides from inside. The node held still counts by that rectangle.
- Report a port that a node lacks with why: "Node … has no port …, since its ports gave that side 2: give it more, as in ports={north=3}", or "… since the call on line 12 gave that side 1" for a count that a call gave, "… since that side has no count of ports", or "… since `north' is at a corner, not on a side", in place of "Box … has no port …, since its … side has …". For a port of `@`, the error also names the boundary, as in "Node `@' (boundary `B') has no port …", unless the boundary has no name.
- Let a loose end drift along its side the way its wire leaves, as a loose end from a corner does, also from an angle, a node of another shape or a rotated node: from `s.330` it no longer turns back to the middle of the side, and from a port of a rotated box it no longer goes straight across.

### Removed

- **Breaking:** remove the counts of ports from the `box` key, and the `box ports` keys with their long names: open ports with the `ports` key, on the sides that have them. Write `box, ports={north=1, south=1}` for `box=1/0/1/0`, and `ports={north=1, south=1}` on a boundary, or leave the counts out where calls of `\wires` give them. A value of `box`, or a `box ports` key, is now an error that says what to write. For all the boxes of a picture or a scope, set `ports` in `every box`: `ports` works on a node only, where `box ports` also worked on a picture or a scope (#25, #29).

### Fixed

- Report a port of a box that no box before it had, such as the first `north.1` of a document asked of a box without ports, with the error of the package, in place of the error of pgf about an unknown function `north`.
- Place the ports of boxes exactly: at -40pt, not -40.00122pt.
- Read the value of `same boundary`: `same boundary=false` leaves the call its own boundary, in place of sharing the one of the call before, and a value other than `true` or `false` is an error, "same boundary is true or false, not `<value>', so it is left as it was" (#36).
- Report `boundary` on a picture, a scope or a path, as in `\begin{tikzpicture}[boundary=none]`, with an error that says where to write it, in place of making every node in it a boundary. A value of `boundary` on a node, which it dropped, is an error too, and the node is still a boundary (#31).
- Say in the manual that the `wire` key counts no ports, and that `ports` takes anchors only, not the directions `up`, `right`, `down` and `left` of `wire flow` (#29).
- Correct the manual on `beside`: on a wire, it puts the label of a port to the left of the wire as the wire runs, as `auto` does, and in the label of a box, to the left of a wire leaving the port. The manual said the second for both, which isn't so for a wire that enters the box (#32).

## [0.5.0] - 2026-11-26

Each call of `\wires` now has a boundary of its own, around its nodes, so the two sides of an equation get loose ends of their own. A boundary is a node of TikZ: make one by hand, share it between calls, give it ports, or style all of them with `every boundary`. Wires now also work inside pics, boxes work in tagged PDF, and loading the package no longer slows down TikZ pictures.

### Added

- Add the `boundary` key, which makes a boundary by hand, as in `\node[boundary] (B) {};`: a node around the picture so far, unless `fit` says otherwise, with the margins of loose ends as its `inner xsep` and `inner ysep`. On it, `box` gives ports only, without stroke, padding or math. Wires drawn by hand reach it by its name, and a wire from it to itself crosses it. It needs a name.
- Let a call of `\wires` choose its boundary, which is `@` inside the call: `boundary={…}` makes one around the nodes of the call and their labels and pins, with these keys, and stays with the call unless its keys name it; a `fit` in the keys replaces the nodes of the call; `use boundary=B` uses one made before; `boundary=none` uses none, so the picture gets no margins for loose ends. An error about the boundary of a call leaves out its loose ends and draws its other wires, and a node wired to a boundary that doesn't hold it gets a warning.
- Add the `same boundary` key: `\wires[same boundary]{…}` uses the boundary of the call before it in the same picture, whatever that was, so that several calls can style the wires of one diagram and keep their loose ends on the same lines. A call takes one of `boundary`, `use boundary` and `same boundary`, and `same boundary` on the first call of a picture is an error.
- Add the `every boundary` style, which `boundary` applies after its own keys: set it to style all the boundaries of a picture, a scope or the document, those of the calls of `\wires` included, as in `every boundary/.style={draw, dashed}`, or to set their margins with `inner xsep` and `inner ysep`.
- Add the `box math` key, which sets whether the labels of boxes are in math mode: `box math=false`, on a box, a scope or a picture, gives labels in text, as in `\node[box, box math=false] {whisk};`. Labels are in math mode unless you set it, as before.
- Add the `every box` style, which `box` applies after its own keys: set it to style all the boxes of a picture, a scope or the document, as in `every box/.style={rounded corners, box math=false}`. It doesn't apply to a boundary.
- Add long names for the keys: each one is also under `string diagrams/`, as in `string diagrams/box`, `string diagrams/dot` and `string diagrams/box ports north`. The short names are now styles that call them, and the package itself uses the long names only: if a package or a style of yours takes `dot`, say, `\wires` still works, and `string diagrams/dot` still gives the dot of this package.

### Changed

- **Breaking:** give each call of `\wires` a boundary of its own, around the nodes it mentions and their labels and pins, as `boundary` alone does. Calls without boundary keys shared the boundary of the picture, which the first of them made around the picture so far: now calls on separate nodes get separate boundaries, as the two sides of an equation need, and a node drawn after a call is no longer outside the boundary of the next one. A call that mentions no node gets a boundary around the picture so far. For calls that should share a boundary, so that their loose ends line up, give the later calls `same boundary`, or make the boundary by hand after the nodes, as in `\node[boundary] (B) {};`, and give each call `use boundary=B`.
- **Breaking:** make `@` the boundary of the call inside `\wires`, and nothing outside it: a wire drawn by hand, as in `\draw (f.north) to[wire] (@.north);`, no longer reaches the boundary after a call, and a node of your own named `@` keeps its name outside the calls.
- Require LaTeX 2023-11-01 and expl3 2024-02-20 or later, the versions of TeX Live 2023, in place of LaTeX 2023-06-01 and expl3 2023-06-05: the tests now run on the final TeX Live of 2023, 2024 and 2025, and the older versions were never tested.
- Keep the port counts of boxes in the long names of the `box ports` keys: `\pgfkeysvalueof{/pgf/box ports north}` no longer gives a count, and `\pgfkeysvalueof{/tikz/string diagrams/box ports north}` does. Setting the keys works as before.
- Make the margins of the boundary paddings, as on TikZ's own frame around a picture, so that they no longer scale with the picture: in a scaled picture, loose ends keep their length.
- **Breaking:** put the `box ports` keys under `/tikz/`, as all the other keys, in place of `/pgf/`: in the keys of a picture or a node they work as before, but `\pgfset{box ports=…}` and the full path `/pgf/box ports` no longer find them.
- **Breaking:** name the shape of a box `string diagrams box`, in place of `box`, so that it can't collide with a shape of another package: the `box` key works as before, and `shape=box` no longer gives a box. The macros that a box saves its port counts in have internal names too, in place of `\portsnorth` and the like.
- Open the manual with what the package does and a first diagram, before the keys of boxes.
- List what the package doesn't handle in a section of the manual of its own, "Known limitations", apart from the pitfalls of TikZ: rotated and mirrored pictures, wire ends that are shifted or computed, nodes that aren't rectangles around other nodes, wires in a row, feedback loops, nodes drawn late and scaled pictures.
- Remove the change history from the manual: this file is the only one.

### Fixed

- Keep the styles for all the nodes of a picture away from its boundaries: `every node`, `every rectangle node` and `every fit`, and keys of nodes set on a scope, such as `minimum size` or `outer sep`, drew a boundary that nobody asked to draw, filled it over the diagram, or made it larger. The `boundary` key now sets how a boundary looks, a rectangle without stroke or fill, as `box` sets how a box looks, and keys after it come last (#23).
- Draw wires inside pics, and under the `name prefix` and `name suffix` keys of TikZ, rather than reporting their nodes as missing: node names are now resolved as TikZ resolves them (#18).
- Draw boxes in documents with the tagging of LaTeX on, as with `\DocumentMetadata{tagging=on}`: every box failed there with "Argument of `\__math_grab_dollar_delim:w` has an extra }", since LaTeX collects each formula whole and a box opens and closes the math of its label in two places. The package now tells LaTeX not to collect that formula. The manual has a section on tagged PDF.
- Draw a node that gets the `box` style twice, as in `\node[box, box=1/0/0/0] {f};` or with `every node/.style={box}`: it failed with "Missing $ inserted", since the second `box` forgot the math that the first had opened.
- Let a wire from a corner that points away from the north or south side of the node around it drift along that side, as it did for the east and west sides: `d.south west = @.north` reached the boundary straight above `d`, and now reaches it to the left, the way the wire leaves.
- Keep the label of a box in math mode where it is in math mode already, as in a `matrix of math nodes` of TikZ: the box opened math again, which closed it, and the label came out in text.
- Ignore blank lines among the wires of `\wires`, which gave TeX's "Paragraph ended before \wires was complete".
- Report a coordinate written as a wire end, as in `f.north.1 = (1,2)`, with an error that says what to write: the commas of the list split it, and the errors named a node `2)`.
- Report `\wires` outside a picture with one error of the package, rather than with "Undefined control sequence" from TikZ and errors about missing nodes.
- File the `box` and `dot` styles under `/tikz/` in the manual, where they are defined, rather than under `/pgf/`.
- Stop slowing down the TikZ pictures of a document that loads the package, with or without wires in them: recording an anchor that TikZ resolves now takes the same time however many are recorded already. A picture that refers to 12,800 anchors took 57 s, and now takes 2.8 s, against 2.4 s without the package (#21).
- Draw wires about four times faster: the regular expressions that read anchor names are now matched once for each name, or replaced by string comparisons (#22).

## [0.4.0] - 2026-11-12

Wires can now be written whole, as `a.north = b.south`, with or without anchors, and styled one by one. The new `wire` key draws them on TikZ paths, and new keys place labels at their ends.

### Added

- Add the `wire` key, which draws a `to` path or an `edge` of TikZ as a wire, as in `\draw (f.north) to[wire] (g.south);`, and the `every wire` style that it applies. Keys after it, such as `out`, `in`, `bend left` or `bend right`, override its angles.
- Let `\wires` take wires written whole, as in `a.north = b.south`, and group them by any beginning they share: after the node they start from, as before, at the `=`, as in `a.north = { b.south, c.south }`, or after the node of their target, as in `a.north = { b = { south.1, south.2 } }`.
- Let keys in brackets begin any entry, group, wire or target of `\wires`, as in `a.north = [dashed] b.south`: they add up from the keys of the call down to each wire, and the closest win.
- Let wire ends leave out their anchor, as in `f = g`, `f.north.1 = g` or `\draw (f) to[wire] (g);`: a bare end is the side that the wire crosses going straight on, or the only port of that side. With one end anchored, the wire leaves or enters as that end says; with both ends bare, it follows the `wire flow`, if set, else the axis that separates the two nodes more. Loose ends need no anchors either, as in `@ = f`. With a flow, a bare wire from a node to itself loops round it, as `f = f`, and one from the boundary to itself crosses the picture, as `@ = @`.
- Add the `wire flow` key, which sets the direction of the wires between bare ends: `north`, `east`, `south` or `west`, or their synonyms `up`, `right`, `down` and `left`, as for the `grow` key of TikZ, or `none`.
- Load the `quotes` library of TikZ, so wires take labels written as quotes, as in `a.north = ["$A$"] b.south`. With a language of babel that makes `"` a shorthand, load the `babel` library of TikZ too.
- Add the `beyond` and `beside` keys, which place labels as the `auto` key of TikZ does, and with its `swap`, but past the end of a wire, as in `"$A$" beyond end` for a loose end, or beside it and clear of the box, as in `"$A$" beside start` for a port. In the `label` of a node, they place the label of a port, as in `label={[beside]north.1:$A$}`. The keys `beyond end`, `beyond start`, `beside end` and `beside start` add the position, as `at end` and `at start` do.
- Add the project site, https://paolobrasolin.github.io/string-diagrams/, where examples compile in the browser and open in Overleaf, with an `llms.txt` that sums up the package for AI assistants.

### Changed

- **Breaking:** draw the wires of `\wires` with the `wire` key, so the `every wire` style applies to them, while the `every to` and `every edge` styles of the picture don't: style them with `every wire` instead of `every to`.
- Turn an end of a wire inwards when its node holds the node of the other end, as the boundary `@` holds the picture, so a frame drawn by hand around a box is wired as the boundary is. Ends on nodes that overlap otherwise face out, and a bare end on them is an error. A node drawn after the first `\wires` of a picture that sticks out of the boundary overlaps it, so its wires to `@` now face out.
- Rewrite the manual in plainer English, and document all of the above, with a section on the pitfalls of TikZ in diagrams.
- Point the home page of the package on CTAN to the project site.
- Require LaTeX 2023-06-01 or later.

### Fixed

- Report a wire to a node that doesn't exist with one error, rather than three, and without drawing a stray curve to the origin.
- Report a wire end at an anchor that its node doesn't have, such as `@.north.1` or a port beyond the count of a box, with one error of the package, rather than an error of PGF about an unknown function `north`, and without drawing a stray curve. `\wires` checks the start of each wire too, and so reports a start on a node that doesn't exist itself.
- Leave out the labels of a wire that isn't drawn, rather than placing them at its start.
- Say in the manual how to load the package, and that it loads TikZ and its libraries, so that its examples compile as they are (#12).
- Fix an undefined command in the implementation notes of the manual (thanks to @quark67).

## [0.3.0] - 2026-11-07

Loose ends are now ordinary wires to the boundary of the picture, a node called `@`, so they run straight out to the side they are wired to, or bend towards it. Wires also leave the corners of nodes diagonally and can fan out from an anchor, boxes take their port counts from the picture or scope around them, and mistakes in wire ends and port counts are reported with clear errors. This release also fixes several long-standing bugs, found by a new regression test suite run on pdfTeX, XeTeX and LuaTeX.

### Added

- Add the boundary node `@`, which `\wires` draws around the picture: wires to its sides are the loose ends of a diagram.

### Changed

- Keep the port counts in force, such as those set on a scope, when `box` is given none, rather than resetting them to none. Every box starts with no ports, including the bare `box` shape, which had one per side.
- Make wires leave corners such as `north east` diagonally, rather than like the side named first.
- Report wire ends without an anchor, such as `b` instead of `b.south`, with an error.
- Require expl3 2023-06-05 or later.

### Removed

- **Breaking:** remove the third argument of `\wires`, which listed loose ends: draw them as wires to the boundary instead, as in `f = { south = @.south }` for `f.south`. A third argument is no longer read.

### Fixed

- Report ports a box doesn't have with an error naming the box, rather than placing them outside it or dividing by zero.
- Report wire ends that aren't on a side with an error, rather than drawing a stray curve.
- Report port counts that aren't four, such as `box=2`, with an error, rather than a runaway argument or a silently wrong count.
- Draw every wire listed in `\wires`, including those of a node listed twice or an anchor listed twice, rather than only the last one.

## [0.2.1] - 2023-06-13

### Fixed

- Avoid crashing when optional `\wires` parameter is not given.

## [0.2.0] - 2023-06-12

### Added

- Make box ports count configurable.

## [0.1.0] - 2023-05-31

### Added

- Initial version.

[unreleased]: https://github.com/paolobrasolin/string-diagrams/compare/v0.7.0...HEAD
[0.7.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/paolobrasolin/string-diagrams/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/paolobrasolin/string-diagrams/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/paolobrasolin/string-diagrams/releases/tag/v0.1.0

# Life pylon, round 4: remade as a lamp post (D39, A9 and A11)

The owner on R7: "The lamp posts are weird". Remade in
tools/art/world/pylon_life.mjs (5f877dd5): a chunky two-step octagonal
stone base with a green rune band; a tapering octagonal shaft in pale
stone with carved courses, life runes and a climbing vine; a gold cap; a
cup holding the crystal crest as its clear head. One accent: the green
of the runes and the crest's glow.

Pictures (in game, the preview stage `client/tests/_wm_prev.gd`, play
camera 9 m and close 3.2 m, orthographic, yaw 45, pitch 50): `play.jpg`,
`mid.jpg` (the MID level), `close.jpg`.

Budget: Body 1,500 and Crest 280 at FULL; 340 and 80 at MID (a prop of
about 400 at play distance is met by MID).

Score (lines 1-7): outline 2, three tones 2, grounding 2, materials 2
(stone, gold, crystal, vine), three sizes of detail 2 (shaft and base;
courses and cap; runes and leaves), accent 2, chunky form 2.

After the code review: the pylon's chunky stone base was already there
before this task. D39's change to the pylon is its lamp head: the gold
cradle (neck, bowl, rolled rim, four claws) under the crest, which now sits
in the bowl instead of floating above the tip. `_lamp_posts` measures the
base, the head's width and the gap between the head and the post; for the
pylon only the gap is new.

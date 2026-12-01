# The verifier's results

One entry for each review of an art task of the 3D quality plan, newest first.

- **Who writes it.** The lead, from its verifier's report, in the cycle of the review ([`plan.md`](../plan.md), section 8, step 6). Builders do not edit this page.
- **When.** Every review gets an entry, whether the task merged or went back.
- **Who reads it.** The overseer, at each two-hourly check-in. The owner's daily audit ([`owner-audit.md`](../owner-audit.md)) shows the day's entries.

The scoring sheet and the ratings are in [`reference/README.md`](../reference/README.md).

## What each entry holds

```
### <task id>, <date and time, UTC>: merged at <hash>, or sent back

- **Main picture:** the path of the before picture and of the after picture.
- **Blind comparison:** which picture the verifier chose as better, and the gain in the words of plan.md section 8.
- **Score:** each of the task's lines, 0 to 2; the total scaled to 20; the rating (far below, below, near, at the bar).
- **Still missing:** a few lines.
- **Checks:** `bash tools/run_checks.sh` passed or failed, at <hash>.
```

## Entries

### 3D1-LL1-shadows, 2026-12-01 17:36Z: sent back

- **Main picture:** heist_play, rendered with the audit set by the verifier: before from main 1f989d45, after from the merge candidate 5db3bf9e (main plus `claude/3d-light` at ae7debc5). The verifier's pictures are in `docs/art/3d-quality/audit/shadows/verifier-237/`.
- **Blind comparison:** heist_play (main) clear for the after; heist_world, heist_close and heist_dusk clear; tidehold at 12 and crystalline at 12 clear; verdant at 23 and lanternvale at 16 slight; heart at 19 slight to clear. **Two pictures are not better:** realm_home mixed (the before chosen on the crop); emberreach at 19 the before chosen (slight: the vault's thrown disc is navy beside the maroon shadow-map shade).
- **Score:** line 3 (grounding), the card's line: 1.5/2 (15/20, near the bar). Main picture against the bar: below, close to it. The verifier did not read LL1's score.
- **Met:** send-back point 1: the vault is grounded through `look_shadow_patches.gd` (under-disc, thrown disc, the Ground shader's sun set at runtime), `world_model.gd` untouched; point 4: Q3 within 0.03 of main (heist_dusk within ±0.009, heist_close c2 .130 to .157); heist draw calls 70 to 89 (budget 150); 56,842 mesh triangles (under 60k); the handoff explains why the sun's shadow map did not show (48 m reach against about 74 m of camera distance); thrown shadows in every realm and hour rendered; home's buildings not dimmed.
- **Still missing (blocking):** (1) emberreach at 19 is still worse than main: tint the vault's patch and every thrown disc from the realm's shade colour, as the shadow-map shade is taken, re-render, and get a blind pick for the candidate; (2) heist_dusk's shadows are near-black and hard-edged: lift their colour toward the dusk tint, soften the edge at a low sun, and make the house's shadow read as a tinted shade, not a black block; (3) home is not reliably chosen over main: make the patches legible at play size (ground the well and the statue) without dimming the buildings, and get a clear pick on the full picture and the crop. Not blocking: the heist_close door wall goes navy; the shadow pass adds about 63k triangles at heist_play; realm_home's frame has 164 draw calls; the rim's small rocks and blossoms have no patch.
- **Checks:** the full checks on the combined candidate e7a2afed (with 3D3-DT1-sight) were still running when the verdict was given; the send-back stands whatever their result.

### 3D1-SC1-screen, 2026-12-01 15:55Z: merged at ecdaf351

- **Main picture:** heist_sneak, before `docs/art/3d-quality/audit/screen/before_heist_sneak.jpg`, after `after_heist_sneak.jpg` (SC1's committed pictures predate 6fd9ce66; the verifier rendered main 0a98027f and the candidate 6e5fc751 itself with `tools/render/audit.py` at the same settings, and its fresh pictures agree with them; realm_home's after is `round3_realm_home.jpg`).
- **Blind comparison:** the after picture chosen in 5 of 6 pairs (sides randomised, key opened after judging). heist_sneak (main): clear; heist_vault: clear; heist_alarm: clear; heist_sneak_hc: clear; realm_home: slight to clear (the island is whole; before it was cut at both sides); heist_sneak_t200: no gain, not worse (not meant to change). No picture worse.
- **Score:** line 9 (density): 1/2 (10/20, below); the open play area reads clearly, but the island carries few made things and they are not grouped. Main picture against the bar: below (not blocking: density is the slice's work). The verifier did not read SC1's score.
- **Met:** send-back point 1: realm_home's island whole between the header and the Defence/Details buttons, Q11 cut to clear, band 0.4573 (equal to main), frame draws 145 (main 147), triangles 34,200 to 32,174; send-back point 2: heist sneak frame draw calls 120 (equal to main), heist 70, triangles 91,889 unchanged; Q1 0.391 to 0.5564 (panel share 0.3724 to 0.2645); Q11 all clear at heist_play; Q6 one chip per actor; Q4 no marker under 80%; Q3 about main (c0 .1278 to .1282, c1 .1817 to .1839, c2 .1713 to .1627); text at 200% unchanged (0.177); high contrast 0.393 to 0.554; no frozen contract, `sim/` or `server/` change; WM1's `world_view.gd` untouched; `screen_clear_tests.gd` fails on main; owners diff clean but for the granted exceptions (`run.gd`; `budgets.json`, the SC1-R4 raise of `fx_anchors.gd`'s draw budget, 34 to 38).
- **Still missing (not blocking):** `stage_view.gd`'s `fit()` returns early with `frame_whole` set and ignores `look_up` and `focus` (harmless today: only the realm uses it, with focus at zero); realm_home's island is smaller than before, with empty sky below the falls; at heist_play the Side column and the crew tray's portraits sit over the island's lower-left edge; the committed after pictures predate 6fd9ce66.
- **Checks:** `bash tools/run_checks.sh` on the candidate 6e5fc751: the first run failed only at the world models' export test (`tools/art/node_modules` missing in this container: an environment fault, the candidate touches nothing under `tools/art`); after `npm ci` in `tools/art` the re-run passed (All checks passed, 14:43Z; sim 362/362, server 677/677, client 506/506). Merged onto main with only docs commits between; the docs check passed.

### 3D1-LL1-shadows, 2026-12-01 12:35Z: sent back

- **Main picture:** heist_play, rendered with the audit set by the verifier: before from main 2b28ba5a, after from the merge candidate 0ff060bf (main plus `claude/3d-light` at efd9e4e4). The pictures are in the verifier's scratch space, not committed; LL1 commits its own with the resync.
- **Blind comparison:** the after picture was chosen in 8 of 10 pairs (sides randomised): heist_play (main) clear; heist_world, heist_close and heist_dusk clear; tidehold at 12 and crystalline at 12 clear; verdant at 23 and lanternvale at 16 slight. **Two pictures are worse:** in realm_home the before was chosen (slight: faint smudged patches, dimmer buildings, the vault casts no shadow); in emberreach at 19 the before was chosen (clear: near-black navy shadow pools with ragged, aliased edges across the paths).
- **Score:** line 3 (grounding), the card's line: 1/2 (10/20, below). The shadows are present but uneven: the vault throws none, the patches are weak at home and torn at emberreach's dusk. Main picture against the bar: below.
- **Met:** shadows and patches show in most heist, realm and hour pictures; the handoff explains why the sun's shadow map did not show; heist draw calls 70 to 89 and frame 120 to 139 (under 150); 56,838 triangles (under 60k); home and three or more realms other than Bloom have pictures; Q12 is explained (main is also 0/1); the patches follow home buildings (`_follow` passes); owners diff clean (exceptions `run.gd`, `creature_model.gd`).
- **Still missing (blocking):** (1) the checks fail on a candidate built on today's main: client 508/509, F1's casters test reads `vault false`, because the hero piece (cec2fbe6) turned the vault's shadow casting off and the branch was never brought onto it. The vault must still show grounding in heist_play and at home; LL1 does that in its own files (a thrown patch under the vault, with the test changed to accept the vault's patch and painted contact shadow in place of a cast shadow) and leaves WM1's `world_model.gd` alone. (2) Emberreach at 19 is worse than main: soften and tint the dusk shadows, then re-render all five realms. (3) Home must be chosen over main: the patches read as clear shadows without dimming the buildings. (4) Q3 is worse than main beyond the 3-point tolerance (heist_dusk c0 .048 to .111, c2 .136 to .180; heist_close c0 .139 to .174, c2 .122 to .199, worst figure .221 to .245): lift the shadow under the crew, or explain it. Not blocking: every budget line rose within its limit; the patches poll every 0.25 s; the handoff names 160497db, not efd9e4e4.
- **Checks:** `bash tools/run_checks.sh` **failed** on the candidate 0ff060bf (sim 362/362, server 677/677, client 508/509). LL1's "full checks PASS" was run before the hero piece merged.

### 3D1-WM1-hero-piece, 2026-12-01 11:30Z: merged at cec2fbe6

- **Main picture:** play camera, before `docs/art/3d-quality/audit/hero/round4/before_play.jpg`, after `play.jpg`; close zoom, `before_close.jpg` against `close.jpg`; gray versions `*_gray.jpg`; `sheet.jpg` has main's before, the after and the after in gray side by side for every audit view.
- **Blind comparison:** the after chosen in 4 of 4 pairs (random A/B names, key opened after judging): play clear, close large, play in gray clear (the silhouette only a little stronger than the old inked dome's), close in gray large. On the sheet, heist_close, heist_world, heist_dusk, realm_home and builder are each better; no picture worse. Main picture: clear at the play camera, large at the close zoom.
- **Score:** lines 1 to 7 on the vault: outline 2, three tones 1, grounding 2, materials 2, three sizes of detail 2, accent 2, chunky and bevelled 2: 13 of 14 (18.6 of 20). Against the bar: at the bar, at its low end. Disclosure: the verifier glimpsed the first line of the builder's handoff ("13 of 14 / 18.6") before scoring, with its own working score then at 12 to 13; it read the builder's table only after scoring.
- **Met:** sculpted as SDFs in `tools/art/world/` (art/design/ untouched), painted and exported to `client/art/world/` (FULL 1478/1778 triangles, MID 575/675, FULL 325 KB); loaded by `world_view.gd` in place of the assembled vault (FULL in the heist, MID at home); `world_model_tests.gd` fails on main and checks levels, foot on the ground, draws, triangle budgets, no outline pass, no shadow casting, the lid, the realm tint; D16 soft painted shading, no ink; D4 painted contact shadow, no shadow map; 4 look-and-revise rounds; mask figures unchanged and triangles and draws no worse than main in every view; question 1 answered (one tinted bake). `world_tests.gd`'s `_materials` change (WM1-R4) loosens no check.
- **Still missing (not blocking):** the dome's lit and shade sides are close in value (gray about 121 against 112), so it needs larger painted forms of light and shade; in gray at the play camera the plinth sits close to the grass's value; no full-size after frames committed (crops and the sheet only); a black band on `close.jpg`'s right edge; the export test re-exports MID only, not FULL.
- **Checks:** the verifier's full checks passed at 721a48de (499 of 499 client tests); at the merge the lead added `export_world.test.mjs` to `tools/check_all.sh` (WM1-R2) and the full checks passed on the candidate 674e9a75 (with `run_checks.sh` seeding `tools/art/node_modules` into its worktree; the first run, f185fccc, failed only because the packages were missing there). Owners diff clean (exceptions `world_view.gd`, `run.gd`, `world_tests.gd`).

### 3D1-SC1-screen, 2026-12-01 10:55Z: sent back

- **Main picture:** before `docs/art/3d-quality/audit/screen/before_heist_sneak.jpg`, after `docs/art/3d-quality/audit/screen/after_heist_sneak.jpg` (branch `claude/3d-screen` at c5a5f4bf; rendered with the shots in `client/tests/shots/`, before the audit set merged).
- **Blind comparison:** the after picture chosen in 5 of 6 pairs (sides randomised). heist_sneak (main): clear; heist_vault: clear; heist_alarm: clear (the vault no longer sits under the hint and Walk panel); heist_sneak_hc: clear; heist_sneak_full: clear; heist_sneak_t200: no gain, not worse (not meant to change). No picture worse.
- **Score:** line 9 (the card's line): 1/2 (10/20, below); the open play area reads clearly, but the island carries few made things and they are not grouped. Main picture against the bar: below. The verifier had read the audit folder's README, which carries the builder's line 9 figure, before scoring; it did not open the status file or the handoff.
- **Met:** Q1 world band 0.391 to 0.553 at all three moments; no marker under 80% (main had one at alarm); Q11 edge chips for guards and the vault off frame, behind the camera or under a panel; Q6 one chip per actor; text at 200% unchanged (0.177), high contrast 0.393 to 0.554; no frozen contract changed; WM1's vault-node lines in `world_view.gd` untouched. The `fx_anchors.gd` draw raise 34 to 38 (SC1-R4) is justified: the four calls draw the Q11 chips with the existing FxPen and FxIcons.
- **Still missing (blocking):** (1) the realm at home is not framed between the panels: the builder rendered the universe map (`universe_home.gd`) instead of `realm_home` (`screen_realm.gd`), where day 0 shows the island cut at both sides (band 0.4573); the camera is in `client/scripts/realm_screen.gd`, which was not in the task's files and is now. (2) The budget line is worse than main: 125 frame draw calls against 120 at heist sneak (rule 6). Not blocking: the left Side column sits over the island's left edge; density is line 9's work beyond this task.
- **Checks:** `bash tools/run_checks.sh` passed at 1b1fba79 (c5a5f4bf plus the SC1-R4 raise, a local commit of the verifier's). It merges onto main b8d49b11 with no conflicts; owners diff clean.

### 3D1-M1-audit-set, 2026-12-01 09:34Z: merged at 8271d911

- **Main picture:** none; a tooling task (`tools/render/audit.py` and its day 0 set in `docs/art/3d-quality/audit/day0/`), so no blind comparison and no score.
- **Blind comparison:** not applicable. Day 0 was rendered at main 3bc56915; main changed only docs between that render and the merge.
- **Score:** not applicable. The verifier passed it: all four points of M69 fixed, owners diff clean.
- **Still missing (not blocking):** `main_hash` falls back to HEAD and labels it "main"; the Q3_TOL comment's wording; `--only` with an unknown name raises a KeyError instead of a clear message; `tools/render/test_audit.py` is not in `tools/check_all.sh`.
- **Checks:** `bash tools/run_checks.sh` passed at 4a25bda8 (the verifier's run and M1's pre-check) and on the merge candidate 8271d911 (All checks passed, 09:32Z).

### 3D1-LL1-shadows, 2026-12-01 08:07Z: sent back

- **Main picture:** before `docs/art/3d-quality/audit/shadows/r0-main/sneak.jpg`, after `docs/art/3d-quality/audit/shadows/r6-soft/sneak.jpg` (branch `claude/3d-light` at 0573b328; the audit set had not merged, so the shots in `client/tests/shots/`).
- **Blind comparison:** the after picture chosen in all 5 pairs (sides randomised). sneak: clear; sneak_18: large; sneak_22 (moon): clear; start_12: clear; vault_12: clear. No picture worse.
- **Score:** lines 2, 3 and 6: before 1/0/1 (about 7/20, far below); after 1/1/1 (10/20, below). Line 3 reaches 2 at close zoom but stays at 1 at play size (faint patches; rim bushes, tufts, sash and lantern cast none). Main picture against the bar: below.
- **Still missing:** home pictures and the realms other than Bloom (done_when "every realm and hour"); Q12 "buildings shadowed" fell from 0.971 to 0/1 and is unexplained (rule 6); contact patches laid once and not shown to follow home buildings placed, moved or removed. Not blocking: sash and lantern shadows, per-object patches, rim scatter shadows. The merge also waits for 3D1-M1-audit-set.
- **Checks:** `bash tools/run_checks.sh` passed at 0573b328 (client 499/499, server 677/677, sim 362/362).

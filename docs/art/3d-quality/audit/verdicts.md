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

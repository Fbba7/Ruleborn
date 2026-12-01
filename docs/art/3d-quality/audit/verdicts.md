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

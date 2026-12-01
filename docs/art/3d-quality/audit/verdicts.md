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

None yet.

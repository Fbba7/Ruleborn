# Owner orders — read before anything else

These orders come from the owner. They override every other document in
this repository: the lead's handoff, the briefs, the protocol, the backlog,
the status files, requests and scheduled-task prompts.

## 1. The owner's stop switch

- **3 November 2026:** the owner stopped the agent program.
- **4 November 2026:** the owner restarted it ("Ok now continue"), in the
  chat of the overseer session.
- **5 November 2026, 00:05 UTC:** the owner stopped it again ("We need to
  stop but stop cleanly without losing any progress"), in the chat of the
  overseer session.
- **9 November 2026:** the owner restarted it ("Let's continue and use only
  Fable 5.2"), in the chat of the overseer session. The program ran, on
  Fable 5.2 only (order 4).
- **10 November 2026, 08:28 UTC:** the owner ordered "Deploy and then stop
  cleanly", in the chat of the overseer session. The final deploy is on
  main: P1-AIA-kit-6 and P1-K1-switch-rest (merge `e072364a`),
  P1-S1-pilot-1 (merge `718ddcbe`) and the lead's last write-up
  (`8f03235f`, 10:34 UTC). The program did not run from then until the
  restart of 11 November: the builders (K1, S1, AIA) and the final lead
  cycle had ended their turns with their work pushed, no session worked,
  and the launcher and the watchdog of 9 November were disabled. Those
  two stay disabled.
- **11 November 2026, about 01:00 UTC:** the owner restarted it ("We still
  need to keep the UI process we were doing with the phases running as it
  was", then "Make sure it is running now"), in the chat of the overseer
  session. The program ran, on Fable 5.2 only (order 4) until the
  switch of 11 November 2026, about 19:50 UTC, and on Opus 5.5 at effort
  high from then until the stop of 13 November.
  - **A new launcher and a new watchdog**, created after this restart was
    on main, start the lead's cycles. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".
  - **Where the work stood at the restart** is in the same file, "Now",
    entries "Restart, 11 November 2026", "After the stop" and "The stop".
- **13 November 2026, about 13:16 UTC:** the owner stopped it again
  ("Stop cleanly"), in the chat of the overseer session. **The program is
  stopped.** The overseer disabled the watchdog and its own hourly report
  check-in, interrupted the running lead cycle (cycle 84, which merged
  nothing and started nothing) and cleared its merge lock. The program
  did not run from then until the restart of 15 November.
- **15 November 2026, about 17:10 UTC:** the owner restarted it
  ("Continue"), in the chat of the overseer session. The program ran,
  on Opus 5.5 at effort high (order 5), with the cap of four
  builders (order 3). Order 3's "keep working" applies again.
  - **The launcher and the watchdog of 11 November** start the lead's
    cycles again: the launcher stayed enabled through the stop, and the
    overseer re-enabled the watchdog. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".
  - **Where the work stood at the restart** is in the same file, "Now",
    entry "Stopped here".
- **18 November 2026, about 08:22 UTC:** the owner stopped it again ("You
  need to stop everything"), in the chat of the overseer session. The
  program did not run from then until the restart of 21 November. The
  overseer disabled every enabled scheduled
  task (the two launcher tasks, the watchdog and its own report
  check-in), interrupted the three running builders (S1 on
  P4-S1-heist-vault, S2 on P4-S2-home-purse, S3 on P3-S3-settings-4),
  and found the lead idle after cycle 151, with no merge lock set. Their
  work is on their branches.
- **21 November 2026, about 13:50 UTC:** the owner restarted it for bug
  fixes only ("Yes the UI stays paused and do the extra checks"), in the
  chat of the overseer session, approving the overseer's plan to pause
  the UI and fix the defects of the November bug report
  ([`docs/security/bug-report-2026-11.md`](docs/security/bug-report-2026-11.md)).
  The program runs, on Opus 5.5 at effort high (order 5).
  - **The UI stays paused.** P3-S3-settings-4, P4-S1-heist-vault and
    P4-S2-home-purse are parked, their work on their branches; the BT
    track stays parked. The UI resumes after the fixes are merged.
  - **Up to four fix builders** (FX1 to FX4, the cap of order 3) fix all
    60 confirmed defects, highs first, each with a test that fails before
    the fix. The extra checks are part of the work: confirm or reject the
    four unproven issues, and audit the code the report did not read.
  - **The launcher and the watchdog of 11 November** start the lead's
    cycles again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".
- **21 November 2026, about 21:45 UTC:** the owner ordered "Merge cleanly
  what we have until now and then stop", in the chat of the overseer
  session. **The program is stopped.** FX2-5-auth-lows merged onto main
  (5f1cc425) after its full checks passed. FX1-4-holds-codex stays on its
  branch as `resync`, because its combined candidate with FX2-5 failed
  RB-36's test. FX3-5-audit-sim is open again. Every builder is
  `stopped`, the lead is idle, no scheduled task is enabled, and the
  merge lock is cleared. The UI stays paused. Where the work stands is in
  [`docs/progress/lead.md`](docs/progress/lead.md), "Now", entry
  "Stopped here, 21 November 2026".
- **23 November 2026:** the owner restarted it ("Continue, first the bugs
  then the UI"), in the chat of the overseer session. The program runs,
  on Opus 5.5 at effort high (order 5), with the cap of four builders
  (order 3). Order 3's "keep working" applies again.
  - **Bugs first.** Fix builders FX1 to FX4 finish the remaining defects
    of the November bug report, each with a test that fails before the
    fix, and the extra checks (the audits). FX1-4-holds-codex is resynced
    first; FX3-5-audit-sim, FX4-3-replay-shop-nav and the other open FX
    tasks follow.
  - **Then the UI.** Once every FX task is merged, the UI resumes:
    P3-S3-settings-4, P4-S1-heist-vault, P4-S2-home-purse and the BT
    track.
  - **The launcher and the watchdog of 15 November** start the lead's
    cycles again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".
  - **Where the work stood at the restart** is in the same file, "Now",
    entry "Stopped here, 21 November 2026".

- **24 November 2026, about 23:25 UTC:** the owner ordered, in the chat
  of the overseer session: "By UI done I mean this plan that we have done
  and when it is done all agents should stop", after asking the lead to
  close phase 3 (M63).
  - **"UI done" is the plan of `docs/art/ui-quality/report.md`, phases 0
    to 3.** The BT track, icon batches 3 and 4 and the wave board's
    follow-up list ("phase 4") are not part of it. No phase 4 is opened.
  - **Until phase 3 closes**, the lead starts no new task but AD's O7
    re-check (M63). The running builders keep working on their current tasks,
    committing as they go.
  - **When phase 3 closes** (AD writes "The wave stands at O7" in
    `wave.md` and the lead records phase 3 as closed on main), **the
    program stops**, as a stop under this section: every builder stops
    cleanly, the lead merges nothing more, and the overseer disables
    every enabled scheduled task. It stays stopped until the owner, in
    their own words, says what comes next.

- **24 November 2026, about 23:35 UTC:** phase 3 closed, and **the
  program is stopped**, by the owner's order of 24 November above. At
  about 23:30 UTC the owner approved the overseer's fast close ("Yes, do
  it"), in the chat of the overseer session; the overseer did the lead's
  close steps. AD's line ("The wave stands at O7") merged onto main at
  e33be6f9, and phase 3 is recorded as closed in `backlog.json` and
  `docs/progress/lead.md`. Every builder is `stopped` (SP-bt-05, SP-bt-06
  and SP-bt-09; their work on their branches, BT-09 ready but not
  merged), the lead is idle, the merge lock is cleared, and no scheduled
  task is enabled. Where the work stands is in
  [`docs/progress/lead.md`](docs/progress/lead.md), "Now", entry
  "Stopped here, 24 November 2026".

- **25 November 2026:** the owner restarted it ("Based on the plan made
  by Fable, let's start the work. Opus 5.5 Medium for complex tasks.
  Sonnet 5.5 Medium for simple tasks. Opus 5.5 High for complex tasks and
  to verify the work of others"), in the chat of the overseer session.
  The program runs, with the models and efforts of order 7 and the cap of
  four builders (order 3). Order 3's "keep working" applies again.
  - **The work is the 3D quality plan,**
    [`docs/art/3d-quality/plan.md`](docs/art/3d-quality/plan.md),
    starting with its phase 0 ("First tasks, in order"). The UI wave is
    closed; its BT track, icon batches 3 and 4 and its phase 4 stay
    unopened.
  - **The launcher and the watchdog of 15 November** start the lead's
    cycles again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".
  - **Where the work stands** is in the same file, "Now", entry
    "Restart, 25 November 2026".

- **26 November 2026, about 08:02 UTC:** the owner stopped it again
  ("Pause everything"), in the chat of the overseer session. **The
  program is stopped.** The overseer disabled every enabled scheduled
  task (the two launcher tasks, the watchdog and its own two-hourly
  status check-in), found the lead idle after cycle 216 (which merged
  3D0-M2-mask-screens at cdd30db7) with no merge lock set, and
  interrupted M1 on 3D0-M1-baseline-2, whose work is on
  `claude/3d-measure` (d2d97b5f, not merged). M1's own background wait
  woke it again at about 08:22 UTC, so the overseer interrupted it again
  and archived its session (nothing unpushed). Phase 0 of the 3D quality
  plan stands at 8 of 10 tasks merged; 3D0-M1-baseline-2 and the owner's
  3D0-OW-phone-trial are open. Where the work stands is in
  [`docs/progress/lead.md`](docs/progress/lead.md), "Now".

- **30 November 2026:** the owner restarted it ("You can continue"), in
  the chat of the overseer session. The program runs, with the models and
  efforts of order 7, the Superpowers skills of order 8 and the cap of
  four builders (order 3). Order 3's "keep working" applies again.
  - **The work is phase 0 of the 3D quality plan:** 3D0-M1-baseline-2
    (M1's session was archived; a fresh builder resumes from
    `claude/3d-measure`, d2d97b5f) and the owner's 3D0-OW-phone-trial,
    then the plan's next phases.
  - **The launcher and the watchdog of 15 November** start the lead's
    cycles again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".

- **2 December 2026, about 10:20 UTC:** the owner ordered, in the chat
  of the overseer session, after asking what a stop would cost: "Then
  when stopping does not hurt our plan in terms of timing stop".
  - **The clean point is the end of the lead's review of
    3D3-SM1-orders** (its merge lock on candidate `ec8e2934`, until about
    11:00 UTC): merged or sent back, its result is kept, and nothing
    running is thrown away.
  - **Until then** the lead starts no new task and merges nothing but
    that candidate. The running builders keep working on their current
    tasks, committing and pushing to their own branches as they go.
  - **When that review ends, the program stops**, as a stop under this
    section: every builder stops cleanly (below), the lead merges
    nothing more, and the overseer disables every enabled scheduled
    task. It stays stopped until the owner, in their own words, says
    what comes next.

- **2 December 2026, about 11:10 UTC: the program is stopped**, by the
  owner's order of about 10:20 UTC above. The lead's review ended at
  10:39 UTC: **3D3-SM1-orders merged** at `fd612638` (cycle 264, which
  then ended, idle, merge lock cleared). The overseer disabled every
  enabled scheduled task (the two launcher tasks, the watchdog, its own
  two-hourly check-in and the daily report); none is enabled.
  - **WM1** (3D1-WM1-buildings) stopped itself cleanly at 11:05 UTC
    (`95faf879`, "Stopped here" in its handoff): built, full checks
    passed on round 14, waiting for 3D1-LL1-light to merge.
  - **LL1** (3D1-LL1-light, on its send-back of 08:25 UTC) was
    interrupted by the overseer mid-round; its branch `claude/3d-light`
    holds round 17, pushed at 10:59 UTC. **At a restart, resume LL1's
    session (`session_01SNkKxrAWib4RWp1BpxhTPJ`) first**, so it commits
    and pushes anything it had not pushed, before any fresh builder
    takes the task.
  - **Idle, their work on their branches:** AC1 (3D1-AC1-actors,
    `claude/3d-actors`, waits for the light task), KT1 (3D1-KT1-props,
    `claude/3d-kit`, built, waits for the light task) and SM1 (its task
    merged).
  - **Open for the restart:** 3D3-SM1-orders merged before its card
    carried D30, so 3D3-SM1-finish (`phase3-tasks.md`) opens with the
    owner's R4 asks; the lead's LEAD-OV13 (cycle 264) waits for the
    overseer's answer; reviews R1 to R4 all have the owner's verdict.

- **7 December 2026:** the owner restarted it, in the chat of the
  overseer session. The owner shared a UI/UX audit of the overseer's
  gameplay video ("This is an analysis on the video, it might help on the
  3D world efforts plan. We need to return to it"), then chose "Restart
  now, audit in plan". The program runs, with the models and efforts of
  order 7, the Superpowers skills of order 8 and the cap of four builders
  (order 3). Order 3's "keep working" applies again.
  - **The work is the 3D quality plan,** with its fifth adjustment: the
    audit is
    [`docs/art/3d-quality/audit/video-audit-2026-12-03.md`](docs/art/3d-quality/audit/video-audit-2026-12-03.md),
    and the plan's "Fifth adjustment" and decision D32 say which findings
    it takes, where they go, and which findings came from the recording,
    not the game. Its UI, onboarding and shop findings are not opened.
  - **First, LL1:** the lead resumes LL1's session
    (`session_01SNkKxrAWib4RWp1BpxhTPJ`) on 3D1-LL1-light before any
    fresh builder takes that task, as the stop of 2 December says.
    3D3-SM1-finish opens now (D32), with the audit's three world items.
    Request OV-R15 in `docs/progress/requests.md` lists the lead's steps.
  - **The launcher and the watchdog of 15 November** start the lead's
    cycles again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions".

- **8 December 2026, about 21:17 UTC: the program is stopped**, by the
  owner's order in the chat of the overseer session. After order 10 was
  written, the owner said: "After giving the order and improving the way
  of working you can shut it", and chose "The whole program". The
  overseer disabled every enabled scheduled task (the launcher, the
  watchdog and its own daily report; the launcher's half-hour firing and
  the two-hourly check-in were already off): none is enabled. It
  interrupted the lead cycle of 21:13 (nothing merged, no merge lock
  set), the builders GR1 (3D1-GR1-ground), WM1 (3D1-WM1-vault) and SM1
  (3D3-SM1-polish), and the cycle of 14:13 that had waited on a
  permission prompt since 14:43. AC1 and LL1 were already idle.
  - **Unpushed work:** GR1's session (`session_01SNkKxnyUrA2k1R5uxAuJdA`,
    `claude/3d-ground`) and WM1's session
    (`session_01SNkKxp3zyycp9ZHNQkgX23`, `claude/3d-world-models`) hold
    work they had not pushed. **At a restart, resume those two sessions
    first** so they commit and push it, before any fresh builder takes
    their tasks. SM1, the lead and the others had nothing unpushed.
  - **Where the work stands:** phase 1 at about 78 of 150 hours merged
    (props, buildings; the light, ground and actors on send-backs); the
    owner's newest whole-screen score 5 of 20 (R7). Order 10 (two
    builders, a cycle every two hours, one report a day) applies at any
    restart unless the owner says otherwise.

- **14 December 2026:** the owner restarted it ("Continue"), in the chat
  of the overseer session, after reading the overseer's comparison of
  where the art could come from
  ([`docs/art/3d-quality/art-source-options.md`](docs/art/3d-quality/art-source-options.md)).
  The program runs under order 10 (two builders, a lead cycle every two
  hours, one overseer report a day), with the models and efforts of
  order 7 and the Superpowers skills of order 8.
  - **Option A, the owner's choice.** The same day the owner said, in
    the chat of the overseer session: "I want to keep going as is,
    option A". The agents make the art. Nothing is bought, commissioned
    or generated by an outside tool, and options B to E stay closed
    unless the owner reopens them.
  - **First, GR1 and WM1:** the overseer woke their sessions
    (`session_01SNkKxnyUrA2k1R5uxAuJdA` on 3D1-GR1-ground,
    `session_01SNkKxp3zyycp9ZHNQkgX23` on 3D1-WM1-vault) to push what
    they hold and go on with their tasks. No other builder starts.
  - **The launcher (every two hours), the watchdog and the overseer's
    daily report** of 15 November run again. Their IDs are in
    [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
    scheduled tasks and sessions". The launcher's half-hour firing and
    the overseer's two-hourly check-in stay off.

- **16 December 2026, about 00:05 UTC: the program is stopped**, by the
  owner's order in the chat of the overseer session: "We need to stop
  this as soon as possible, I might have another strategy for every 3D
  piece being developed in another chat". The overseer disabled every
  enabled scheduled task (the launcher, the watchdog and its own daily
  report): none is enabled. It interrupted WM1
  (`session_01SNkKxqibyfxf3kCyDL5dMR`, 3D1-WM1-vault, round 13 of the
  M139/M140 send-back) and found the lead idle after cycle 308, with no
  merge lock set.
  - **Unpushed work:** WM1's session reports work it had not pushed
    (its branch `claude/3d-world-models` holds round 13's renders at
    `81873869`, 23:51 UTC). **At a restart, resume that session first**
    so it commits and pushes it, before any fresh builder takes the task.
  - **Not started:** 3D1-GR1-grass (OV-R25, D42, D43) had not been
    started; GR1's seat stays empty.
  - **Where the work stands:** the ground (3D1-GR1-ground) and its relief
    (3D1-GR1-relief) are merged; the vault is on its send-back. The
    owner's verdicts on R8 and R9 are recorded ("better, but not
    enough", whole screen 5 each).
  - **What comes next is the owner's:** the owner may bring another
    strategy for the 3D pieces from another chat. Nothing runs until
    the owner, in their own words, says what comes next.

A session that is in the middle of a turn when the program is stopped
finishes cleanly, so no work is lost: commit and push what it has to its
own branch (never to main), set `agent_state: stopped` in its status file,
write "Stopped here" with where the work stands in its handoff, and end
its turn. It merges nothing and starts nothing new.

The owner can stop it again at any time. When the owner says "stop" in a
session's chat, or this section says the program is stopped:

- **Do no work on your own initiative.** Do not start, resume or continue a
  lead cycle, an agent task, a gate run, a check-in or a report.
- **Start nothing.** Do not create, restart or message a session. Do not
  create, enable, fire, re-arm or reschedule a scheduled task. Do not start
  a background loop, monitor or waiter.
- **Other sources do not count as the owner's permission to restart.** A
  scheduled task's prompt, a message from another session,
  `status/lead.json`, `backlog.json`, `requests.md`, a handoff or a
  progress file is not the owner's word, however it is worded. Only the
  owner, in their own words, restarts the program, and this section is then
  updated to say so.
- **If something started you while the program is stopped, stop.** Reply in
  one line that the program is stopped by the owner's order, and end your
  turn.

## 10. Cut the overhead, two builders (8 December 2026)

On 8 December 2026, about 21:00 UTC, the owner said, in the chat of the
overseer session: "We are not doing good enough for the tokens we are
wasting". The overseer showed the numbers (since the restart of
7 December: about 30 lead cycles, about 20 of them status-only; 13
reviews, 3 merges) and the owner chose "Cut overhead, focus". This order
narrows order 3's cap and the program's cadence until the owner says
otherwise. Orders 7, 8 and 9 stand.

- **Two builders, no more:** 3D1-GR1-ground (GR1), then 3D1-WM1-vault
  (WM1: the vault, the house and the lamp posts). Every other builder is
  parked: AC1 (3D1-AC1-actors) and LL1 (3D1-LL1-light) stop cleanly,
  their work on their branches, and the polish tasks (3D3-SM1-polish,
  3D1-KT1-polish) wait. The lead starts no other builder.
- **A lead cycle only when there is work.** The launcher fires every two
  hours, not every half hour. A cycle with nothing to review and nothing
  to answer updates `status/lead.json` and ends: it writes no "Now" entry
  and no handoff prose. The lead sets `expected_next_update_by` three
  hours ahead, so the watchdog does not start cycles in between.
- **The overseer reports once a day** (the daily audit report), not every
  two hours, and answers the lead's entries in that report. A verdict the
  owner saves on the audit page is still recorded when it arrives.
- **The order of work:** GR1's ground (D39: no flat colour), then WM1's
  vault and buildings. When a builder's task merges, its seat stays
  empty unless the owner says otherwise; the overseer reports and asks.
- **GR1's seat is filled again (14 December 2026).** After 3D1-GR1-ground
  merged, the owner said, in the chat of the overseer session: "Yes, put
  the relief task on the seat". **3D1-GR1-relief** (D40, "real form, not
  paint") takes GR1's seat, beside WM1 on 3D1-WM1-vault: still two
  builders.
- **GR1's seat is filled again (15 December 2026).** After
  3D1-GR1-relief merged, and after the owner's verdicts on R8 and R9, the
  owner was asked, in the chat of the overseer session, whether the
  standing-grass task should go on GR1's empty seat, and said: "Yes it
  should go". **3D1-GR1-grass** (D42, D43) takes GR1's seat, beside WM1
  on 3D1-WM1-vault: still two builders.

## 2. Never use Fable 5.1

Fable 5.1 must never be used again, for anything, including:

- a session's model;
- a subagent or workflow model override;
- the gate's judge;
- a calibration or held-out run.

Where a document names Fable 5.1 as a default or a plan (for example
`dev-fable` runs, or "Fable 5.1 unless Opus 5.5 catches more"), read
Opus 5.5 instead (order 5). Do not plan or launch any further `*-fable*` run, and never resume
`dev-fable-v3`. The history that records past Fable runs stays as written.
This order is permanent: restarting the program does not lift it. Fable 5.2
is a different model, and neither order 4 nor order 5 lifts this order.

## 3. Keep working until the owner says stop

On 4 November 2026 the owner ordered, in the chat of the overseer session:
"Continue working until I tell you to stop and never use Fable, that should
be the logic."

- **Only the owner's "stop" pauses the program** (order 1). A usage tier is
  not a reason to pause. While the seven-day bar reads `allowed_warning`,
  the lead keeps building as the protocol describes: D-11's and report.md
  section 3.9's rule "start no building session while the bar reads
  `allowed_warning`" no longer applies. D13's answer (c) still sets the
  pace, with the cap raised to four (below): at most four UI builders at
  once, icon batches 3 and 4 deferred.
- **The cap is four UI builders.** On 12 November 2026, at about 20:00
  UTC, the owner ordered, in the chat of the overseer session: "Yes, raise
  it to 4 builders." This raises D13 (c)'s cap from three to four, to give
  phase 2 slack before its 14 November stop. The lead and the gate's
  short runs stay outside the cap.
- **`allowed_warning` no longer lowers the cap.** On 2 December 2026, at
  about 00:00 UTC, the owner ordered, in the chat of the overseer session:
  "I think we are stopped and we have some allowed_warning rule that is
  limiting productivity, fix it". The cap stays at four builders whatever
  the seven-day bar reads. Until then the cap dropped to three while the
  bar read `allowed_warning`; that rule no longer applies, wherever a
  document, a status file or a stored prompt still says it. If a hard
  limit is reached, the next bullet applies.
- **Phase 1 starts now, not after the reset.** The lead seeds phase 1's
  tasks, starts K1 on P0-K1-kitspec-3 and the other agents as their tasks
  open, and sets a new `stop_at` for phase 1. A wave's `stop_at` passing
  is not a reason to stop; the lead moves it forward.
- **If a hard limit is reached** (the five-hour or seven-day limit stops
  sessions), nothing is lost: the launcher and the watchdog resume the work
  after the limit resets, with no further pause and nothing asked of the
  owner.
- **Never use Fable 5.1** (order 2), and **use only Opus 5.5**, at the
  effort order 6 sets (order 5).

## 4. Use only Fable 5.2 (replaced by order 5)

This order held from 9 November 2026 until 11 November 2026, about 19:50
UTC. Order 5 replaces it; read it as history.

On 9 November 2026 the owner ordered, in the chat of the overseer session:
"Let's continue and use only Fable 5.2."

- **Every session runs on Fable 5.2 and on no other model:** the lead's
  cycles, the launcher, the watchdog, every agent and the overseer. The
  same holds for every subagent and workflow model override, for the gate's
  judge (it inherits the model of the session that calls it) and for any
  calibration or held-out run.
- **Where a document names another model** (Opus 5.5, Sonnet 5.5, Haiku 5.5
  or any other) as the model of a session, a subagent or the judge, read
  Fable 5.2. This covers the roster in `backlog.json`, the protocol, the
  briefs, the agents' prompts and the UI report. The history that records
  which model did past work stays as written.
- **Fable 5.2 is not Fable 5.1.** Order 2 stands: Fable 5.1 is never used.
- **A session started before 9 November 2026 on another model is not
  reused.** Its work is on its branch; a fresh session on Fable 5.2 takes
  the task.
- **A session that finds itself on another model does no work.** It writes
  that in its status file or handoff, and ends its turn.

## 5. Use only Opus 5.5 (its effort is set by order 6)

On 11 November 2026, at about 19:50 UTC, the owner ordered, in the chat of
the overseer session: "Let's switch to Opus 5.5 everywhere again, effort
high." This order replaces order 4. Order 6 replaces its "effort high":
where this order says effort high, read the effort order 6 sets.

- **Every session runs on Opus 5.5, at effort high, and on no other
  model:** the lead's cycles, the launcher, the watchdog, every agent and
  the overseer. The same holds for every subagent and workflow model
  override (effort high), for the gate's judge (it inherits the model of
  the session that calls it) and for any calibration or held-out run. If
  `create_session` refuses the effort setting, create the session on
  Opus 5.5 without it and say so in your status file.
- **Where a document names another model** (Fable 5.2, Sonnet 5.5,
  Haiku 5.5 or any other) as the model of a session, a subagent or the
  judge, read Opus 5.5. This covers the roster in `backlog.json`, the
  protocol, the briefs, the agents' prompts, the UI report and order 4.
  The history that records which model did past work stays as written.
- **Order 2 stands:** Fable 5.1 is never used.
- **A session started on another model is not reused.** That includes the
  Fable 5.2 sessions of 9 to 11 November 2026: the launcher, the watchdog,
  the lead's cycles and the builders K1, S1 and AIA. Their work is on their
  branches. A fresh session on Opus 5.5 takes each unfinished task: the
  lead starts the builders anew, within the cap of order 3.
- **Why the switch:** from about 05:30 UTC on 11 November 2026 every
  Fable 5.2 session of the program stood still, its seven-day limit
  reading `rejected`. The overseer interrupted them and disabled their
  launcher and watchdog, which are never re-enabled. A new launcher and a
  new watchdog on Opus 5.5 start the lead's cycles. Their IDs are in
  [`docs/progress/lead.md`](docs/progress/lead.md), "The program's
  scheduled tasks and sessions".
- **A session that finds itself on another model does no work.** It writes
  that in its status file or handoff, and ends its turn.

## 6. Effort medium by default, high for complex tasks

On 24 November 2026, at about 08:40 UTC, the owner ordered, in the chat of
the overseer session: "What I want to do to decrease the effort is by
default using Opus 5.5 Medium and then using Opus 5.5 High if the task is
complex." This order replaces order 5's "effort high". Order 5's model
rule stands (Opus 5.5 only), and so does order 2 (never Fable 5.1).

- **Effort medium is the default** for every session and subagent: the
  lead's cycles, the launcher, the watchdog, the overseer, every builder,
  and every subagent and workflow model override. The gate's judge
  inherits the effort of the session that calls it.
- **Effort high is for complex tasks.** When the lead starts or restarts a
  builder, it decides the effort from the task and records it in the
  sessions table of `docs/progress/lead.md`. A task is complex, and its
  builder runs at effort high, when any of these holds:
  - it fixes a defect rated high or critical, or touches security, auth,
    privacy, persistence, money (purses, shops, vaults) or concurrency;
  - it changes a frozen contract, a wire protocol or a stored schema, or
    spans more than one of `sim/`, `server/`, `client/` and `tools/`;
  - it is a `resync` after a failed merge candidate;
  - an earlier session on it at effort medium failed the full checks or
    review, stalled, or reported it could not finish it.
  Otherwise the builder runs at effort medium. When unsure, start at
  medium: the last rule moves the task to high if medium is not enough.
- **A subagent** runs at the effort of the session that starts it, or at
  high when that session judges its piece complex by the rules above.
- **Sessions already running** at effort high finish their current task;
  the next session on each seat follows this order. Nothing is
  interrupted for this order.
- **The launcher and the watchdog** create the lead's cycles at effort
  medium. Their stored prompts still say "effort high" (they can be
  changed only from the launcher's and the watchdog's own sessions);
  where they do, this order wins: read effort medium for the lead's
  cycles and order 6's rule for the sessions the lead creates.
- If `create_session` refuses the effort setting, create the session on
  Opus 5.5 without it and say so in your status file.

## 7. Sonnet 5.5 for simple tasks, Opus 5.5 for complex ones and for checking

On 25 November 2026 the owner ordered, in the chat of the overseer
session: "Opus 5.5 Medium for complex tasks. Sonnet 5.5 Medium for simple
tasks. Opus 5.5 High for complex tasks and to verify the work of others."
This order replaces order 5's "Opus 5.5 only" and order 6. Order 2 stands:
Fable 5.1 is never used, and neither is any model this order does not name.

- **Simple tasks: Sonnet 5.5 at effort medium.** A task is simple when
  none of the complex rules below holds: one track's own files, no frozen
  contract, no stored schema, no wire protocol, a clear `done_when`.
- **Complex tasks: Opus 5.5 at effort medium.** A task is complex when
  any of order 6's complex rules holds, or it needs judgement on how
  things look (style frames, framing rules, looks).
- **The hardest tasks: Opus 5.5 at effort high.** A task runs at high when
  it changes `sim/`, a frozen contract or a stored schema, spans more than
  one of `sim/`, `server/`, `client/` and `tools/`, is a `resync`, or an
  earlier session on it failed the checks, review or stalled.
- **Checking others' work: Opus 5.5 at effort high, always.** Before the
  lead merges any task, a verifier on Opus 5.5 at effort high (a subagent
  of the lead's cycle, or a session) reviews the task's diff against its
  `done_when` and the plan, and re-runs its checks. A task that fails the
  review goes back to its builder; it is not merged.
- **A builder that finds its task harder than its tier** says so in its
  status file and ends its turn; the lead restarts the task one tier up.
- **The lead's cycles, the launcher and the watchdog** run on Opus 5.5 at
  effort medium. Where their stored prompts say "effort high" or "Opus
  5.5 only", this order wins. The lead records each builder's model and
  effort in the sessions table of `docs/progress/lead.md`.
- If `create_session` refuses the model or effort, the lead says so with
  the exact reason in its status file and uses the next tier up, never a
  lower one and never another model.

## 8. Builders use the Superpowers skills

On 25 November 2026 the owner ordered, in the chat of the overseer
session: "Use the superpowers skill for the development", then "Use the
superpowers then". Order 7's models and efforts, and its verifier rule,
stand.

- **Every builder** working on a task uses these Superpowers skills:
  - `test-driven-development`: it writes the failing test before the fix
    or feature;
  - `systematic-debugging`: for each defect, failed check or send-back;
  - `verification-before-completion`: it re-runs the task's checks and
    reads their output before writing that the task is done;
  - `requesting-code-review`: before it hands the task to the lead.
- **The lead's verifier** (order 7) also uses
  `receiving-code-review`'s rules when it sends a task back, and the
  builder that gets the send-back uses `receiving-code-review`.
- **The repository's rules win** where a skill differs: the branch rules,
  the protocol, the frozen contracts and the never-edit paths stay as
  they are. A skill never lets a session push to main, merge, open a pull
  request, or start a session or scheduled task.
- **Where the skills come from:** on 25 November 2026 the owner chose
  ("Then option 2") to copy them into the repository, because the
  claude.ai plugin does not reach the cloud sessions. They are in
  [`docs/process/superpowers/`](docs/process/superpowers/README.md),
  from obra/superpowers at commit 22f0b46 (MIT). Each builder reads
  them there, starting with the README. If a session finds the skills
  missing, it follows the same practice from this order's list without
  them, says so in its status file, and goes on working.
- **Sessions already running** finish their current task; the next
  session on each seat follows this order.

## 9. The style frame is "Today", and the 3D must be far better

On 1 December 2026 the owner answered the style-frame question, in the
chat of the overseer session: "Today, but we need to do way way better
than this in terms of quailty for the 3D". Orders 7 and 8 stand.

- **D3 is decided: "Today".** The heist camera stays at 15 tiles and the
  crew and guards stay at their true size. Step 1a of the 3D quality plan
  drops its closer camera and its 11-tile framing work; the rest of 1a
  (edge markers, slimmer panels) stands.
- **The quality bar is raised.** The current frames are not good enough.
  The plan's targets are raised so each phase aims at a clearly higher
  finish in models, materials, lighting, ground, characters, animation
  and effects, at today's camera.
- **The overseer revises the plan, not the lead.** On 1 December 2026 the
  owner switched the overseer session to Fable 5.2 and ordered, in its
  chat: "I turned on Fable 5.2 to improve the plan so we make 100% sure
  this is way better in terms of 3D art, world characters and everything.
  We cannot have this amount of hours just barely improving each thing."
  - The overseer session, on Fable 5.2, revises
    `docs/art/3d-quality/plan.md` and records the change of size and
    hours in it. The lead starts no session for the revision.
  - This is the owner's own choice of model for the overseer's revision.
    Order 7 still sets the models of every other session, and order 2
    stands (Fable 5.2 is not Fable 5.1).
  - **Until the revised plan is on main, the lead starts no phase 1
    building task.** Phase 0's remaining work goes on.
  - **The revised plan is on main** (`edfe3450`, 1 December 2026), so
    this hold is lifted. The lead seeds phase 1 from the plan's section
    6, "First tasks, in order", and follows the plan's section 8: an art
    task merges only when its blind before-and-after comparison rates
    the gain "clear" or "large".
- **The bar is Clash of Clans level.** On 1 December 2026 the owner read
  the revised plan and ordered, in the chat of the overseer session: "The
  plan is not about matching the design quality is about doing way
  better. Closer to clash of clans level in the 3D part".
  - The bar is that game's level of finish, in Ruleborn's own world.
    The Screens v3 design's stills are not the bar. Nothing of Clash of
    Clans is copied.
  - The overseer revised the plan a second time (its "Second revision").
    Buildings and props are sculpted, painted and lit in advance, as the
    characters are, and no longer assembled from plain shapes. The plan
    grows from about 470 to about 680 hours (its section 10).
  - **The lead seeds phase 1 from the second revision's section 6:** the
    hero piece (task H) starts at once, beside tasks 1 to 3. Tasks 5 and
    6 follow the hero piece's route only as that section says.
  - The verifier also rates each art task's main picture against the
    bar (the plan's section 8, step 6).
- **The owner audits the quality once a day.** Same order: "Maybe we
  should develop a document where in this chat you reports to me and I
  audit the quality improvements once a day. Based on my feedback the
  plan adjusts".
  - Once a day the overseer reports in its chat what the 3D gained that
    day, with before and after pictures, and records the report in
    [`docs/art/3d-quality/owner-audit.md`](docs/art/3d-quality/owner-audit.md).
  - The owner's verdict and feedback are recorded under that day's
    entry, in their own words. The overseer then adjusts the plan, and
    the lead follows the adjusted plan.
  - **One review per component, several a day.** On 1 December 2026 the
    owner ordered, in the chat of the overseer session: "Let's make it so
    the audit can support more than one response per day, you can ask me
    as you go and then store each response evaluation and feedback
    separately, I would do per each component you develop". The overseer
    shows each component as soon as it is ready, as its own review on the
    audit page (R1, R2, ...), and asks the owner in its chat. Each review
    keeps its own verdict, edits and feedback, recorded apart in
    `docs/art/3d-quality/audit/owner-verdicts.json`. The daily report
    still sums up the day. The same day the owner agreed that each review
    also asks for the owner's score from 0 to 20 ("Ok then do it. But only
    for the future ones"): from R3 on, with the overseer's own score held
    back until the owner has saved (the plan's section 12, D22).
- **The overseer decides, and the owner's pictures are the bar.** On
  1 December 2026 the owner read the open decisions and ordered, in the
  chat of the overseer session: "Then you need to be the one deciding".
  The owner then sent five pictures of Clash of Clans: "Here are the
  images to help".
  - **The overseer decides** the plan's open decisions (D4, D12, D13,
    D15, D16, D18), the route after the hero piece, and each phase's
    exit. It writes each decision in the plan's section 12 on the day it
    is made. The owner's verdict in the daily audit overrules any of
    them.
  - **Four things stay the owner's alone:** the phone trial, any
    spending of money, lowering the bar, and the daily verdict.
  - **The owner's pictures are not in this repository,** because it is
    public and they show another company's game.
    [`docs/art/3d-quality/reference/README.md`](docs/art/3d-quality/reference/README.md)
    says what they show and holds the scoring sheet. The overseer adds
    the pictures only if the owner says so.
  - **Every builder of an art task reads, before it starts:** that
    reference, the plan's sections 4, 5, 6, 7 and 8, and its task card.
    Phase 1's cards are in
    [`docs/art/3d-quality/phase1-tasks.md`](docs/art/3d-quality/phase1-tasks.md);
    the hero piece's brief is
    [`docs/art/3d-quality/hero-piece.md`](docs/art/3d-quality/hero-piece.md).
    The verifier reads the reference and the plan's sections 4 and 8,
    and scores with the scoring sheet without reading the builder's
    score.
  - **The lead brings its seeded phase 1 in line with `phase1-tasks.md`.**
    The lead seeded phase 1 in cycle 223, from the second revision,
    before the cards were on main. At its next cycle it updates each
    seeded task's `done_when` from its card (the task names are the
    same), puts that reading list in each art builder's launch prompt,
    and tells the builders already running (M1, WM1, LL1) to read it.
    Where a seeded card and `phase1-tasks.md` differ, `phase1-tasks.md`
    wins. The lead does not change a card's done-when without asking the
    overseer in `docs/progress/requests.md`. While phase 1 runs it reads
    the plan's sections 6 and 12 at the start of each cycle.
  - **The plan's fourth adjustment closed its gaps.** On 1 December 2026
    the owner asked, in the chat of the overseer session: "Are there any
    gaps in the plan, if there are fix them and then make sure the plan
    reaches the agents when needed". Request OV-R2 in
    `docs/progress/requests.md` lists what the lead does at its next
    cycle. The standing rules:
    - **The verifier's result is written down.** In the cycle of each
      review the lead adds an entry to
      [`docs/art/3d-quality/audit/verdicts.md`](docs/art/3d-quality/audit/verdicts.md),
      whether the task merged or went back.
    - **The lead tells the overseer** by an entry under "Overseer" in
      the "Open" part of `docs/progress/requests.md`, in the same cycle,
      when: the hero piece has been reviewed; the first building of
      3D1-WM1-buildings has its pictures; 3D1-M1-slice is handed off; the
      lead has no task it may start; or a card and its seeded files do
      not fit and the fix would change the card's done-when.
    - **The overseer reads both** at each two-hourly check-in, answers
      within one day, and may commit its answers and decisions (the
      plan, its companion files, `requests.md`) at a check-in.
    - **3D1-SC1-screen starts at once**, on the fourth seat. The lead
      reviews and merges 3D1-LL1-shadows and 3D1-LL1-light before any
      other task that is ready. A ready task never waits for one that
      is not ready (the plan's section 12, D19).
    - **The lead opens no task of a later phase without its card on
      main.** The plan's section 7 says when the overseer writes each
      phase's cards.
    - **The overseer's session cannot message another session.** The
      lead passes the reading list and any change of card on to the
      builders already running.
  - **The overseer's model.** The owner switched the overseer session to
    Fable 5.2 for the plan's revision. When the owner switches it again,
    the overseer goes on adjusting the plan and judging on the model the
    owner sets for its session. Order 2 stands.
- **Phase 0 closes** once the owner's phone trial (3D0-OW-phone-trial)
  is done; the style-frame item is answered.

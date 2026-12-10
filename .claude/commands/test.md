---
description: Test a ticket. Runs every test Claude can automate now; writes an HTML test sheet for the ones a person must do.
argument-hint: <ticket-id>  (or paste manual test results after it)
---
Input: $ARGUMENTS
(`<id>` below = the first word of the input. Anything after it is extra context or pasted results.)

## Get ready
1. Read `tickets/<id>/CLAUDE.md` (goal, plan, how we will prove it), `test-scenarios.md` and `handoff.md`.
2. I pasted "Manual test results"? Skip to **Record manual results**.
3. Tests already written and some already run? Don't rewrite them; run only what has no result, or what changed since.

## 1. Write the tests (don't wait for my OK)
Write `test-scenarios.md`: one row per test, covering the goal, edge cases (old rows, empty values, a user without access), the other apps that read the same data, and for a bug one test that fails before the fix and passes after.
Mark each test **Auto** or **Manual**. Manual tests are one line here; their steps live only in the HTML sheet.
| Auto (Claude runs it now) | Manual (a person must do it) |
|---|---|
| SQL checks on the test DB: data saved right, counts, old rows | Needs a login Claude can't use, and the app's Simulate feature can't cover it |
| Reading the code path: access checks, validation | Would send a real email or create real records |
| Browser checks Claude can open and read | Judging how it looks: layout, print, Excel/PDF export opened in Office |

## 2. Run the Auto tests that need no app, straight away
SQL `SELECT` checks and code checks. Record pass or fail with one line of evidence each.

## 3. Browser tests (only if there are any)
- They need the app running, and you never build or start it. No URL in the ticket notes? Tell me which project to build and run, and to reply with the URL when the page opens. Do steps 4 and 5 while I build, then stop and wait.
- When I reply: save the URL in the ticket notes, check it answers (one `curl -I`; a 401 still means it is up).
- Run them in a subagent: give it the tests and the URL; it returns only a pass/fail table with one line of evidence each. It uses `playwright-cli` if installed, else Claude in Chrome; reads pages as an accessibility snapshot, not screenshots; takes a screenshot only on failure (saved in the ticket folder); checks the console for errors on every page.
- A test can't log in or gets stuck? Retry once at most, then move it to Manual.

## 4. Write the Manual test sheet (only if there are Manual tests)
1. `cp templates/manual-test.html tickets/<id>/manual-test.html` if it isn't there yet. Don't read the whole file: the `SHEET` data block is in the first 25 lines. Read and change only that block.
2. For each Manual test: who to log in or simulate as, the exact test data (find real records in the test DB, e.g. a student who fits the case), numbered steps a non-developer can follow, and what they should see. Never write passwords.
3. Tell me the file path. I open it, tick Pass, Fail or Blocked, press "Copy results for Claude" and paste it after `/test <id>`.

## Record manual results
- Read the pasted table. Fill Result and "What I saw" in `test-scenarios.md` with the round number.
- For each Fail: say the likely cause in one line. Don't fix it here.

## Safety
- Never send real emails, never submit a form that sends mail or creates real records. That test is Manual.
- No database writes. Set-up or clean-up data: give me the SQL and its rollback; I run it.
- Code changed after a failed test? Tell me to rebuild and wait. Never test old code.

## 5. Report (every time)
- Auto: X of Y passed. Manual: the sheet path, or X of Y passed in round N.
- Each failure in one line, and **what was not verified**.
- Update `handoff.md`. All passed: next step = `/work <id>` (review and commit). Any failed: next step = `/work <id>` to fix it inside the plan (or `/start <id>` if the plan itself was wrong), then `/test <id>` again.

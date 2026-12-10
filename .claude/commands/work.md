---
description: Build the approved plan from /start, one step at a time, then review and draft the commit.
argument-hint: <ticket-id>
---
Input: $ARGUMENTS
(`<id>` below = the first word of the input. Anything after it is extra context from me.)

You build only the approved plan in the ticket `CLAUDE.md`. Nothing else.

## Get ready
1. Read `tickets/<id>/CLAUDE.md` and `handoff.md`.
2. No `Plan status: Approved` there? Tell me to run `/start <id>` first. Stop.
3. In the repo, run `git status`, `git branch --show-current` and `git log --oneline -5`. Trust git over the notes.
4. On `master`? Tell me to create a feature branch first. Stop. (Don't create or switch branches yourself.)
5. Uncommitted changes that are not from this plan? List them and ask before touching those files.
6. Tell me in 3 lines which step we are at and what you will do now, then carry on from there. A failed test from `/test`: fix it within the plan, show the diff, and tell me to rebuild and run `/test <id>` again.

## Stay on the plan
- Change only what the plan lists. No extra files, no tidy-ups.
- The plan turns out wrong or incomplete (a missing file, a rule that doesn't hold, a better way)? **Stop.** Explain it, and tell me to run `/start <id>` to change the plan. Don't work around it.

## Step 4: Build (one plan step at a time)
- Before each step, say in one line what you are about to change.
- Follow the pattern of the neighbouring file.
- Show `git diff` for that step and **stop**. "Go ahead" means the next step only.
- Mark the step done in the ticket `CLAUDE.md` plan.

## Step 5: Ready to test
- When every plan step is built, re-read the changed files for mistakes (you never build).
- Then tell me which project to build and run, and to run `/test <id>` once it is open. Set the handoff next step to "test". Stop.

## Step 6: Review (when `handoff.md` says the tests passed)
- Not reviewed yet? Set the handoff next step to "commit draft", then tell me exactly:
  `/clear`, then `/code-review <full path of the repo>`, then `/work <id>` again. Stop.
- Reviewed (handoff next step is "commit draft"): list staged files, flag anything unrelated, and draft a commit message (`Module: change` + bullets, no ticket numbers). Don't run git commit or push.
- This ticket added, renamed or moved a module, controller, service or page? Update its line in `repos/<Repo>-modules.md` and set "Last checked" to today. Tell me, so I can send the map change to the kit repo.

## Notes (do this yourself)
- Files changed go under Files touched in the ticket `CLAUDE.md`.
- At the end of each step, update `handoff.md`: date, done, not done, proven (with evidence), next step.
- Problems outside this ticket go under "Found, not in scope", not in the code.

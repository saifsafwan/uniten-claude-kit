---
description: Understand a ticket and agree a plan. Changes no code.
argument-hint: <ticket-id, the folder name under tickets/>
---
Input: $ARGUMENTS
(`<id>` below = the first word of the input. Anything after it is extra context from me.)

This command reads, explains and plans. Don't change any code. The only files you write are the ticket notes.
It ends with an approved plan; `/work` builds only that plan.

## Get ready
1. No ticket id given? List the folders under `tickets/` (not `_template`) and ask which one. Stop.
2. Folder `tickets/<id>/` missing? Tell me to create it and put the requirement files in it. Stop.
3. Copy any file from `tickets/_template/` that the ticket folder doesn't have yet (use `cp`, don't read them first). Never overwrite an existing file.
4. Read the ticket folder: requirement files, `CLAUDE.md` (decisions, plan), `handoff.md` (where we stopped). Word or Excel files: extract the text with a short script. Screenshots: look at each one once. A file you can't read: tell me, don't guess its content.
5. Plan status already Approved? Tell me in 3 lines and ask: change the plan, or run `/work <id>`? Stop. If I want a change, go to Step 3 with the current plan.
6. Steps already done (see `handoff.md`)? Carry on from the next one; don't repeat them.

## Step 1: Understand
- Say what the ticket asks, in plain words. A bug: say what you understand of the report.
- List what is unclear and what you are assuming.
- Ask only the questions that change the design (3–4, not 16).
- **Stop and wait for my answers.** Questions I can't answer go under "Open questions" for my lead or the user. Never fill them with a guess.

## Step 2: Investigate (after my answers)
- Start from `repos/<Repo>-modules.md` to find the files, then check the code and the test DB before you conclude. Cite file:line. Mark what you are not sure of.
- How does it work today? What did the old system do (OldSystem)? Which pages and apps use this data?
- Simulate how the data is saved and shown on every page. Where could they disagree?
- A bug: find the root cause, not a fix. Is the same cause anywhere else?
- Searching more than a few files: use a subagent and give me only the summary.
- End with the goal in one sentence and the repo and files involved. **Stop for my OK.**

## Step 3: Options and plan (repeat until I approve)
- Give 2–3 options with trade-offs: risk, files touched, old data, rollback. Recommend one. **Stop for my pick.**
- For the option I pick, show the plan in plain words:
  - what will change, file by file, and why
  - what will **not** change
  - small numbered steps, each one I can test on its own
  - how we will prove it works (which test accounts, what to check)
  - for a new page: the closest existing page to copy, and the Resource / Permissions / MenuItem SQL
- I may push back or change things. Show the plan again and mark what changed. If my push-back changes nothing, say why.
- Open questions still affect the plan? Say so. Don't mark it Approved until they are answered or I say to go ahead without them.
- **Only when I clearly approve the plan:** write it under Plan in the ticket `CLAUDE.md` and set `Plan status: Approved (<today's date>)`. Then tell me to run `/work <id>`.

## Notes (do this yourself)
- Write my answers and choices under Decisions in the ticket `CLAUDE.md`, with today's date. Fill in Repo and Goal.
- Update `handoff.md` at the end of each step: date, where we are, open questions, next step.

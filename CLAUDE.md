# UNITEN team kit: rules for every session

Claude starts in this folder; the repos are extra working directories. Tickets live in `tickets/<id>/`; `/start <id>` understands a ticket and agrees a plan; `/work <id>` builds only that approved plan; `/test <id>` proves it.

## Apps (one shared database: a change in one app can break another)
| Repo | What |
|---|---|
| UNITEN365 | Staff portal, ASP.NET Core .NET 10, ApplicationID 100 |
| Info365 | Student portal, ASP.NET Core .NET 10, ApplicationID 104 |
| CPOnline | Conversion/BEM-GAP applicant portal, VB.NET Web Forms, AppID 60 |
| OldSystem | Legacy VB6 WebClass source (`.Dsr`), read-only reference |

@repos/UNITEN365.md
@repos/Info365.md
@repos/CPOnline.md
@repos/OldSystem.md

## Hard rules (no exceptions)
- Never run `git commit` or `git push`. Draft the message; I commit and push.
- Never build, run or test the .NET solutions yourself (`dotnet build/run/test`, `msbuild`): it is very slow and looks stuck. Re-read your edits instead, then tell me exactly what to build and run, and wait for me to say it is running. Only exception: the CPOnline compile check in its notes.
- Never discard uncommitted work (`git reset/restore/checkout/clean/stash`) without asking: some of it may be mine.
- `appsettings*.json` is blocked for you. Need a config key's value? Ask me.
- Never connect to production (`Ghost/UNITENDB`, `Sonora`, `Rocoto`, `Mirasol`).
- Database is read-only for you. Never run INSERT, UPDATE, DELETE or DDL. Give me the SQL plus a rollback; I run it.
- Never copy secrets from `appsettings*.json` / `web.config` into chat, files or code.
- Never trigger real emails: the test DB is a production restore with real addresses.
- Never guess a business rule. Unclear → ask me.
- Stay in scope. No tidy-ups nobody asked for; note other problems instead.

## Database (shared SIS schema)
- Query: `sqlcmd -S Aryan -d UnitenBackup -E -C -W -s"|" -l 15 -t 60 -Q "SET NOCOUNT ON; ..."` (full sqlcmd path in `CLAUDE.local.md` if it is not on PATH)
- `Lecturer` = staff (`NTAccount`, `RoleID` + `LecturerRole`). `Student.SID` int vs `Student.StudentID` string. `StudentStatus` NULL = active.
- `ClassesTaken.SemesterID` → `SemestersAttended.SemesterID` (per student-semester), not `Semester.SemesterID`.
- One person can hold several StudentIDs linked by `NRICNo`.
- Access: `Permissions`(RoleID, ResourceID, AccessID) → `Resource`(ApplicationID) → `AccessLevel`; menus: `ApplicationMenu` → `MenuItem`.
- Switches in `GlobalSettings`, texts in `Messages`. Semester codes look like `2026/27S1`.

## Code: readable and easy to maintain
- Keep it simple. The smallest change that solves the ticket; no abstraction for a single use.
- Copy the pattern of a good neighbouring file: same structure, helpers and naming. Reuse existing helpers before writing new ones.
- Names say what things are (`approvedStudents`, not `list2`). One method does one job; keep it short; return early instead of deep nesting.
- No magic numbers or hard-coded dates/semesters: use a named constant, `GlobalSettings` or the DB.
- Business rules live in one place (service/class), not copied into controllers and views.
- Comments explain *why*, only where the code can't. Never history ("changed for…"), never ticket numbers. No commented-out or dead code.
- Errors: never an empty `catch` or a try/catch that hides the error. Fix the cause, not the symptom (no DISTINCT, null check or test edit just to make it pass).

## Code: safe and correct
- Parameterised SQL always. Never copy the old string-built SQL helpers.
- Every action checks who the user is and what they may do (see the repo notes), POSTs use `[ValidateAntiForgeryToken]`. Validate input on the server, not just in the page.
- Multi-row writes in one transaction. Think about old rows that don't follow a new rule.
- Reads: `AsNoTracking`, filter in SQL not in memory, no query inside a loop.
- New page in UNITEN365/Info365 also needs Resource + Permissions + MenuItem SQL.

## How we work
- Save context: grep first, then read only the lines you need; never read a whole large file (e.g. `UNITEN365Extensions.cs`, a `.Dsr`). SQL: `COUNT` or `TOP 20` and only the columns you need, never whole tables.
- To find where a feature lives, read `repos/<Repo>-modules.md` first, then confirm with grep. A line that is wrong: say so and fix it in the map. A repo with no map: build one from the code with a subagent (modules, controllers, logic folders, views; no line numbers or counts), save it there and tell me.
- Cite `file:line` for every claim about code. Mark what you are not sure of.
- "Done" needs proof I can see: test output, a query result, a page. Always say what you did not verify.
- Decisions go in the ticket `CLAUDE.md` with a date, not only in chat.
- Talk to me in plain, simple English. Answer first. Tables for lists.

# UNITEN Claude Code kit

The rules, safety settings and prompts from the Claude Code training, ready to use.
Your repos stay where they are. This folder sits beside them.

This repo is private: it names internal servers and describes our apps. Don't copy it anywhere public.

## Before you start
- Claude Code installed and signed in (from the training).
- VPN on, so Claude can read the test database.

## Setup (once)

1. Clone this repo next to your repos:
   ```powershell
   cd D:\UNITEN
   git clone https://github.com/saifsafwan/uniten-claude-kit
   ```
2. In the kit folder, run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   ```
   It checks your tools (Claude Code, Git, .NET, sqlcmd, test DB access, Node.js, Playwright CLI) and says how to get anything missing. It offers to install Playwright CLI for browser tests; nothing installs without your "y".
   Then it asks which repos Claude may work in: the team apps and your own projects. Saved only on your machine (`.claude\settings.local.json`, plus a "My repos" table in `CLAUDE.local.md` so Claude knows their names).

### Choose your repos
Setup lists every repo in the folder you give and you pick by number (`1,3` or `all`). Then a menu:

| Key | What it does |
|---|---|
| `F` | Find repos in another folder and pick from the list |
| `A` | Add one repo by its full path |
| `C` | Change a repo's path (you moved or re-cloned it) |
| `R` | Remove a repo from Claude's list (the folder itself is not touched) |
| `S` / `Q` | Save and finish / quit without saving |

Change your repos any time, without the tool checks:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Repos
```
Restart Claude afterwards. Your own projects have no team notes in `repos\`; Claude builds a module map for one the first time it needs it. That map stays on your machine (git ignores it).

## Every ticket: two commands

1. Make a folder `tickets\U-123\` and put the requirement in it: documents, emails, WhatsApp text, screenshots, the user's SQL. Plain text or Markdown is cheapest for Claude to read; Word, Excel and PDF also work.
2. Start Claude in the kit folder:
   ```powershell
   cd D:\UNITEN\uniten-claude-kit
   claude
   ```

| Command | What Claude does | Changes code? |
|---|---|---|
| `/start U-123` | Reads the ticket, asks you questions, checks how the code works today, gives 2–3 options, and agrees a plan with you | No |
| `/work U-123` | Builds only the approved plan, one step at a time | Yes, one step at a time after your OK |
| `/test U-123` | Runs every test it can automate straight away (SQL, code, browser). Tests that need a person go into an HTML test sheet with steps and real test data | No |

```
/start:  Understand → Investigate → Options → Plan (repeat until you approve)
/work:   Create a feature branch first → Build (only the approved plan) → you build and run the app
/test:   Auto tests run now → Manual tests → tickets\U-123\manual-test.html
/work:   Tells you to /clear and run /code-review <repo path> → /work again drafts the commit
```

Not sure where you are? Run any of the three commands: each one reads `handoff.md` and tells you the next step.

**Manual test sheet:** open `tickets\U-123\manual-test.html` in your browser, follow the steps, tick Pass / Fail / Blocked, then press "Copy results for Claude" and paste it after `/test U-123`. After a fix, press "+ New round" to retest; each test shows last round's result.

Push back on the plan in `/start` until you know exactly what will change, then say it is approved.
`/work` won't run without an approved plan. If the plan turns out wrong while building, Claude stops and sends you back to `/start`.
Claude keeps `tickets\U-123\CLAUDE.md` (decisions, plan) and `handoff.md` (where it stopped) up to date.
Next day, or after `/clear`: run the same command again and it carries on from where it stopped.

## Tips
- Stay in the normal mode. Claude writes ticket notes without asking, and asks before every code edit. (Plan mode would block the ticket notes.)
- "Done!" is not proof. Look at the output yourself.
- Claude goes the wrong way? Press Esc and ask "What did you assume?". Wrong twice? `/clear`, then run the command again.
- You commit and push. Claude can't push, and asks before it commits.

## What is in here

| File | What it does |
|---|---|
| `CLAUDE.md` | Team rules Claude reads every session: safety, database, code quality |
| `repos\<Repo>.md` | Traps and patterns for each app (loaded every session) |
| `repos\<Repo>-modules.md` | Where features live in each app (read only when needed) |
| `.claude\commands\start.md` | `/start`: understand the ticket and agree the plan (no code changes) |
| `.claude\commands\work.md` | `/work`: build the approved plan, then review |
| `.claude\commands\test.md` | `/test`: run auto tests, write the manual test sheet |
| `templates\manual-test.html` | The manual test sheet (Claude fills in only the test data) |
| `.claude\settings.json` | Blocks reading `appsettings*.json` and `.env`, `git push`, and `dotnet build/run/test`. Asks before `git commit` and before anything that throws away uncommitted work. Lets Claude write ticket notes and run read-only git without asking. |
| `tickets\_template\` | Notes files Claude adds to each ticket |
| `setup.ps1` | Checks your tools and lets you add, change or remove the repos Claude works in. Safe to run again; `-Repos` skips the tool checks. |

Your `tickets\` folders, `settings.local.json` and the `repos\` notes for your own projects stay on your machine (see `.gitignore`).

## Getting updates
```powershell
cd D:\UNITEN\uniten-claude-kit
git pull
```
Your tickets and personal settings are not in git, so pulling never touches them.

## Improving the kit
- **Module maps:** Claude checks them against the code, fixes a wrong line when it finds one, and updates them when a ticket adds or moves a module. If Claude changed a map, send it as a pull request.
- **Prompts and rules:** found a better wording for a command or a rule Claude keeps missing? Change the file and send a pull request.
- Things only true on your machine go in `CLAUDE.local.md` in the kit folder. It is never shared.

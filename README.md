# UNITEN Claude Code kit

Everything from the Claude Code training, ready to use: team rules, safety settings and three commands for working on a ticket.

> This repo is private. It names internal servers and describes our apps. Don't copy it anywhere public.

## Quick start

You need: Claude Code installed and signed in, and VPN on (so Claude can read the test database).

**1. Get the kit** (any folder is fine, your projects can stay where they are):
```powershell
cd D:\UNITEN
git clone https://github.com/saifsafwan/uniten-claude-kit
cd uniten-claude-kit
```

**2. Run setup:**
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

**3. Start Claude in the kit folder:**
```powershell
claude
```

That's it. Setup does two things:

| Step | What happens |
|---|---|
| Checks your tools | Claude Code, Git, .NET, sqlcmd, test DB, Node.js, Playwright CLI. Tells you how to get anything missing. Installs nothing without your "y". |
| Asks for your projects | Give it the folder that holds your projects. It lists them, you pick by number (`1,3` or `all`). |

## Working on a ticket

```
Put the ticket in a folder  →  /start  →  /work  →  /test
                               (plan)     (build)   (prove)
```

**1.** Make a folder `tickets\U-123\` and drop the requirement in: documents, emails, WhatsApp text, screenshots, SQL. Plain text is cheapest for Claude to read; Word, Excel and PDF also work.

**2.** In Claude, run the commands in order:

| Command | What Claude does | Changes code? |
|---|---|---|
| `/start U-123` | Reads the ticket, asks you questions, checks the code and the test DB, gives 2–3 options, and agrees a plan with you | No |
| `/work U-123` | Makes a feature branch, then builds only the approved plan, one step at a time. You build and run the app. | Yes, after your OK on each step |
| `/test U-123` | Runs every test it can (SQL, code, browser). Tests that need a person go into `tickets\U-123\manual-test.html` | No |

After testing, `/work` tells you to `/clear` and run `/code-review`, then `/work U-123` again drafts the commit message.

**Lost?** Run any of the three commands. Each one reads the ticket's `handoff.md` and tells you the next step. This also works the next day or after `/clear`.

**Manual test sheet:** open `manual-test.html` in your browser, follow the steps, tick Pass / Fail / Blocked, press **Copy results for Claude**, and paste after `/test U-123`. After a fix, press **+ New round** to test again.

## Tips

| Situation | Do this |
|---|---|
| The plan isn't clear yet | Keep pushing back in `/start` until you know exactly what will change. `/work` won't start without an approved plan. |
| Claude says "Done!" | That's not proof. Look at the output yourself. |
| Claude goes the wrong way | Press Esc and ask "What did you assume?". Wrong twice: `/clear` and run the command again. |
| Which mode? | Stay in normal mode. Plan mode stops Claude writing the ticket notes. |
| Committing | You commit and push. Claude can't push, and asks before it commits. |

## Change your projects later

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Repos
```

This skips the tool checks and opens the project menu:

| Key | What it does |
|---|---|
| `F` | Find projects in a folder and pick from the list |
| `A` | Add one project by its full path |
| `C` | Change a project's path (you moved or re-cloned it) |
| `R` | Remove a project from Claude's list (the folder itself is not touched) |
| `S` / `Q` | Save / quit without saving |

Restart Claude afterwards. Your project list is saved only on your machine.

Your own projects (not the four team apps) have no team notes yet. Claude writes a map of a project the first time it needs one; that map stays on your machine.

## Getting updates

```powershell
cd D:\UNITEN\uniten-claude-kit
git pull
```
Your tickets, project list and personal notes are not in git, so pulling never touches them.

## What's in the kit

| File | What it does |
|---|---|
| `CLAUDE.md` | Team rules Claude reads every session: safety, database, code quality |
| `repos\<App>.md` | Traps and patterns for each team app |
| `repos\<App>-modules.md` | Where features live in each app (read only when needed) |
| `.claude\commands\` | The `/start`, `/work` and `/test` commands |
| `.claude\settings.json` | Safety: blocks reading `appsettings*.json` and `.env`, `git push`, and `dotnet build/run/test`. Asks before `git commit` or anything that throws away work. |
| `templates\manual-test.html` | The manual test sheet |
| `tickets\_template\` | Notes files Claude adds to each ticket |
| `setup.ps1` | Checks your tools and manages your project list |

Only on your machine (never shared): `tickets\`, `.claude\settings.local.json`, `CLAUDE.local.md` (your personal notes for Claude), and notes for your own projects in `repos\`.

## Improving the kit

- **Module maps:** Claude fixes a wrong line when it finds one and updates a map when a ticket adds or moves a module. If a team app's map changed, send it as a pull request.
- **Prompts and rules:** found a better wording, or a rule Claude keeps missing? Change the file and send a pull request.

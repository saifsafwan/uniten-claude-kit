# UNITEN365 (staff portal)

## Rules
- Email safety valves must stay on outside prod: `SMTP:RedirectAllTo` set, `ASPAS:EmailLive=false`.
- Don't touch other teams' modules (ASPAS, Procurement, Finance, Residence…) unless asked.

## Traps the code won't tell you quickly
- Every action checks `await this.VerifyAccess("<Resource>", "ReadAccess|WriteAccess")` (ApplicationID 100); false → `RedirectToAction("NoAccess","Home")`.
- New page = code + idempotent SQL in `UNITEN365/Scripts/` adding Resource + Permissions + MenuItem (template `ProgramCoordinatorAccess.sql`). Menu is session-cached: sign out/in.
- `GetLecturerIDAsync()` returns the **simulated** user (`SimulateUser`); pass `Simulate:false` for the real actor in audit fields.
- `AppLogger` middleware (`Classes/UNITEN365Lib.cs`) runs every request: logs to `UNITEN365Log`, unknown NTAccount → `/Home/NoAccess`, exceptions written to response.
- Legacy helpers in `Classes/UNITEN365Extensions.cs` build SQL by string concat — pass constants only, don't copy.
- `Data/UNITEN365Context.cs`, `Startup.cs`, `_Layout.cshtml` are edited daily by others: append, don't reorder.
- EF is database-first, no migrations. Schema changes = separate SQL script + DBA.

## New-code shape
Thin controller `: UNITEN365Controller` → logic in `Classes/<Domain>/` or `Services/` (`AddScoped` in `Startup.cs`) → `Models/ViewModels/<Feature>/`, `Models/Queries/<Feature>/` → `Views/<Controller>/` → `wwwroot/css|js/<module>.*`. Async, `AsNoTracking` reads, `[HttpPost, ValidateAntiForgeryToken]`.

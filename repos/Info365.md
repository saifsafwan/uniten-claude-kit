# Info365 (student portal)

## Rules
- Keep `ThesisEmail:*` overrides set outside production (they stop COGS mail reaching real supervisors/students).

## Traps
- Current student = `await this.GetStudentID()`: `STUDENT\<id>` login, or the simulated student for staff with `Simulate Student` access. Empty string = not a student → deny.
- One person can have several StudentIDs (NRIC-linked); use `GetLinkedStudentIDsAsync()` for combined views.
- Menu is built in `HomeController.Index` (not middleware). Students see every `MenuItem.StudentVisible=1` (ApplicationID 104) — no per-item permission, so student actions must check eligibility themselves.
- `HomeController.Index` gates students with redirects (document upload, DASS survey) — don't break that order.
- Staff actions: `VerifyAccess("<Resource>", "WriteAccess")`, Resource.ApplicationID 104 (only ~9 resources).
- Models use namespace `UNITEN365.Models`; `Data/UNITEN365Context.cs` is a separate copy from the UNITEN365 repo — cross-repo features (COGS) must match columns in both.
- `_Layout.cshtml` loads two Syncfusion EJ2 versions (23.2.4 + 32.1.19); don't add a third.
- Legacy helpers in `Classes/Info365Extensions.cs` build SQL by string concat — pass trusted values only, don't copy.

## New-code shape
Controller `: Info365Controller` → logic in `Repositories/` or `Services/` (`AddScoped` in `Startup.cs`) → `Views/<Controller>/` → `wwwroot/css/<module>.css`. Async, `AsNoTracking`, `[HttpPost, ValidateAntiForgeryToken]`, parameterised SQL.

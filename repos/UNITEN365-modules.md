# Where features live: UNITEN365

Last checked: 2026-12-10. A starting point, not a fact: confirm with grep before relying on it.
Paths are relative to the `UNITEN365/` project folder inside the repo.

## Core plumbing
| File | Key members | Notes |
|---|---|---|
| `Startup.cs` | DI (`AddScoped` services, DbContexts, HttpClients, Session), pipeline | Add new services here |
| `Classes/UNITEN365Controller.cs` | `_context`, `GetContext()`, `GetConnectionString()` | Base controller |
| `Classes/UNITEN365Controller2.cs` | + `IConfiguration`, `GetConfiguration()` | Use when config is needed |
| `Classes/UNITEN365Extensions.cs` | `VerifyAccess`, `GetLecturerIDAsync`, `GetNTAccountAsync`, `GetServerTime`, `GetGlobalSettingValue`, `GetMessage`, `GetReportURL*`, `DisplayMessage`, `GetStudentIDAsync`, `GetUserSettings*`, approval-chain helpers (PR/claims/BKKM/ASPAS) | Extension methods on controllers; very large file, grep it |
| `Classes/UNITEN365Lib.cs` | `AppLogger`, `GetAppMenu`, `GetAppMenuLecturer`, `TimerService`, `BeginLogging/EndLogging` | Runs on every request |
| `Classes/ViewRender.cs` | `IViewRender`: render a view to string (emails) | |
| `Helper/EmailHelper.cs` | `SendEmail(EmailModel)` | Honour `SMTP:RedirectAllTo` |
| `Data/UNITEN365Context.cs` | DbSets, `OnModelCreating` | Main DB |
| `Data/*Context.cs` | YES, OBE, UniHelpdesk, ConfirmA, CRBS, BackupDB, Moodle | Other DBs |

## Newer module structure (follow this)
| Module | Controller | Logic | ViewModels | Assets |
|---|---|---|---|---|
| Advising Menu | `AdvisingMenuController` | `Classes/Advising/AdvisingMenuQueries.cs`, `AdvisingDetailsBuilder.cs` | `Models/ViewModels/Advising/` | `css/advising.css`, `js/advising-table.js` |
| Program Coordinators | `ProgramCoordinatorsController` | `Classes/ProgramCoordinators/ProgramCoordinatorService.cs` | `Models/ViewModels/ProgramCoordinators/` | `css/coordinator.css`, `js/program-picker.js` |
| Registrar Lecturer Timetable | `RegistrarLecturerTimetableController` | `Classes/LecturerTimetable/LecturerTimetableBuilder.cs`, `Classes/Timetable/*` | `Models/ViewModels/RegistrarLecturerTimetable/`, `Models/Queries/RegistrarLecturerTimetable/` | `css/registrar-lecturer-timetable.css`, `css/timetable-grid.css` |
| Class Meetings / attendance | `ClassMeetingsController` | `Services/ClassRegistrationService.cs` | `Models/ViewModels/ClassMeetings/` | |
| Scheduling / clashes | `SchedulingController`, `ClashesController`, `GenerateTimetableAssignStudentController` | `Services/ClashResolverService.cs` | `Models/ViewModels/ClashesVM.cs` | `Views/Shared/_SchedulingStepper.cshtml` |
| COGS (postgrad) | `CogsThesis*`, `CogsProjectProgress*` | `Repositories/*`, `Services/PgrsService.cs` | `Models/ViewModels/CogsThesisTitles/` | `css/postgraduate.css`, `Views/Shared/_CogsStyles.cshtml` |
| Admissions | `AdmissionsController` | `Services/AdmissionsService.cs`, `OfferLetterService.cs` | `Models/ViewModels/Admissions/` | `css/admissions.css`, `js/admissions-detail.js` |
| Bus tracking | `LiveBusController`, `BusSchedulesController` | `Services/BusPositionService.cs`, `BusScheduleService.cs` | `Models/Transport/` | `css/livebus.css`, `js/livebus.js` |

## Admin / platform pages
| Controller | Role |
|---|---|
| `RolesController`, `ResourcesController`, `AccessLevelsController` | Access model |
| `MenuItemsController`, `ApplicationMenusController` | Navigation |
| `SimulateUsersController` | Impersonate a lecturer |
| `MessagesController` | DB-driven texts |
| `HomeController` | `NoAccess`, `ClosedMessage`, `CustomMessage` pages |

## Shared views
`Views/Shared/`: `_Layout`, `_StudentBanner`, `_AttachmentsCard`, `_NoPending`, `_SchedulingStepper`, `_ResidenceRankingTable`, `Advising/AdvisingDetails`, `Components/*` (view components).

## Scripts
| File | Purpose |
|---|---|
| `Scripts/ProgramCoordinatorAccess.sql` | Template: create Resource, grant Permissions, add MenuItem (idempotent) |

# Where features live: Info365

Last checked: 2026-12-10. A starting point, not a fact: confirm with grep before relying on it.
Paths are relative to the repo root.

## Core
| File | Key members |
|---|---|
| `Startup.cs` | Auth (WS-Fed + cookie), Session 30 min, `AddScoped` repositories, DbContexts |
| `Info365Lib.cs` | `AppLogger`, `GetAppMenu`, `GetAppMenuLecturer`, `GetAppMenuStudent` |
| `Classes/Info365Controller.cs` | `_context`, `GetSmtpHost` |
| `Classes/Info365Extensions.cs` | `GetStudentID`, `GetLecturerIDAsync`, `VerifyAccess`, `GetGlobalSettingValue`, `GetMessage`, `GetNRICNoIDAsync` / `GetLinkedStudentIDsAsync`, eligibility checks, `GetReportURL` |
| `Classes/HelpdeskController.cs`, `OBEOSController.cs`, `UNITEN365Controller.cs` | Bases for Helpdesk / OBE / staff-context controllers |
| `Helper/EmailHelper.cs` | Email sending |

## Feature areas
| Area | Controllers | Logic |
|---|---|---|
| Home / gating / menu | `HomeController` | `Info365Lib.GetAppMenu*` |
| Registration & classes | `RegistrationController`, `ClassesController`, `FutureClassesController`, `RepeatsController`, `PrereqExemptedsController`, `SemesterExtraCreditsController` | `Repositories/RegistrationRepository.cs` |
| Advising | `AdvisorMeetingsController`, `MeetingAttendeesController`, `StudyPlansController` | `FixedAdvisingActive`, `CheckAdvisingStart`, `GetAdvisingSemesterID` |
| COGS (postgrad) | `CogsThesisTitlesController`, `CogsThesisProgressController`, `ProgressReportController`, `StudentProjectAreasController` | `Services/PgrsService.cs`, `Repositories/Thesis*`, `ProgressReportRepository`, `MarksRepository` |
| Program choice / transfer | `ApplicableProgram*Controller`, `AppliedToBEMsController`, `AppliedToGraduatesController` | `Repositories/ApplicantRepository.cs` |
| Residence | `Apartment*Controller` | |
| Financial aid | `FinancialAidRequestsController`, `BanksController` | |
| Documents | `DocumentsController`, `DocumentUploadRequestsController`, `AttachmentsController` | `PermissionUploadDocument` |
| Evaluations / surveys | `LecturerEvaluations*Controller`, `SurveyResponsesController` | `EvaluationComplete`, `CheckLecturerEvaluationActive` |
| Student status & profile | `StudentsController`, `StudentStatusRequestsController`, `NextOfKinsController`, `SiblingsController`, `PersonInsurancesController`, `StudentConsentsController`, `StudentDeclarationsController` | |
| Visa / international | `StudentVisaApplicationsController` | `International` |
| Exam | `ExamDictionaryRequestsController`, `MuetGradeStudentRequestsController` | |
| Helpdesk | `HDDocketsController`, `HelpdeskStudentsController` | `HelpdeskContext`, `ModelsHelpdesk/` |
| Admin | `ApplicationMenusController`, `MenuItemsController`, `ResourcesController`, `PermissionsController`, `MessagesController`, `SimulateStudentsController`, `StudentAdminController` | `Repositories/StudentAdminRepository.cs` |
| Misc | `ParkingApplicationsController`, `VehicleStickerRequestBundlesController`, `CheckpointLogsController`, `StaffCheckInsController`, `ReinstatementAppealsController`, `ExternalStudentActivitiesController` | |

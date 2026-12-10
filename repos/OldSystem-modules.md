# Where features live: OldSystem

Last checked: 2026-12-10. This code never changes, so the line numbers below stay valid.
Paths are relative to the OldSystem folder.

## Grep recipes (run instead of reading files)
```bash
grep -n "Private Sub AdvisorMenu_" Registration.Dsr          # all handlers of one WebItem
grep -n "URLFor(AdvisorMenu" *.Dsr                            # who links to it
grep -n "NextItem = AdvisorMenu" *.Dsr                        # who redirects to it
grep -niE "from\s+studyplan|join\s+studyplan" *.Dsr | head    # where a table is used
grep -n "VerifyAccess(\"Advisor\"" *.Dsr                      # resource checks
grep -nE "^(Private|Public) (Sub|Function) " test.Dsr         # routine index
```
Then read only that range, e.g. `sed -n '14909,14990p' Registration.Dsr`.

## Shared helpers (line numbers per file)
| File | Code starts | `WebClass_Start` | `LogCurrentError` | `VerifyAccess` | `GetNTAccount` |
|---|---|---|---|---|---|
| `Registration.Dsr` | 10854 | 78788 | 79239 | 82713 | 82765 |
| `test.Dsr` | 4550 | 42696 | 43017 | 43058 | 43275 |
| `Ticketing.Dsr` | 1833 | 17296 | 17329 | 17345 | 18169 |

## WebItem groups
### Registration.Dsr (staff, "Online Student Records")
| Area | WebItems (examples) |
|---|---|
| Registration / add-drop | `RegistrationMenu`, `RegisterStudent`, `AddDropMenu`, `DropSubject`, `SwitchClass`, `WaitList`, `Preregistered`, `Overload`, `ExtraCredits` |
| Classes / timetable | `ClassMenu`, `AddClass`, `CloneClass`, `ClassGroup*`, `ClassTimeTable`, `TimeSlot*`, `Clash*`, `ClassNotice` |
| Prerequisites / study plan | `PrereqMenu`, `CheckPrereq`, `AddPrereqExemption`, `StudyPlanMenu`, `BypassStudyPlan*`, `CoreSubjectGroup`, `EquivalentSubject` |
| Grading / results | `GradingMenu`, `EnterGrades`, `AmendGrade`, `GradeAnalysis`, `GradeSummary*`, `CalculateGPA`, `PrintTranscript`, `SenateSummary` |
| Advisor | `AdvisorMenu`, `Advisor`, `AdvisorList`, `AdvisorUnknown`, `AdvisorMeeting`, `AdvisorNotes`, `SearchAdvisee` |
| Credit transfer / pre-transfer | `CreditTransferMenu`, `Transfer*`, `PreTransfer*` |
| Student records | `FindStudent`, `Biodata`, `StudentStatus`, `StatusChangeHistory`, `ChangeStudentID`, `ChangeLevel`, `ChangeCollege`, `Visa*`, `StudentMobility` |
| Sponsor / finance | `SponsorMenu`, `Sponsor*`, `Ledger`, `Loan`, `AdaHutang`, `APGMenu`, `APGFine` |
| Discipline / activities | `DisciplineMenu`, `DisciplineCase*`, `ActivityMenu`, `Activity*`, `Club`, `CommunityService` |
| Exams / MUET | `ExamList`, `ExamSessions`, `MUETMenu`, `MUET*` |
| Graduation / foundation | `GraduationMenu`, `GraduateStudents`, `FoundationMenu`, `FoundationCGPA`, `DiplomaToDegree`, `TracerStudy` |
| Applicants / programmes | `FindApplicant`, `AddApplicant`, `ApplicableProgram*`, `Program*`, `VisiblePrograms` |
| Enrolment stats | `EnrollmentMenu`, `EnrollmentBy*`, `RegistrationSummary` |
| Admin / platform | `AdminMenu`, `Users`, `Roles`, `Resources`, `Permission*`, `Pages*`, `Printer*`, `ServerLog`, `SQLQuery`, `SMS*`, `EMail*`, `Ticket*` |

### test.Dsr (staff academic, "Online Student Records")
| Area | WebItems (examples) |
|---|---|
| Advising reports | `AdvisingMenu`, `AdvisingBDJ`, `AdvisingPrerequisites`, `AcademicAdvising`, `StudentAdvising` |
| Scheduling | `SchedulingMenu`, `AutoSchedule`, `HillClimber`, `DraftTimetable`, `ViewDraft`, `FixedMenu`, `Fixed*`, `ScheduleClass`, `Reschedule`, `LecturerReserved`, `Back2BackLecturer` |
| Exam timetable | `ExamTableMenu`, `ExamTable*`, `AutoExam`, `ExamRoom`, `ExamSessions` |
| Utilisation / stats | `RoomUtilization`, `TimeUtilization`, `LecturerUtilization`, `StatsMenu`, `IntakeStats`, `GraduationKPI`, `Demographics` |
| Programme structure / OBE | `ProgramStructure`, `ProgramSubjects`, `Accreditation`, `AddOutcome`, `BLLevel` |
| Projects / FYP | `ProjectTitleMenu`, `ProjectTitle`, `ProjectArea*`, `Supervisor*`, `SupervisedStudents`, `Milestones` |
| Staff profile / research | `StaffProfileMenu`, `Staff*`, `ResearchMenu`, `Publication*` |
| Lecturer evaluation | `LecturerEvaluationMenu`, `Evaluation*` |
| Classes / attendance | `MyClasses`, `ClassAttendance`, `FindClass`, `IncreaseCapacity`, `MoveSubject`, `ClassGroupReassignment` |
| Mass / show-cause | `MassMenu`, `Mass*`, `ShowCause`, `TunjukSebab` |

### Ticketing.Dsr (student self-service, "Uniten Info")
| Area | WebItems |
|---|---|
| Registration | `Register`, `Unregister`, `DropClassRequest`, `WithdrawClass`, `Withdraw`, `Repeat`, `Prereq`, `TicketTime`, `CurrentClass`, `TimeTable` |
| Advising | `Advising`, `AdvisorMeeting`, `AdvisorTest`, `StudyPlan*` |
| Results / exams | `Results`, `Exam`, `Remark`, `ReleaseDetails` |
| Finance | `Debt`, `LedgerBalance`, `InvoiceDetails`, `ProformaDetails`, `SubjectFees`, `iPay`, `FlyWire` |
| Profile | `Biodata`, `NextOfKin`, `AddNOK`, `Dependent`, `UpdateDetails`, `LecturerPhoto` |
| Residence / services | `ApplyApartment`, `CurrentApartment`, `Parking` |
| Graduation / misc | `ApplyToGraduate`, `Convocation`, `DiplomaToDegree`, `BEM`, `LecturerEvaluation`, `Survey`, `ConsentStatement`, `ProjectTitle`, `ProjectArea` |

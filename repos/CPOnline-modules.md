# Where features live: CPOnline

Last checked: 2026-12-10. A starting point, not a fact: confirm with grep before relying on it.
Paths are relative to the repo root.

## App_Code (shared logic)
| File | Key members | Used by |
|---|---|---|
| `Uniten.vb` | `Version`, `GetNTAccount`, `VerifyAccess`, `GetActiveIntakeID` (GlobalSettings `CPOnlineApplicationSemesterCode`), `GetSemesterID(intakeid)`, `GetSemesterEdescription(IntakeID)`, `GetEIntakeID`, `GetApplicantIntakeID`, `GetChoice1`, `GetApplicantNationality`, `Offered/Accepted/Completed/ChkFinalize/CheckNotQualified`, `GetConsentStatementApplicant`, `CheckConsent`, `AddApplicantConsent` (parameterised), `RegOnlineDate`/`ClosedRegOnlineDate` (GlobalSettings), `GetStudentID`, `CheckRegisteredStudentID`, `CheckPreRegisteredStudentID` ('PR'), `CheckRegisteredStudentIDChangeStatus`, `CheckStudentStatusActive` (StudentStatus NULL), `GetProgramID` (hard-coded IDs), `GetStudentProgramID` (lowest ProgramID with the same name) | Everything |
| `UnitenProcess.vb` | `GenerateStudentID` → SP `RegisterStudentID`; notification/doc/payment writes | ApplicationStatus, staff |
| `Subject.vb` | `GetSubjectID(code)`, `CheckSubjectExist`, `CheckSubjectAccepted` | ApplicationStatus, staff |
| `PaymentProcess.vb` | `GetPaymenttFeeStatus`, `CheckRegFeeForRegister`, FPX/Flywire helpers | ApplicationStatus, FPX |
| `SendEmail.vb` | `EmailAcceptedOffer`, `EmailActivateStudentID`, … (hard-coded BCC staff list) | Applicant pages |
| `SystemMessage.vb` | `GetMessageText(desc)` LIKE match, `GetMessageTextFromID` | All pages |
| `Applicant.vb` | `GetApplicantTypeID`, `GetDateAccepted` | ApplicationStatus |
| `PrintHelper.vb` | `PrintWebControl(ctrl)` | `print.aspx` |
| `DatasetApplicantOnlineDetails.xsd` | Typed dataset for RDLC letters | Letters |

## Applicant/
| Page | Role | Notes |
|---|---|---|
| `Student.master(.vb)` | Layout, session guard, **menu by applicant state** | Big If/Else; wrong `Menu1.Items(n)` fails silently |
| `ApplicationStatus.aspx(.vb)` | Offer/accept/payment/registration status; calls `GenerateStudentID` | DetailsView row indexes are hard-coded |
| `RegisterStudentID.aspx(.vb)` | Activates Student (PR → NULL), email, NotificationLog | Reached via a link in a DB message |
| `SubjectRegistration.aspx(.vb)` | BEM-GAP subject registration | |
| `Consent.aspx(.vb)` | Consent pattern (checkbox + Submit + red message) | Model for new consent UI |
| `ApplicantForm.aspx(.vb)` | Application form | Largest page |
| `OfferLetter`, `AcceptanceLetter` | RDLC letters | |
| `ChangePassword`, `Logout`, `SessionExpired`, `ErrorUploading`, `RegistrationInfo`, `ApplicationClosed` | Misc | |

## Staff/ & root admin
| Page | Role | Access resource |
|---|---|---|
| `Staff/BEMGAP.aspx` | GAP applicant list, subject offer | Coordinator GAP / Transfer Credit GAP |
| `Staff/SubjectTransfer.aspx` | Offer subjects (`ApplicantOnlineSubject` insert), reset | Coordinator |
| `Staff/ApplicantDetailsGAP.aspx` | GAP applicant details | Coordinator GAP |
| `Staff/Find.aspx`, `NotificationHistory.aspx` | Search, notification log | |
| `SubjectTransferCreditApprove.aspx` + `AddTransferDetails.aspx` | Transfer credit into `Transfer` for active GAP students | Admin / Coordinator |
| `Messages.aspx` | Edit `Messages` texts | Admin |
| `PageIndex.aspx` | Open programmes | Admin |

## FPX/
`Epayment.aspx` (build payment container, redirect to FPX), `FPXReceipt.aspx` (return URL from `web.config` `ReturnURL`).

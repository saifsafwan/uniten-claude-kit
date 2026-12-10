# CPOnline (BEM-GAP applicant portal)

## Rules
- VB.NET Web Forms **Web Site** project (no .vbproj), .NET Framework 4.8.1, synchronous ADO.NET.
- Compile check allowed (writes only to a temp folder): `& "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe" -v /CPOnline -p "<CPOnline repo path>" -fixednames <temp dir>` → exit 0, 4 known BC42024 warnings. Without `-fixednames` it can fail with "Circular file references".
- `SendEmail.vb` sends real mail (SMTP `raudhah`, BCC staff) — don't trigger accept/activate flows without warning me.
- Don't touch money/student-creation paths casually: `FPX/*`, `PaymentProcess.vb`, SP `RegisterStudentID`.

## Traps
- Applicant identity is only `Session("ApplicantOnlineID")`; staff = Windows auth + `Uniten.VerifyAccess` (SP `VerifyAccessDotNet`, AppID 60).
- Applicant menu = big If/Else in `Applicant/Student.master.vb`; wrong `Menu1.Items(n)` index fails silently (empty Catch).
- `Global.asax` swallows all errors and logs every request to `Unifiedlog` (running the site = DB writes).
- Subject lists for transfer credit are hard-coded in ≥4 files — change all or none.
- New DB code: `Public Shared` function in an `App_Code` class, parameterised (`AddWithValue`), `SqlTransaction` for multi-row writes. Legacy code concatenates SQL — don't copy.
- Texts from `Messages` (`SystemMessage.GetMessageText`), windows/dates from `GlobalSettings` (`CPOnline*`).

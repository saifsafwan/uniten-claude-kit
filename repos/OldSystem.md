# OldSystem (legacy VB6 WebClass source) — reference only

## Rules
- Read-only. Don't edit, reformat or "fix" these files; they're the record of legacy behaviour.
- **Never read a whole `.Dsr`** (up to 83k lines). Grep for `Private Sub <WebItem>_`, `URLFor(<WebItem>`, `NextItem = <WebItem>`, then read only those line ranges.
- Skip each file's designer header (before `Attribute VB_Name`: Registration L10854, test L4550, Ticketing L1833).
- Port behaviour and rules, not patterns (string-built SQL, `Response.Write` HTML, framesets).

## Which file
| File | Was | Successor |
|---|---|---|
| `Registration.Dsr` | Staff student-records system | UNITEN365 |
| `test.Dsr` | Staff academic: scheduling, exam table, advising reports, staff profile | UNITEN365 |
| `Ticketing.Dsr` | Student self-service ("Uniten Info") | Info365 |

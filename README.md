# CareerConnect — Job Fair Management System

A database-driven desktop application for managing university job fairs — built for FAST-NUCES
Islamabad as a Database Systems course project. Covers the full job fair lifecycle: student
registration, recruiter/company onboarding, interview scheduling, booth check-ins, and
placement analytics, across four distinct user roles.

## User roles

- **Students** — build a profile, browse job fairs, search/filter openings, apply, schedule
  interviews, track application status.
- **Recruiters** — manage company profile, post job openings, review and shortlist applications,
  schedule interviews, record hiring outcomes (subject to TPO approval).
- **TPO Administrators** — approve/reject user accounts, schedule job fair events, assign booth
  locations, generate system-wide reports.
- **Booth Coordinators** — verify student check-ins at the event, log attendance, track booth
  traffic.

## Screenshots

**Login & authentication**

![Login](screenshots/02_login.png)

**Student dashboard — job search, applications, interviews**

![Student dashboard](screenshots/03_student_dashboard.png)
![Job search and apply](screenshots/04_job_search_apply.png)

**Recruiter dashboard — job postings, application review**

![Recruiter dashboard](screenshots/07_recruiter_dashboard.png)
![Application review](screenshots/09_application_review.png)

**TPO Admin dashboard — event management, reports**

![Admin dashboard](screenshots/14_admin_dashboard.png)
![Reports and analytics](screenshots/16_reports_analytics.png)

**Booth coordinator — check-ins**

![Booth coordinator dashboard](screenshots/19_booth_coordinator_dashboard.png)

*Full walkthrough with all screens available in `BD_PROJECT_REPORT.pdf`.*

## Database design

Normalized to 3NF, with 21 tables covering the full domain: `Users`, `Students`, `Recruiters`,
`BoothCoordinators`, `Companies`, `JobFairEvents`, `EventBooths`, `JobPostings`, `Applications`,
`InterviewSlots`, `Interviews`, `BoothCheckIns`, `Placements`, `Notifications`, `AuditLogs`, and
more — with foreign keys and constraints enforcing data integrity throughout.

All core operations (authentication, registration, job search, interview scheduling, report
generation) are implemented as **SQL Server stored procedures** rather than inline queries from
the application — 34 stored procedures in total, covering auth, job/event management, and
analytical reporting.

### Reports implemented

- Student participation (department-wise registration, GPA distribution, top skills)
- Recruiter activity (interviews per company, offer-to-application ratios)
- Placement statistics (placement % by department, average salary by program)
- Event performance (booth traffic, peak participation hours)

## Tech stack

C# · Windows Forms (.NET Framework 4.7.2) · SQL Server · T-SQL Stored Procedures

## What's in this repo

- `CareerConnect/` — C# Windows Forms application (`Forms/` for the 5 role-based dashboards and
  login/register screens, `Utils/` for the database connection layer). Each form defines its UI
  directly within its `.cs` file (`InitializeComponent()` and all control field declarations
  included inline), so no separate Visual Studio Designer files are needed to build the project.
- `Database/` — full schema (`CareerConnectDB.sql`, `SetupDatabase.sql`), stored procedures
  split by domain (auth, jobs, events, reports), and sample seed data.
- `screenshots/` — UI screenshots from the project report.
- `BD_PROJECT_REPORT.pdf` — full project report and documentation with complete UI walkthrough.
- `CareerConnect.sln` — Visual Studio solution file.

## How to run it

**Requirements:** Visual Studio 2019+, SQL Server (with SQLCMD mode enabled in SSMS), .NET
Framework 4.7.2

1. In SQL Server Management Studio, open `Database/SetupDatabase.sql` and run it — it
   automatically runs the schema, all stored procedures, and sample data scripts in the correct
   order (enable **SQLCMD Mode** under the Query menu first, since this script uses `:r` includes).
2. Open `CareerConnect.sln` in Visual Studio.
3. Update the connection string in `CareerConnect/App.config` (and the fallback string in
   `CareerConnect/Utils/DatabaseHelper.cs`) to point to your SQL Server instance.
4. Build and run.

### Default login credentials (from sample data)

| Role | Email | Password |
|---|---|---|
| Admin | admin@fast.edu.pk | admin123 |
| Booth Coordinator | coord1@fast.edu.pk | coord123 |
| Recruiter | recruiter1@systemsltd.com | rec123 |

New Student accounts can be created via the Register screen, then approved by logging in as
Admin — the seed data above does not include a ready-made student login.

## Known limitation

Of the five sample-data scripts referenced by `SetupDatabase.sql`, only `SampleData_Part1.sql`
contains data (admin, booth coordinator, recruiter, and company records). `SampleData_Part2.sql`
through `SampleData_Part5.sql` are empty in this export, so the seeded job postings, job fair
events, student records, applications, and interviews described in the original project brief
are not included — student accounts and further sample data would need to be created manually
via the app's Register screens.

## License

MIT

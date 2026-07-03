-- StoredProcedures_Reports.sql
-- Reporting and Analytics Stored Procedures

USE CareerConnectDB;
GO

-- Student Participation Report
CREATE OR ALTER PROCEDURE sp_StudentParticipationReport
    @EventID INT = NULL
AS
BEGIN
    -- Department-wise registration counts
    SELECT 
        s.DegreeProgram,
        COUNT(*) AS StudentCount,
        AVG(s.CGPA) AS AverageCGPA,
        MIN(s.CGPA) AS MinimumCGPA,
        MAX(s.CGPA) AS MaximumCGPA,
        COUNT(CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN 1 END) AS CheckedInCount,
        CAST(COUNT(CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN 1 END) AS FLOAT) / 
        CAST(COUNT(*) AS FLOAT) * 100 AS CheckedInPercentage
    FROM 
        Students s
        INNER JOIN EventParticipation ep ON s.StudentID = ep.StudentID
    WHERE 
        (@EventID IS NULL OR ep.EventID = @EventID)
    GROUP BY 
        s.DegreeProgram
    ORDER BY 
        StudentCount DESC;
        
    -- GPA distribution across applicants
    SELECT 
        CASE 
            WHEN s.CGPA >= 3.5 THEN '3.5 - 4.0'
            WHEN s.CGPA >= 3.0 THEN '3.0 - 3.49'
            WHEN s.CGPA >= 2.5 THEN '2.5 - 2.99'
            WHEN s.CGPA >= 2.0 THEN '2.0 - 2.49'
            ELSE 'Below 2.0'
        END AS GPARange,
        COUNT(*) AS StudentCount,
        CAST(COUNT(*) AS FLOAT) / (SELECT COUNT(*) FROM Students) * 100 AS Percentage
    FROM 
        Students s
        INNER JOIN EventParticipation ep ON s.StudentID = ep.StudentID
    WHERE 
        (@EventID IS NULL OR ep.EventID = @EventID)
    GROUP BY 
        CASE 
            WHEN s.CGPA >= 3.5 THEN '3.5 - 4.0'
            WHEN s.CGPA >= 3.0 THEN '3.0 - 3.49'
            WHEN s.CGPA >= 2.5 THEN '2.5 - 2.99'
            WHEN s.CGPA >= 2.0 THEN '2.0 - 2.49'
            ELSE 'Below 2.0'
        END
    ORDER BY 
        CASE 
            WHEN GPARange = '3.5 - 4.0' THEN 1
            WHEN GPARange = '3.0 - 3.49' THEN 2
            WHEN GPARange = '2.5 - 2.99' THEN 3
            WHEN GPARange = '2.0 - 2.49' THEN 4
            ELSE 5
        END;
        
    -- Top skills among students
    SELECT 
        sk.SkillName,
        sk.Category,
        COUNT(*) AS StudentCount,
        CAST(COUNT(*) AS FLOAT) / (SELECT COUNT(*) FROM Students) * 100 AS Percentage,
        SUM(CASE WHEN ss.ProficiencyLevel = 'Expert' THEN 1 ELSE 0 END) AS ExpertCount,
        SUM(CASE WHEN ss.ProficiencyLevel = 'Advanced' THEN 1 ELSE 0 END) AS AdvancedCount,
        SUM(CASE WHEN ss.ProficiencyLevel = 'Intermediate' THEN 1 ELSE 0 END) AS IntermediateCount,
        SUM(CASE WHEN ss.ProficiencyLevel = 'Beginner' THEN 1 ELSE 0 END) AS BeginnerCount
    FROM 
        Skills sk
        INNER JOIN StudentSkills ss ON sk.SkillID = ss.SkillID
        INNER JOIN Students s ON ss.StudentID = s.StudentID
        LEFT JOIN EventParticipation ep ON s.StudentID = ep.StudentID
    WHERE 
        (@EventID IS NULL OR ep.EventID = @EventID)
    GROUP BY 
        sk.SkillName, sk.Category
    ORDER BY 
        StudentCount DESC;
END;
GO

-- Recruiter Activity Report
CREATE OR ALTER PROCEDURE sp_RecruiterActivityReport
    @EventID INT = NULL
AS
BEGIN
    -- Total interviews conducted per company
    SELECT 
        c.CompanyID,
        c.CompanyName,
        c.Industry,
        COUNT(DISTINCT jf.JobID) AS JobPostingsCount,
        COUNT(DISTINCT a.ApplicationID) AS ApplicationsReceived,
        COUNT(DISTINCT CASE WHEN a.Status = 'Shortlisted' THEN a.ApplicationID END) AS ShortlistedCount,
        COUNT(DISTINCT i.InterviewID) AS InterviewsScheduled,
        COUNT(DISTINCT CASE WHEN i.InterviewStatus = 'Completed' THEN i.InterviewID END) AS InterviewsCompleted,
        COUNT(DISTINCT CASE WHEN i.Outcome = 'Offered' THEN i.InterviewID END) AS OffersExtended,
        COUNT(DISTINCT p.PlacementID) AS OffersAccepted,
        CASE 
            WHEN COUNT(DISTINCT CASE WHEN i.Outcome = 'Offered' THEN i.InterviewID END) > 0 
            THEN CAST(COUNT(DISTINCT p.PlacementID) AS FLOAT) / 
                 CAST(COUNT(DISTINCT CASE WHEN i.Outcome = 'Offered' THEN i.InterviewID END) AS FLOAT) * 100 
            ELSE 0 
        END AS OfferAcceptanceRate,
        AVG(ISNULL(i.StudentRating, 0)) AS AverageStudentRating
    FROM 
        Companies c
        LEFT JOIN JobPostings jf ON c.CompanyID = jf.CompanyID
        LEFT JOIN Applications a ON jf.JobID = a.JobID
        LEFT JOIN Interviews i ON a.ApplicationID = i.ApplicationID
        LEFT JOIN Placements p ON a.ApplicationID = p.ApplicationID
    WHERE 
        (@EventID IS NULL OR jf.EventID = @EventID)
    GROUP BY 
        c.CompanyID, c.CompanyName, c.Industry
    ORDER BY 
        InterviewsScheduled DESC;
        
    -- Average ratings given to recruiters by students
    SELECT 
        c.CompanyName,
        u.FirstName + ' ' + u.LastName AS RecruiterName,
        r.Position,
        AVG(i.RecruiterRating) AS AverageRating,
        COUNT(i.RecruiterRating) AS RatingCount,
        COUNT(DISTINCT a.StudentID) AS StudentsInterviewed
    FROM 
        Interviews i
        INNER JOIN Applications a ON i.ApplicationID = a.ApplicationID
        INNER JOIN JobPostings jp ON a.JobID = jp.JobID
        INNER JOIN Recruiters r ON jp.PostedBy = r.RecruiterID
        INNER JOIN Users u ON r.RecruiterID = u.UserID
        INNER JOIN Companies c ON jp.CompanyID = c.CompanyID
    WHERE 
        i.RecruiterRating IS NOT NULL
        AND (@EventID IS NULL OR jp.EventID = @EventID)
    GROUP BY 
        c.CompanyName, u.FirstName, u.LastName, r.Position
    ORDER BY 
        AverageRating DESC;
END;
GO

-- Placement Statistics Report
CREATE OR ALTER PROCEDURE sp_PlacementStatisticsReport
    @EventID INT = NULL
AS
BEGIN
    -- Overall placement percentages
    SELECT 
        'Overall' AS Category,
        COUNT(DISTINCT s.StudentID) AS TotalStudents,
        COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) AS StudentsAttended,
        COUNT(DISTINCT a.StudentID) AS StudentsApplied,
        COUNT(DISTINCT CASE WHEN a.Status IN ('Shortlisted', 'Interviewed', 'Offered', 'Accepted') THEN a.StudentID END) AS StudentsShortlisted,
        COUNT(DISTINCT CASE WHEN i.InterviewStatus = 'Completed' THEN a.StudentID END) AS StudentsInterviewed,
        COUNT(DISTINCT CASE WHEN i.Outcome = 'Offered' THEN a.StudentID END) AS StudentsOffered,
        COUNT(DISTINCT p.StudentID) AS StudentsPlaced,
        CASE 
            WHEN COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) > 0 
            THEN CAST(COUNT(DISTINCT p.StudentID) AS FLOAT) / 
                 CAST(COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) AS FLOAT) * 100 
            ELSE 0 
        END AS PlacementPercentage,
        AVG(ISNULL(p.OfferSalary, 0)) AS AverageSalary
    FROM 
        Students s
        LEFT JOIN EventParticipation ep ON s.StudentID = ep.StudentID
        LEFT JOIN Applications a ON s.StudentID = a.StudentID
        LEFT JOIN Interviews i ON a.ApplicationID = i.ApplicationID
        LEFT JOIN Placements p ON a.ApplicationID = p.ApplicationID
        LEFT JOIN JobPostings jp ON a.JobID = jp.JobID
    WHERE 
        (@EventID IS NULL OR ep.EventID = @EventID)
        AND (@EventID IS NULL OR jp.EventID = @EventID);
        
    -- Placement rates per department
    SELECT 
        s.DegreeProgram,
        COUNT(DISTINCT s.StudentID) AS TotalStudents,
        COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) AS StudentsAttended,
        COUNT(DISTINCT a.StudentID) AS StudentsApplied,
        COUNT(DISTINCT CASE WHEN a.Status IN ('Shortlisted', 'Interviewed', 'Offered', 'Accepted') THEN a.StudentID END) AS StudentsShortlisted,
        COUNT(DISTINCT CASE WHEN i.InterviewStatus = 'Completed' THEN a.StudentID END) AS StudentsInterviewed,
        COUNT(DISTINCT CASE WHEN i.Outcome = 'Offered' THEN a.StudentID END) AS StudentsOffered,
        COUNT(DISTINCT p.StudentID) AS StudentsPlaced,
        CASE 
            WHEN COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) > 0 
            THEN CAST(COUNT(DISTINCT p.StudentID) AS FLOAT) / 
                 CAST(COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN s.StudentID END) AS FLOAT) * 100 
            ELSE 0 
        END AS PlacementPercentage,
        AVG(ISNULL(p.OfferSalary, 0)) AS AverageSalary
    FROM 
        Students s
        LEFT JOIN EventParticipation ep ON s.StudentID = ep.StudentID
        LEFT JOIN Applications a ON s.StudentID = a.StudentID
        LEFT JOIN Interviews i ON a.ApplicationID = i.ApplicationID
        LEFT JOIN Placements p ON a.ApplicationID = p.ApplicationID
        LEFT JOIN JobPostings jp ON a.JobID = jp.JobID
    WHERE 
        (@EventID IS NULL OR ep.EventID = @EventID)
        AND (@EventID IS NULL OR jp.EventID = @EventID)
    GROUP BY 
        s.DegreeProgram
    ORDER BY 
        PlacementPercentage DESC;
        
    -- Average salary by degree program
    SELECT 
        s.DegreeProgram,
        AVG(p.OfferSalary) AS AverageSalary,
        MIN(p.OfferSalary) AS MinimumSalary,
        MAX(p.OfferSalary) AS MaximumSalary,
        COUNT(p.PlacementID) AS PlacementCount
    FROM 
        Placements p
        INNER JOIN Students s ON p.StudentID = s.StudentID
        INNER JOIN Applications a ON p.ApplicationID = a.ApplicationID
        INNER JOIN JobPostings jp ON a.JobID = jp.JobID
    WHERE 
        (@EventID IS NULL OR jp.EventID = @EventID)
    GROUP BY 
        s.DegreeProgram
    ORDER BY 
        AverageSalary DESC;
END;
GO

-- Event Performance Report
CREATE OR ALTER PROCEDURE sp_EventPerformanceReport
    @EventID INT
AS
BEGIN
    -- Basic event statistics
    SELECT 
        e.EventID,
        e.EventName,
        e.StartDate,
        e.EndDate,
        e.Venue,
        e.MaxBooths,
        COUNT(DISTINCT b.BoothID) AS AssignedBooths,
        COUNT(DISTINCT c.CompanyID) AS ParticipatingCompanies,
        COUNT(DISTINCT jp.JobID) AS TotalJobPostings,
        COUNT(DISTINCT a.ApplicationID) AS TotalApplications,
        COUNT(DISTINCT i.InterviewID) AS TotalInterviews,
        COUNT(DISTINCT p.PlacementID) AS TotalPlacements,
        COUNT(DISTINCT ep.StudentID) AS RegisteredStudents,
        COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN ep.StudentID END) AS AttendedStudents,
        CASE 
            WHEN COUNT(DISTINCT ep.StudentID) > 0 
            THEN CAST(COUNT(DISTINCT CASE WHEN ep.AttendanceStatus = 'Checked-In' THEN ep.StudentID END) AS FLOAT) / 
                 CAST(COUNT(DISTINCT ep.StudentID) AS FLOAT) * 100 
            ELSE 0 
        END AS AttendanceRate
    FROM 
        JobFairEvents e
        LEFT JOIN EventBooths b ON e.EventID = b.EventID
        LEFT JOIN Companies c ON b.CompanyID = c.CompanyID
        LEFT JOIN JobPostings jp ON e.EventID = jp.EventID
        LEFT JOIN Applications a ON jp.JobID = a.JobID
        LEFT JOIN Interviews i ON a.ApplicationID = i.ApplicationID
        LEFT JOIN Placements p ON a.ApplicationID = p.ApplicationID
        LEFT JOIN EventParticipation ep ON e.EventID = ep.EventID
    WHERE 
        e.EventID = @EventID
    GROUP BY 
        e.EventID, e.EventName, e.StartDate, e.EndDate, e.Venue, e.MaxBooths;
        
    -- Booth traffic statistics
    SELECT 
        b.BoothID,
        b.BoothNumber,
        c.CompanyName,
        COUNT(bc.CheckInID) AS TotalVisits,
        COUNT(DISTINCT bc.StudentID) AS UniqueVisitors,
        AVG(CAST(DATEDIFF(MINUTE, bc.CheckInTime, LEAD(bc.CheckInTime) OVER (PARTITION BY bc.StudentID ORDER BY bc.CheckInTime)) AS FLOAT)) AS AvgVisitDurationMinutes,
        MAX(bc.CheckInTime) AS LastCheckIn,
        MIN(bc.CheckInTime) AS FirstCheckIn
    FROM 
        EventBooths b
        INNER JOIN Companies c ON b.CompanyID = c.CompanyID
        LEFT JOIN BoothCheckIns bc ON b.BoothID = bc.BoothID
    WHERE 
        b.EventID = @EventID
    GROUP BY 
        b.BoothID, b.BoothNumber, c.CompanyName
    ORDER BY 
        TotalVisits DESC;
        
    -- Peak participation hours
    SELECT 
        DATEPART(HOUR, bc.CheckInTime) AS HourOfDay,
        COUNT(*) AS CheckInCount,
        COUNT(DISTINCT bc.StudentID) AS UniqueStudentCount
    FROM 
        BoothCheckIns bc
        INNER JOIN EventBooths b ON bc.BoothID = b.BoothID
    WHERE 
        b.EventID = @EventID
    GROUP BY 
        DATEPART(HOUR, bc.CheckInTime)
    ORDER BY 
        CheckInCount DESC;
        
    -- Coordinator performance
    SELECT 
        u.FirstName + ' ' + u.LastName AS CoordinatorName,
        b.BoothNumber,
        c.CompanyName,
        COUNT(bc.CheckInID) AS StudentsCheckedIn,
        MIN(bc.CheckInTime) AS FirstCheckIn,
        MAX(bc.CheckInTime) AS LastCheckIn,
        DATEDIFF(HOUR, MIN(bc.CheckInTime), MAX(bc.CheckInTime)) AS HoursActive
    FROM 
        BoothCoordinators bc
        INNER JOIN Users u ON bc.CoordinatorID = u.UserID
        INNER JOIN EventBooths b ON bc.CoordinatorID = b.AssignedCoordinatorID
        INNER JOIN Companies c ON b.CompanyID = c.CompanyID
        LEFT JOIN BoothCheckIns bci ON b.BoothID = bci.BoothID AND bci.CheckedBy = bc.CoordinatorID
    WHERE 
        b.EventID = @EventID
    GROUP BY 
        u.FirstName, u.LastName, b.BoothNumber, c.CompanyName
    ORDER BY 
        StudentsCheckedIn DESC;
END;
GO 
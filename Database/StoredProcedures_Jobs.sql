-- CareerConnect Stored Procedures - Job Postings
-- Job postings, requirements, and skills management

USE CareerConnectDB;
GO

-- Create a new job posting
CREATE OR ALTER PROCEDURE sp_CreateJobPosting
    @RecruiterID INT,
    @CompanyID INT,
    @EventID INT,
    @JobTitle NVARCHAR(100),
    @JobType NVARCHAR(20),
    @Department NVARCHAR(50),
    @MinSalary DECIMAL(10, 2),
    @MaxSalary DECIMAL(10, 2),
    @Location NVARCHAR(100),
    @Description NVARCHAR(MAX),
    @Requirements NVARCHAR(MAX),
    @ApplicationDeadline DATE,
    @Positions INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if user is a recruiter for this company
    IF NOT EXISTS (
        SELECT 1 FROM CompanyRecruiters
        WHERE RecruiterID = @RecruiterID AND CompanyID = @CompanyID
    )
    BEGIN
        SELECT 0 AS Success, 'You do not have permission to create job postings for this company' AS Message
        RETURN
    END
    
    -- Check if event exists and is upcoming or ongoing
    IF NOT EXISTS (
        SELECT 1 FROM JobFairEvents
        WHERE EventID = @EventID AND Status IN ('Upcoming', 'Ongoing')
    )
    BEGIN
        SELECT 0 AS Success, 'Job fair event not found or is not accepting new job postings' AS Message
        RETURN
    END
    
    -- Validate input
    IF @JobType NOT IN ('Internship', 'Full-time', 'Part-time', 'Contract')
    BEGIN
        SELECT 0 AS Success, 'Invalid job type. Must be Internship, Full-time, Part-time, or Contract' AS Message
        RETURN
    END
    
    IF @MinSalary > @MaxSalary
    BEGIN
        SELECT 0 AS Success, 'Minimum salary cannot be greater than maximum salary' AS Message
        RETURN
    END
    
    IF @ApplicationDeadline < GETDATE()
    BEGIN
        SELECT 0 AS Success, 'Application deadline must be in the future' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Insert job posting
        INSERT INTO JobPostings (CompanyID, EventID, JobTitle, JobType, Department, MinSalary, MaxSalary, 
                               Location, Description, Requirements, PostedDate, ApplicationDeadline, Positions, IsActive)
        VALUES (@CompanyID, @EventID, @JobTitle, @JobType, @Department, @MinSalary, @MaxSalary, 
               @Location, @Description, @Requirements, GETDATE(), @ApplicationDeadline, @Positions, 1)
        
        DECLARE @JobID INT = SCOPE_IDENTITY()
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@RecruiterID, 'Create', 'JobPosting', @JobID, 
                'Created job posting: ' + @JobTitle + ' for Company ID: ' + CAST(@CompanyID AS NVARCHAR), 
                GETDATE())
        
        -- Get company and event details for notification
        DECLARE @CompanyName NVARCHAR(100)
        DECLARE @EventName NVARCHAR(100)
        
        SELECT @CompanyName = CompanyName FROM Companies WHERE CompanyID = @CompanyID
        SELECT @EventName = EventName FROM JobFairEvents WHERE EventID = @EventID
        
        -- Create notifications for admin to review job posting
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        SELECT UserID, 'New Job Posting', 
               @CompanyName + ' posted a new job: ' + @JobTitle + ' for the ' + @EventName + ' event.',
               GETDATE(), 'JobPosting', @JobID
        FROM Users WHERE UserRole = 'Admin'
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job posting created successfully' AS Message, @JobID AS JobID
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to create job posting: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Update a job posting
CREATE OR ALTER PROCEDURE sp_UpdateJobPosting
    @RecruiterID INT,
    @JobID INT,
    @JobTitle NVARCHAR(100),
    @JobType NVARCHAR(20),
    @Department NVARCHAR(50),
    @MinSalary DECIMAL(10, 2),
    @MaxSalary DECIMAL(10, 2),
    @Location NVARCHAR(100),
    @Description NVARCHAR(MAX),
    @Requirements NVARCHAR(MAX),
    @ApplicationDeadline DATE,
    @Positions INT,
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if job posting exists
    DECLARE @CompanyID INT
    DECLARE @EventID INT
    
    SELECT @CompanyID = CompanyID, @EventID = EventID
    FROM JobPostings
    WHERE JobID = @JobID
    
    IF @CompanyID IS NULL
    BEGIN
        SELECT 0 AS Success, 'Job posting not found' AS Message
        RETURN
    END
    
    -- Check if user is a recruiter for this company
    IF NOT EXISTS (
        SELECT 1 FROM CompanyRecruiters
        WHERE RecruiterID = @RecruiterID AND CompanyID = @CompanyID
    )
    BEGIN
        SELECT 0 AS Success, 'You do not have permission to update job postings for this company' AS Message
        RETURN
    END
    
    -- Check if event is still upcoming or ongoing
    IF NOT EXISTS (
        SELECT 1 FROM JobFairEvents
        WHERE EventID = @EventID AND Status IN ('Upcoming', 'Ongoing')
    )
    BEGIN
        SELECT 0 AS Success, 'Job fair event is no longer accepting updates to job postings' AS Message
        RETURN
    END
    
    -- Validate input
    IF @JobType NOT IN ('Internship', 'Full-time', 'Part-time', 'Contract')
    BEGIN
        SELECT 0 AS Success, 'Invalid job type. Must be Internship, Full-time, Part-time, or Contract' AS Message
        RETURN
    END
    
    IF @MinSalary > @MaxSalary
    BEGIN
        SELECT 0 AS Success, 'Minimum salary cannot be greater than maximum salary' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Update job posting
        UPDATE JobPostings
        SET JobTitle = @JobTitle,
            JobType = @JobType,
            Department = @Department,
            MinSalary = @MinSalary,
            MaxSalary = @MaxSalary,
            Location = @Location,
            Description = @Description,
            Requirements = @Requirements,
            ApplicationDeadline = @ApplicationDeadline,
            Positions = @Positions,
            IsActive = @IsActive
        WHERE JobID = @JobID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@RecruiterID, 'Update', 'JobPosting', @JobID, 
                'Updated job posting: ' + @JobTitle, 
                GETDATE())
        
        -- If job is deactivated, notify applicants
        IF @IsActive = 0
        BEGIN
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            SELECT a.StudentID, 'Job Posting Closed', 
                   'The job posting for ' + @JobTitle + ' that you applied to has been closed.',
                   GETDATE(), 'JobPosting', @JobID
            FROM Applications a
            WHERE a.JobID = @JobID AND a.Status IN ('Pending', 'Shortlisted')
            
            -- Update pending applications to rejected
            UPDATE Applications
            SET Status = 'Rejected',
                Notes = ISNULL(Notes, '') + CHAR(13) + CHAR(10) + 'Job posting was closed by the recruiter on ' + 
                        CONVERT(NVARCHAR, GETDATE(), 106)
            WHERE JobID = @JobID AND Status = 'Pending'
        END
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job posting updated successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to update job posting: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Delete a job posting
CREATE OR ALTER PROCEDURE sp_DeleteJobPosting
    @RecruiterID INT,
    @JobID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if job posting exists
    DECLARE @CompanyID INT
    DECLARE @JobTitle NVARCHAR(100)
    
    SELECT @CompanyID = CompanyID, @JobTitle = JobTitle
    FROM JobPostings
    WHERE JobID = @JobID
    
    IF @CompanyID IS NULL
    BEGIN
        SELECT 0 AS Success, 'Job posting not found' AS Message
        RETURN
    END
    
    -- Check if user is a recruiter for this company
    IF NOT EXISTS (
        SELECT 1 FROM CompanyRecruiters
        WHERE RecruiterID = @RecruiterID AND CompanyID = @CompanyID
    )
    BEGIN
        SELECT 0 AS Success, 'You do not have permission to delete job postings for this company' AS Message
        RETURN
    END
    
    -- Check if there are any applications for this job
    IF EXISTS (SELECT 1 FROM Applications WHERE JobID = @JobID)
    BEGIN
        SELECT 0 AS Success, 'Cannot delete job posting with existing applications. Deactivate it instead.' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Delete job skills first
        DELETE FROM JobSkills WHERE JobID = @JobID
        
        -- Delete job posting
        DELETE FROM JobPostings WHERE JobID = @JobID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@RecruiterID, 'Delete', 'JobPosting', @JobID, 
                'Deleted job posting: ' + @JobTitle, 
                GETDATE())
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job posting deleted successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to delete job posting: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Add required skills to a job posting
CREATE OR ALTER PROCEDURE sp_AddJobSkills
    @RecruiterID INT,
    @JobID INT,
    @SkillsList NVARCHAR(MAX) -- Comma-separated list of SkillID:IsRequired pairs (e.g., "1:1,2:0,3:1")
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if job posting exists
    DECLARE @CompanyID INT
    
    SELECT @CompanyID = CompanyID
    FROM JobPostings
    WHERE JobID = @JobID
    
    IF @CompanyID IS NULL
    BEGIN
        SELECT 0 AS Success, 'Job posting not found' AS Message
        RETURN
    END
    
    -- Check if user is a recruiter for this company
    IF NOT EXISTS (
        SELECT 1 FROM CompanyRecruiters
        WHERE RecruiterID = @RecruiterID AND CompanyID = @CompanyID
    )
    BEGIN
        SELECT 0 AS Success, 'You do not have permission to modify job postings for this company' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Create a temporary table to parse the skills list
        CREATE TABLE #TempSkills (
            SkillID INT,
            IsRequired BIT
        )
        
        -- Parse the skills list
        DECLARE @Delimiter CHAR(1) = ','
        DECLARE @PairDelimiter CHAR(1) = ':'
        DECLARE @StartPosition INT = 1
        DECLARE @EndPosition INT
        DECLARE @Length INT = LEN(@SkillsList)
        
        WHILE @StartPosition <= @Length
        BEGIN
            -- Find the next delimiter
            SET @EndPosition = CHARINDEX(@Delimiter, @SkillsList, @StartPosition)
            
            -- If no more delimiters, set end position to the end of the string
            IF @EndPosition = 0
                SET @EndPosition = @Length + 1
            
            -- Extract the pair
            DECLARE @Pair NVARCHAR(100) = SUBSTRING(@SkillsList, @StartPosition, @EndPosition - @StartPosition)
            
            -- Parse the pair into SkillID and IsRequired
            DECLARE @PairSplit INT = CHARINDEX(@PairDelimiter, @Pair)
            
            IF @PairSplit > 0
            BEGIN
                DECLARE @SkillID INT = TRY_CAST(SUBSTRING(@Pair, 1, @PairSplit - 1) AS INT)
                DECLARE @IsRequired BIT = TRY_CAST(SUBSTRING(@Pair, @PairSplit + 1, LEN(@Pair) - @PairSplit) AS BIT)
                
                -- Skip invalid values
                IF @SkillID IS NOT NULL AND @IsRequired IS NOT NULL
                BEGIN
                    -- Check if the skill exists
                    IF EXISTS (SELECT 1 FROM Skills WHERE SkillID = @SkillID)
                    BEGIN
                        INSERT INTO #TempSkills (SkillID, IsRequired)
                        VALUES (@SkillID, @IsRequired)
                    END
                END
            END
            
            -- Move to the next pair
            SET @StartPosition = @EndPosition + 1
        END
        
        -- Remove existing skills
        DELETE FROM JobSkills WHERE JobID = @JobID
        
        -- Add new skills
        INSERT INTO JobSkills (JobID, SkillID, IsRequired)
        SELECT @JobID, SkillID, IsRequired
        FROM #TempSkills
        
        -- Clean up
        DROP TABLE #TempSkills
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@RecruiterID, 'Update', 'JobSkills', @JobID, 
                'Updated required skills for job posting', 
                GETDATE())
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job skills updated successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        
        -- Clean up in case of error
        IF OBJECT_ID('tempdb..#TempSkills') IS NOT NULL
            DROP TABLE #TempSkills
        
        SELECT 0 AS Success, 'Failed to update job skills: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Get job postings for a specific event
CREATE OR ALTER PROCEDURE sp_GetJobPostingsByEvent
    @EventID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT jp.JobID, jp.CompanyID, c.CompanyName, jp.JobTitle, jp.JobType, jp.Department,
           jp.MinSalary, jp.MaxSalary, jp.Location, jp.Description, jp.Requirements,
           jp.PostedDate, jp.ApplicationDeadline, jp.Positions, jp.IsActive,
           (SELECT COUNT(*) FROM Applications a WHERE a.JobID = jp.JobID) AS ApplicationCount
    FROM JobPostings jp
    JOIN Companies c ON jp.CompanyID = c.CompanyID
    WHERE jp.EventID = @EventID
    ORDER BY jp.PostedDate DESC
END
GO

-- Get job postings for a specific company
CREATE OR ALTER PROCEDURE sp_GetJobPostingsByCompany
    @CompanyID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT jp.JobID, jp.EventID, e.EventName, e.EventDate, jp.JobTitle, jp.JobType, jp.Department,
           jp.MinSalary, jp.MaxSalary, jp.Location, jp.Description, jp.Requirements,
           jp.PostedDate, jp.ApplicationDeadline, jp.Positions, jp.IsActive,
           (SELECT COUNT(*) FROM Applications a WHERE a.JobID = jp.JobID) AS ApplicationCount
    FROM JobPostings jp
    JOIN JobFairEvents e ON jp.EventID = e.EventID
    WHERE jp.CompanyID = @CompanyID
    ORDER BY e.EventDate DESC, jp.PostedDate DESC
END
GO

-- Get job details including skills
CREATE OR ALTER PROCEDURE sp_GetJobDetails
    @JobID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Job details
    SELECT jp.JobID, jp.CompanyID, c.CompanyName, jp.EventID, e.EventName, e.EventDate,
           jp.JobTitle, jp.JobType, jp.Department, jp.MinSalary, jp.MaxSalary, jp.Location,
           jp.Description, jp.Requirements, jp.PostedDate, jp.ApplicationDeadline, jp.Positions, jp.IsActive,
           (SELECT COUNT(*) FROM Applications a WHERE a.JobID = jp.JobID) AS ApplicationCount
    FROM JobPostings jp
    JOIN Companies c ON jp.CompanyID = c.CompanyID
    JOIN JobFairEvents e ON jp.EventID = e.EventID
    WHERE jp.JobID = @JobID
    
    -- Job skills
    SELECT s.SkillID, s.SkillName, js.IsRequired, sc.CategoryName
    FROM JobSkills js
    JOIN Skills s ON js.SkillID = s.SkillID
    LEFT JOIN SkillCategories sc ON s.CategoryID = sc.CategoryID
    WHERE js.JobID = @JobID
    ORDER BY js.IsRequired DESC, s.SkillName
    
    -- Booth information
    SELECT eb.BoothID, eb.BoothNumber, eb.Location
    FROM EventBooths eb
    JOIN JobPostings jp ON eb.EventID = jp.EventID AND eb.CompanyID = jp.CompanyID
    WHERE jp.JobID = @JobID
    
    -- Application statistics
    SELECT 
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID) AS TotalApplications,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Pending') AS PendingCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Shortlisted') AS ShortlistedCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Rejected') AS RejectedCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Interviewed') AS InterviewedCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Offered') AS OfferedCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Accepted') AS AcceptedCount,
        (SELECT COUNT(*) FROM Applications WHERE JobID = @JobID AND Status = 'Declined') AS DeclinedCount
END
GO

-- Search job postings
CREATE OR ALTER PROCEDURE sp_SearchJobPostings
    @EventID INT = NULL,
    @JobType NVARCHAR(20) = NULL,
    @MinSalary DECIMAL(10, 2) = NULL,
    @Keywords NVARCHAR(100) = NULL,
    @SkillIDs NVARCHAR(MAX) = NULL -- Comma-separated list of skill IDs (e.g., "1,2,3")
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Create a temporary table to parse the skills list
    CREATE TABLE #TempSkills (
        SkillID INT
    )
    
    -- If skills are specified, parse them
    IF @SkillIDs IS NOT NULL AND @SkillIDs <> ''
    BEGIN
        DECLARE @Delimiter CHAR(1) = ','
        DECLARE @StartPosition INT = 1
        DECLARE @EndPosition INT
        DECLARE @Length INT = LEN(@SkillIDs)
        
        WHILE @StartPosition <= @Length
        BEGIN
            -- Find the next delimiter
            SET @EndPosition = CHARINDEX(@Delimiter, @SkillIDs, @StartPosition)
            
            -- If no more delimiters, set end position to the end of the string
            IF @EndPosition = 0
                SET @EndPosition = @Length + 1
            
            -- Extract the skill ID
            DECLARE @SkillID INT = TRY_CAST(SUBSTRING(@SkillIDs, @StartPosition, @EndPosition - @StartPosition) AS INT)
            
            -- Skip invalid values
            IF @SkillID IS NOT NULL
            BEGIN
                -- Check if the skill exists
                IF EXISTS (SELECT 1 FROM Skills WHERE SkillID = @SkillID)
                BEGIN
                    INSERT INTO #TempSkills (SkillID)
                    VALUES (@SkillID)
                END
            END
            
            -- Move to the next skill ID
            SET @StartPosition = @EndPosition + 1
        END
    END
    
    -- Get matching jobs
    SELECT jp.JobID, jp.CompanyID, c.CompanyName, c.LogoURL, jp.EventID, e.EventName, e.EventDate,
           jp.JobTitle, jp.JobType, jp.Department, jp.MinSalary, jp.MaxSalary, jp.Location,
           jp.PostedDate, jp.ApplicationDeadline, jp.Positions,
           CASE 
               WHEN (SELECT COUNT(*) FROM #TempSkills) > 0 THEN
                   (SELECT COUNT(*) FROM JobSkills js JOIN #TempSkills ts ON js.SkillID = ts.SkillID WHERE js.JobID = jp.JobID)
               ELSE 0
           END AS MatchingSkillCount,
           (SELECT STRING_AGG(s.SkillName, ', ') FROM JobSkills js JOIN Skills s ON js.SkillID = s.SkillID WHERE js.JobID = jp.JobID AND js.IsRequired = 1) AS RequiredSkills
    FROM JobPostings jp
    JOIN Companies c ON jp.CompanyID = c.CompanyID
    JOIN JobFairEvents e ON jp.EventID = e.EventID
    WHERE jp.IsActive = 1
      AND (@EventID IS NULL OR jp.EventID = @EventID)
      AND (@JobType IS NULL OR jp.JobType = @JobType)
      AND (@MinSalary IS NULL OR jp.MaxSalary >= @MinSalary)
      AND (@Keywords IS NULL OR jp.JobTitle LIKE '%' + @Keywords + '%' OR jp.Description LIKE '%' + @Keywords + '%' OR c.CompanyName LIKE '%' + @Keywords + '%')
      AND jp.ApplicationDeadline >= GETDATE()
      AND e.Status IN ('Upcoming', 'Ongoing')
      AND (
            (SELECT COUNT(*) FROM #TempSkills) = 0
            OR jp.JobID IN (
                SELECT js.JobID
                FROM JobSkills js
                JOIN #TempSkills ts ON js.SkillID = ts.SkillID
            )
          )
    ORDER BY 
        CASE 
            WHEN (SELECT COUNT(*) FROM #TempSkills) > 0 THEN
                (SELECT COUNT(*) FROM JobSkills js JOIN #TempSkills ts ON js.SkillID = ts.SkillID WHERE js.JobID = jp.JobID)
            ELSE 0
        END DESC,
        jp.PostedDate DESC
    
    -- Clean up
    DROP TABLE #TempSkills
END
GO

-- Apply for Job procedure
CREATE OR ALTER PROCEDURE sp_ApplyForJob
    @StudentID INT,
    @JobID INT,
    @CoverLetter TEXT = NULL
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check if student has already applied for this job
        IF EXISTS (SELECT 1 FROM Applications WHERE StudentID = @StudentID AND JobID = @JobID)
        BEGIN
            SELECT 'You have already applied for this job.' AS Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END
        
        -- Check if application deadline has passed
        DECLARE @ApplicationDeadline DATETIME;
        SELECT @ApplicationDeadline = ApplicationDeadline FROM JobPostings WHERE JobID = @JobID;
        
        IF @ApplicationDeadline < GETDATE()
        BEGIN
            SELECT 'The application deadline for this job has passed.' AS Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END
        
        -- Get student's resume
        DECLARE @Resume VARBINARY(MAX);
        SELECT @Resume = Resume FROM Students WHERE StudentID = @StudentID;
        
        -- Insert application
        INSERT INTO Applications (
            StudentID,
            JobID,
            CoverLetter,
            ApplicationDate,
            Status,
            ResumeVersion
        )
        VALUES (
            @StudentID,
            @JobID,
            @CoverLetter,
            GETDATE(),
            'Submitted',
            @Resume
        );
        
        -- Get the newly inserted ApplicationID
        DECLARE @ApplicationID INT = SCOPE_IDENTITY();
        
        -- Get job and company details
        DECLARE @JobTitle VARCHAR(100), @CompanyName VARCHAR(100), @RecruiterID INT;
        SELECT 
            @JobTitle = jp.JobTitle, 
            @CompanyName = c.CompanyName,
            @RecruiterID = jp.PostedBy
        FROM 
            JobPostings jp 
            INNER JOIN Companies c ON jp.CompanyID = c.CompanyID
        WHERE 
            jp.JobID = @JobID;
        
        -- Get student name
        DECLARE @StudentName VARCHAR(101);
        SELECT @StudentName = FirstName + ' ' + LastName FROM Users WHERE UserID = @StudentID;
        
        -- Create notification for student
        INSERT INTO Notifications (UserID, Title, Message)
        VALUES (
            @StudentID,
            'Application Submitted',
            'Your application for the position of ' + @JobTitle + ' at ' + @CompanyName + 
            ' has been submitted successfully.'
        );
        
        -- Create notification for recruiter
        INSERT INTO Notifications (UserID, Title, Message)
        VALUES (
            @RecruiterID,
            'New Application Received',
            'A new application has been received from ' + @StudentName + ' for the position of ' + 
            @JobTitle + '.'
        );
        
        -- Log the action
        INSERT INTO AuditLogs (UserID, Action, TableName, RecordID, NewValues)
        VALUES (@StudentID, 'Create', 'Applications', @ApplicationID, 'Job: ' + @JobTitle + ', Company: ' + @CompanyName);
            
        COMMIT TRANSACTION;
        
        SELECT @ApplicationID AS ApplicationID, 'Your application has been submitted successfully.' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        SELECT 
            ERROR_NUMBER() AS ErrorNumber,
            ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Review Application procedure
CREATE OR ALTER PROCEDURE sp_ReviewApplication
    @ApplicationID INT,
    @Status VARCHAR(20),
    @Notes TEXT = NULL,
    @ReviewedBy INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Update application status
        UPDATE Applications
        SET 
            Status = @Status,
            ReviewedBy = @ReviewedBy,
            ReviewedAt = GETDATE(),
            Notes = @Notes
        WHERE 
            ApplicationID = @ApplicationID;
            
        -- Get application details
        DECLARE @StudentID INT, @JobTitle VARCHAR(100), @CompanyName VARCHAR(100);
        
        SELECT 
            @StudentID = a.StudentID,
            @JobTitle = jp.JobTitle,
            @CompanyName = c.CompanyName
        FROM 
            Applications a
            INNER JOIN JobPostings jp ON a.JobID = jp.JobID
            INNER JOIN Companies c ON jp.CompanyID = c.CompanyID
        WHERE 
            a.ApplicationID = @ApplicationID;
            
        -- Create notification for student
        DECLARE @Title VARCHAR(100), @Message TEXT;
        
        IF @Status = 'Shortlisted'
        BEGIN
            SET @Title = 'Application Shortlisted';
            SET @Message = 'Your application for the position of ' + @JobTitle + ' at ' + @CompanyName + 
                ' has been shortlisted. You will be contacted for an interview.';
        END
        ELSE IF @Status = 'Rejected'
        BEGIN
            SET @Title = 'Application Not Selected';
            SET @Message = 'We regret to inform you that your application for the position of ' + @JobTitle + 
                ' at ' + @CompanyName + ' has not been selected for further consideration.';
        END
        ELSE IF @Status = 'Under Review'
        BEGIN
            SET @Title = 'Application Under Review';
            SET @Message = 'Your application for the position of ' + @JobTitle + ' at ' + @CompanyName + 
                ' is currently under review.';
        END
        
        INSERT INTO Notifications (UserID, Title, Message)
        VALUES (@StudentID, @Title, @Message);
        
        -- Log the action
        INSERT INTO AuditLogs (UserID, Action, TableName, RecordID, NewValues)
        VALUES (@ReviewedBy, 'Update', 'Applications', @ApplicationID, 'Status: ' + @Status + ', Job: ' + @JobTitle);
            
        COMMIT TRANSACTION;
        
        SELECT 'Application review updated successfully.' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        SELECT 
            ERROR_NUMBER() AS ErrorNumber,
            ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Get Student Applications procedure
CREATE OR ALTER PROCEDURE sp_GetStudentApplications
    @StudentID INT
AS
BEGIN
    SELECT 
        a.ApplicationID,
        a.JobID,
        jp.JobTitle,
        jp.JobType,
        c.CompanyID,
        c.CompanyName,
        a.ApplicationDate,
        a.Status,
        a.ReviewedAt,
        CASE WHEN a.ReviewedBy IS NOT NULL THEN u.FirstName + ' ' + u.LastName ELSE NULL END AS ReviewedByName,
        e.EventID,
        e.EventName,
        (
            SELECT TOP 1 i.InterviewID 
            FROM Interviews i
            INNER JOIN InterviewSlots s ON i.SlotID = s.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY s.SlotDateTime DESC
        ) AS InterviewID,
        (
            SELECT TOP 1 s.SlotDateTime 
            FROM Interviews i
            INNER JOIN InterviewSlots s ON i.SlotID = s.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY s.SlotDateTime DESC
        ) AS InterviewDateTime,
        (
            SELECT TOP 1 i.InterviewStatus
            FROM Interviews i
            INNER JOIN InterviewSlots s ON i.SlotID = s.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY s.SlotDateTime DESC
        ) AS InterviewStatus
    FROM 
        Applications a
        INNER JOIN JobPostings jp ON a.JobID = jp.JobID
        INNER JOIN Companies c ON jp.CompanyID = c.CompanyID
        INNER JOIN JobFairEvents e ON jp.EventID = e.EventID
        LEFT JOIN Users u ON a.ReviewedBy = u.UserID
    WHERE 
        a.StudentID = @StudentID
    ORDER BY 
        a.ApplicationDate DESC;
END;
GO

-- Get Recruiter Applications procedure
CREATE OR ALTER PROCEDURE sp_GetRecruiterApplications
    @RecruiterID INT,
    @JobID INT = NULL,
    @Status VARCHAR(20) = NULL
AS
BEGIN
    SELECT 
        a.ApplicationID,
        a.JobID,
        jp.JobTitle,
        jp.JobType,
        a.StudentID,
        u.FirstName + ' ' + u.LastName AS StudentName,
        s.FastID,
        s.DegreeProgram,
        s.CGPA,
        a.ApplicationDate,
        a.Status,
        a.ReviewedAt,
        (
            SELECT STRING_AGG(sk.SkillName, ', ') 
            FROM StudentSkills ss
            INNER JOIN Skills sk ON ss.SkillID = sk.SkillID
            WHERE ss.StudentID = a.StudentID
        ) AS StudentSkills,
        (
            SELECT TOP 1 i.InterviewID 
            FROM Interviews i
            INNER JOIN InterviewSlots sl ON i.SlotID = sl.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY sl.SlotDateTime DESC
        ) AS InterviewID,
        (
            SELECT TOP 1 sl.SlotDateTime 
            FROM Interviews i
            INNER JOIN InterviewSlots sl ON i.SlotID = sl.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY sl.SlotDateTime DESC
        ) AS InterviewDateTime,
        (
            SELECT TOP 1 i.InterviewStatus
            FROM Interviews i
            INNER JOIN InterviewSlots sl ON i.SlotID = sl.SlotID
            WHERE i.ApplicationID = a.ApplicationID
            ORDER BY sl.SlotDateTime DESC
        ) AS InterviewStatus
    FROM 
        Applications a
        INNER JOIN JobPostings jp ON a.JobID = jp.JobID
        INNER JOIN Companies c ON jp.CompanyID = c.CompanyID
        INNER JOIN CompanyRecruiters cr ON c.CompanyID = cr.CompanyID
        INNER JOIN Students s ON a.StudentID = s.StudentID
        INNER JOIN Users u ON s.StudentID = u.UserID
    WHERE 
        cr.RecruiterID = @RecruiterID
        AND (@JobID IS NULL OR a.JobID = @JobID)
        AND (@Status IS NULL OR a.Status = @Status)
    ORDER BY 
        a.ApplicationDate DESC;
END;
GO 
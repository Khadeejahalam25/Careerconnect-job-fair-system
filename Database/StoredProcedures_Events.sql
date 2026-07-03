-- CareerConnect Stored Procedures - Event Management
-- Job fair events, booths, and interview slots management

USE CareerConnectDB;
GO

-- Create a new job fair event
CREATE OR ALTER PROCEDURE sp_CreateJobFairEvent
    @AdminID INT,
    @EventName NVARCHAR(100),
    @EventDate DATE,
    @StartTime TIME,
    @EndTime TIME,
    @Venue NVARCHAR(100),
    @RegistrationDeadline DATE,
    @MaxBooths INT,
    @Description NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can create job fair events' AS Message
        RETURN
    END
    
    -- Validate inputs
    IF @EventDate <= GETDATE()
    BEGIN
        SELECT 0 AS Success, 'Event date must be in the future' AS Message
        RETURN
    END
    
    IF @RegistrationDeadline >= @EventDate
    BEGIN
        SELECT 0 AS Success, 'Registration deadline must be before the event date' AS Message
        RETURN
    END
    
    IF @EndTime <= @StartTime
    BEGIN
        SELECT 0 AS Success, 'End time must be after start time' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Insert the new event
        INSERT INTO JobFairEvents (EventName, EventDate, StartTime, EndTime, Venue, RegistrationDeadline, MaxBooths, Status, Description, CreatedBy)
        VALUES (@EventName, @EventDate, @StartTime, @EndTime, @Venue, @RegistrationDeadline, @MaxBooths, 'Upcoming', @Description, @AdminID)
        
        DECLARE @EventID INT = SCOPE_IDENTITY()
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Create', 'JobFairEvent', @EventID, 'Created new job fair event: ' + @EventName, GETDATE())
        
        -- Create notifications for company recruiters
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        SELECT r.RecruiterID, 'New Job Fair Announced', 
               'A new job fair event "' + @EventName + '" has been scheduled for ' + CONVERT(NVARCHAR, @EventDate, 106) + 
               '. Registration deadline is ' + CONVERT(NVARCHAR, @RegistrationDeadline, 106) + '.',
               GETDATE(), 'JobFairEvent', @EventID
        FROM Recruiters r
        JOIN Users u ON r.RecruiterID = u.UserID
        WHERE u.IsApproved = 1
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job fair event created successfully' AS Message, @EventID AS EventID
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to create job fair event: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Update job fair event details
CREATE OR ALTER PROCEDURE sp_UpdateJobFairEvent
    @AdminID INT,
    @EventID INT,
    @EventName NVARCHAR(100),
    @EventDate DATE,
    @StartTime TIME,
    @EndTime TIME,
    @Venue NVARCHAR(100),
    @RegistrationDeadline DATE,
    @MaxBooths INT,
    @Status NVARCHAR(20),
    @Description NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can update job fair events' AS Message
        RETURN
    END
    
    -- Check if the event exists
    IF NOT EXISTS (SELECT 1 FROM JobFairEvents WHERE EventID = @EventID)
    BEGIN
        SELECT 0 AS Success, 'Job fair event not found' AS Message
        RETURN
    END
    
    -- Validate status
    IF @Status NOT IN ('Upcoming', 'Ongoing', 'Completed', 'Cancelled')
    BEGIN
        SELECT 0 AS Success, 'Invalid status. Must be Upcoming, Ongoing, Completed, or Cancelled' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Update the event
        UPDATE JobFairEvents
        SET EventName = @EventName,
            EventDate = @EventDate,
            StartTime = @StartTime,
            EndTime = @EndTime,
            Venue = @Venue,
            RegistrationDeadline = @RegistrationDeadline,
            MaxBooths = @MaxBooths,
            Status = @Status,
            Description = @Description
        WHERE EventID = @EventID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Update', 'JobFairEvent', @EventID, 'Updated job fair event: ' + @EventName, GETDATE())
        
        -- If status changed to Cancelled, create notifications
        IF @Status = 'Cancelled'
        BEGIN
            -- Notify all involved recruiters
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            SELECT DISTINCT cr.RecruiterID, 'Job Fair Cancelled', 
                   'The job fair event "' + @EventName + '" scheduled for ' + CONVERT(NVARCHAR, @EventDate, 106) + ' has been cancelled.',
                   GETDATE(), 'JobFairEvent', @EventID
            FROM EventBooths eb
            JOIN CompanyRecruiters cr ON eb.CompanyID = cr.CompanyID
            WHERE eb.EventID = @EventID
            
            -- Notify all students who applied to jobs in this event
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            SELECT DISTINCT a.StudentID, 'Job Fair Cancelled', 
                   'The job fair event "' + @EventName + '" scheduled for ' + CONVERT(NVARCHAR, @EventDate, 106) + ' has been cancelled. ' +
                   'Your applications for this event will be processed separately.',
                   GETDATE(), 'JobFairEvent', @EventID
            FROM Applications a
            JOIN JobPostings jp ON a.JobID = jp.JobID
            WHERE jp.EventID = @EventID
        END
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job fair event updated successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to update job fair event: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Delete job fair event
CREATE OR ALTER PROCEDURE sp_DeleteJobFairEvent
    @AdminID INT,
    @EventID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can delete job fair events' AS Message
        RETURN
    END
    
    -- Check if the event exists
    IF NOT EXISTS (SELECT 1 FROM JobFairEvents WHERE EventID = @EventID)
    BEGIN
        SELECT 0 AS Success, 'Job fair event not found' AS Message
        RETURN
    END
    
    -- Check if the event has any job postings or booths associated with it
    IF EXISTS (SELECT 1 FROM JobPostings WHERE EventID = @EventID)
       OR EXISTS (SELECT 1 FROM EventBooths WHERE EventID = @EventID)
    BEGIN
        SELECT 0 AS Success, 'Cannot delete event with associated job postings or booths. Cancel the event instead.' AS Message
        RETURN
    END
    
    -- Get event name for audit log
    DECLARE @EventName NVARCHAR(100)
    SELECT @EventName = EventName FROM JobFairEvents WHERE EventID = @EventID
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Delete the event
        DELETE FROM JobFairEvents WHERE EventID = @EventID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Delete', 'JobFairEvent', @EventID, 'Deleted job fair event: ' + @EventName, GETDATE())
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Job fair event deleted successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to delete job fair event: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Assign booth to company for an event
CREATE OR ALTER PROCEDURE sp_AssignBooth
    @AdminID INT,
    @EventID INT,
    @BoothNumber NVARCHAR(10),
    @CompanyID INT,
    @CoordinatorID INT,
    @Location NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can assign booths' AS Message
        RETURN
    END
    
    -- Check if the event exists
    IF NOT EXISTS (SELECT 1 FROM JobFairEvents WHERE EventID = @EventID)
    BEGIN
        SELECT 0 AS Success, 'Job fair event not found' AS Message
        RETURN
    END
    
    -- Check if the company exists
    IF NOT EXISTS (SELECT 1 FROM Companies WHERE CompanyID = @CompanyID)
    BEGIN
        SELECT 0 AS Success, 'Company not found' AS Message
        RETURN
    END
    
    -- Check if the coordinator exists and is a booth coordinator
    IF NOT EXISTS (SELECT 1 FROM BoothCoordinators WHERE CoordinatorID = @CoordinatorID)
    BEGIN
        SELECT 0 AS Success, 'Booth coordinator not found' AS Message
        RETURN
    END
    
    -- Check if this booth number is already assigned for this event
    IF EXISTS (SELECT 1 FROM EventBooths WHERE EventID = @EventID AND BoothNumber = @BoothNumber)
    BEGIN
        SELECT 0 AS Success, 'Booth number is already assigned for this event' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Insert the new booth assignment
        INSERT INTO EventBooths (EventID, BoothNumber, CompanyID, CoordinatorID, Location)
        VALUES (@EventID, @BoothNumber, @CompanyID, @CoordinatorID, @Location)
        
        DECLARE @BoothID INT = SCOPE_IDENTITY()
        
        -- Get company name for notifications
        DECLARE @CompanyName NVARCHAR(100)
        DECLARE @EventName NVARCHAR(100)
        DECLARE @EventDate DATE
        
        SELECT @CompanyName = CompanyName FROM Companies WHERE CompanyID = @CompanyID
        SELECT @EventName = EventName, @EventDate = EventDate FROM JobFairEvents WHERE EventID = @EventID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Create', 'EventBooth', @BoothID, 
                'Assigned booth ' + @BoothNumber + ' to ' + @CompanyName + ' for event ' + @EventName, 
                GETDATE())
        
        -- Notify recruiters from this company
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        SELECT cr.RecruiterID, 'Booth Assigned', 
               'Your company has been assigned booth ' + @BoothNumber + ' at location "' + @Location + '" for the ' + 
               @EventName + ' event on ' + CONVERT(NVARCHAR, @EventDate, 106) + '.',
               GETDATE(), 'EventBooth', @BoothID
        FROM CompanyRecruiters cr
        JOIN Users u ON cr.RecruiterID = u.UserID
        WHERE cr.CompanyID = @CompanyID AND u.IsApproved = 1
        
        -- Notify the booth coordinator
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        VALUES (@CoordinatorID, 'Booth Assignment', 
                'You have been assigned to coordinate booth ' + @BoothNumber + ' for ' + @CompanyName + 
                ' at the ' + @EventName + ' event.',
                GETDATE(), 'EventBooth', @BoothID)
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Booth assigned successfully' AS Message, @BoothID AS BoothID
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to assign booth: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Update booth assignment
CREATE OR ALTER PROCEDURE sp_UpdateBoothAssignment
    @AdminID INT,
    @BoothID INT,
    @BoothNumber NVARCHAR(10),
    @CompanyID INT,
    @CoordinatorID INT,
    @Location NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can update booth assignments' AS Message
        RETURN
    END
    
    -- Check if the booth exists
    IF NOT EXISTS (SELECT 1 FROM EventBooths WHERE BoothID = @BoothID)
    BEGIN
        SELECT 0 AS Success, 'Booth not found' AS Message
        RETURN
    END
    
    -- Check if the company exists
    IF NOT EXISTS (SELECT 1 FROM Companies WHERE CompanyID = @CompanyID)
    BEGIN
        SELECT 0 AS Success, 'Company not found' AS Message
        RETURN
    END
    
    -- Check if the coordinator exists and is a booth coordinator
    IF NOT EXISTS (SELECT 1 FROM BoothCoordinators WHERE CoordinatorID = @CoordinatorID)
    BEGIN
        SELECT 0 AS Success, 'Booth coordinator not found' AS Message
        RETURN
    END
    
    -- Get current booth info for comparison
    DECLARE @OldBoothNumber NVARCHAR(10)
    DECLARE @OldCompanyID INT
    DECLARE @OldCoordinatorID INT
    DECLARE @EventID INT
    
    SELECT @OldBoothNumber = BoothNumber, @OldCompanyID = CompanyID, @OldCoordinatorID = CoordinatorID, @EventID = EventID
    FROM EventBooths
    WHERE BoothID = @BoothID
    
    -- Check if this booth number is already assigned for this event (if changing)
    IF @BoothNumber <> @OldBoothNumber AND 
       EXISTS (SELECT 1 FROM EventBooths WHERE EventID = @EventID AND BoothNumber = @BoothNumber AND BoothID <> @BoothID)
    BEGIN
        SELECT 0 AS Success, 'Booth number is already assigned for this event' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Update the booth assignment
        UPDATE EventBooths
        SET BoothNumber = @BoothNumber,
            CompanyID = @CompanyID,
            CoordinatorID = @CoordinatorID,
            Location = @Location
        WHERE BoothID = @BoothID
        
        -- Get company name for notifications
        DECLARE @CompanyName NVARCHAR(100)
        DECLARE @EventName NVARCHAR(100)
        DECLARE @EventDate DATE
        
        SELECT @CompanyName = CompanyName FROM Companies WHERE CompanyID = @CompanyID
        SELECT @EventName = EventName, @EventDate = EventDate FROM JobFairEvents WHERE EventID = @EventID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Update', 'EventBooth', @BoothID, 
                'Updated booth assignment: ' + @BoothNumber + ' for ' + @CompanyName, 
                GETDATE())
        
        -- If company changed, notify new company recruiters
        IF @CompanyID <> @OldCompanyID
        BEGIN
            -- Notify recruiters from new company
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            SELECT cr.RecruiterID, 'Booth Assigned', 
                   'Your company has been assigned booth ' + @BoothNumber + ' at location "' + @Location + '" for the ' + 
                   @EventName + ' event on ' + CONVERT(NVARCHAR, @EventDate, 106) + '.',
                   GETDATE(), 'EventBooth', @BoothID
            FROM CompanyRecruiters cr
            JOIN Users u ON cr.RecruiterID = u.UserID
            WHERE cr.CompanyID = @CompanyID AND u.IsApproved = 1
            
            -- Notify recruiters from old company
            DECLARE @OldCompanyName NVARCHAR(100)
            SELECT @OldCompanyName = CompanyName FROM Companies WHERE CompanyID = @OldCompanyID
            
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            SELECT cr.RecruiterID, 'Booth Assignment Changed', 
                   'Your company''s booth assignment for the ' + @EventName + ' event has been changed.',
                   GETDATE(), 'EventBooth', @BoothID
            FROM CompanyRecruiters cr
            JOIN Users u ON cr.RecruiterID = u.UserID
            WHERE cr.CompanyID = @OldCompanyID AND u.IsApproved = 1
        END
        
        -- If coordinator changed, notify new coordinator
        IF @CoordinatorID <> @OldCoordinatorID
        BEGIN
            -- Notify new coordinator
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            VALUES (@CoordinatorID, 'Booth Assignment', 
                    'You have been assigned to coordinate booth ' + @BoothNumber + ' for ' + @CompanyName + 
                    ' at the ' + @EventName + ' event.',
                    GETDATE(), 'EventBooth', @BoothID)
            
            -- Notify old coordinator
            INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
            VALUES (@OldCoordinatorID, 'Booth Assignment Changed', 
                    'Your assignment to coordinate booth ' + @OldBoothNumber + ' at the ' + @EventName + ' event has been changed.',
                    GETDATE(), 'EventBooth', @BoothID)
        END
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Booth assignment updated successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to update booth assignment: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Remove booth assignment
CREATE OR ALTER PROCEDURE sp_RemoveBooth
    @AdminID INT,
    @BoothID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if the user is an admin
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @AdminID AND UserRole = 'Admin')
    BEGIN
        SELECT 0 AS Success, 'Only administrators can remove booth assignments' AS Message
        RETURN
    END
    
    -- Check if the booth exists
    IF NOT EXISTS (SELECT 1 FROM EventBooths WHERE BoothID = @BoothID)
    BEGIN
        SELECT 0 AS Success, 'Booth not found' AS Message
        RETURN
    END
    
    -- Get booth info for notifications
    DECLARE @BoothNumber NVARCHAR(10)
    DECLARE @CompanyID INT
    DECLARE @CoordinatorID INT
    DECLARE @EventID INT
    DECLARE @CompanyName NVARCHAR(100)
    DECLARE @EventName NVARCHAR(100)
    
    SELECT @BoothNumber = eb.BoothNumber, @CompanyID = eb.CompanyID, @CoordinatorID = eb.CoordinatorID, @EventID = eb.EventID,
           @CompanyName = c.CompanyName, @EventName = jf.EventName
    FROM EventBooths eb
    JOIN Companies c ON eb.CompanyID = c.CompanyID
    JOIN JobFairEvents jf ON eb.EventID = jf.EventID
    WHERE eb.BoothID = @BoothID
    
    -- Check if the booth has any interview slots that are already booked
    IF EXISTS (
        SELECT 1 FROM InterviewSlots s
        JOIN Interviews i ON s.SlotID = i.SlotID
        WHERE s.BoothID = @BoothID
    )
    BEGIN
        SELECT 0 AS Success, 'Cannot remove booth with scheduled interviews' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        -- Delete any interview slots for this booth
        DELETE FROM InterviewSlots WHERE BoothID = @BoothID
        
        -- Delete the booth
        DELETE FROM EventBooths WHERE BoothID = @BoothID
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@AdminID, 'Delete', 'EventBooth', @BoothID, 
                'Removed booth ' + @BoothNumber + ' assigned to ' + @CompanyName + ' for event ' + @EventName, 
                GETDATE())
        
        -- Notify company recruiters
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        SELECT cr.RecruiterID, 'Booth Assignment Removed', 
               'Your company''s booth assignment (' + @BoothNumber + ') for the ' + @EventName + ' event has been removed.',
               GETDATE(), 'EventBooth', @BoothID
        FROM CompanyRecruiters cr
        JOIN Users u ON cr.RecruiterID = u.UserID
        WHERE cr.CompanyID = @CompanyID AND u.IsApproved = 1
        
        -- Notify the coordinator
        INSERT INTO Notifications (UserID, Title, Message, CreatedDate, RelatedEntityType, RelatedEntityID)
        VALUES (@CoordinatorID, 'Booth Assignment Removed', 
                'Your assignment to coordinate booth ' + @BoothNumber + ' for ' + @CompanyName + 
                ' at the ' + @EventName + ' event has been removed.',
                GETDATE(), 'EventBooth', @BoothID)
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Booth removed successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to remove booth: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Create interview slots for a booth
CREATE OR ALTER PROCEDURE sp_CreateInterviewSlots
    @UserID INT,
    @BoothID INT,
    @SlotDate DATE,
    @StartHour INT,
    @EndHour INT,
    @SlotDuration INT = 30 -- in minutes
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if user is admin or recruiter for the company that owns this booth
    DECLARE @UserRole NVARCHAR(20)
    DECLARE @CompanyID INT
    
    SELECT @UserRole = u.UserRole
    FROM Users u
    WHERE u.UserID = @UserID
    
    SELECT @CompanyID = CompanyID FROM EventBooths WHERE BoothID = @BoothID
    
    IF @UserRole = 'Admin' OR 
       EXISTS (
           SELECT 1 FROM CompanyRecruiters
           WHERE RecruiterID = @UserID AND CompanyID = @CompanyID
       )
    BEGIN
        -- User has permission
    END
    ELSE
    BEGIN
        SELECT 0 AS Success, 'You do not have permission to create interview slots for this booth' AS Message
        RETURN
    END
    
    -- Check if booth exists
    IF NOT EXISTS (SELECT 1 FROM EventBooths WHERE BoothID = @BoothID)
    BEGIN
        SELECT 0 AS Success, 'Booth not found' AS Message
        RETURN
    END
    
    -- Check if the event is in the future
    DECLARE @EventDate DATE
    SELECT @EventDate = EventDate FROM JobFairEvents jf
    JOIN EventBooths eb ON jf.EventID = eb.EventID
    WHERE eb.BoothID = @BoothID
    
    IF @SlotDate <> @EventDate
    BEGIN
        SELECT 0 AS Success, 'Interview slots must be scheduled on the event date' AS Message
        RETURN
    END
    
    -- Begin transaction
    BEGIN TRANSACTION
    
    BEGIN TRY
        DECLARE @CurrentHour INT = @StartHour
        DECLARE @CurrentMinute INT = 0
        DECLARE @SlotsCreated INT = 0
        
        WHILE @CurrentHour < @EndHour
        BEGIN
            DECLARE @StartTime TIME = CONVERT(TIME, CAST(@CurrentHour AS VARCHAR) + ':' + CAST(@CurrentMinute AS VARCHAR) + ':00')
            
            -- Calculate end time
            DECLARE @EndTimeHour INT = @CurrentHour
            DECLARE @EndTimeMinute INT = @CurrentMinute + @SlotDuration
            
            -- Adjust if we go over 60 minutes
            IF @EndTimeMinute >= 60
            BEGIN
                SET @EndTimeHour = @EndTimeHour + (@EndTimeMinute / 60)
                SET @EndTimeMinute = @EndTimeMinute % 60
            END
            
            DECLARE @EndTime TIME = CONVERT(TIME, CAST(@EndTimeHour AS VARCHAR) + ':' + CAST(@EndTimeMinute AS VARCHAR) + ':00')
            
            -- Check if end time is within event hours
            IF @EndTimeHour <= @EndHour 
            BEGIN
                -- Insert the slot
                INSERT INTO InterviewSlots (BoothID, SlotDate, StartTime, EndTime, IsAvailable)
                VALUES (@BoothID, @SlotDate, @StartTime, @EndTime, 1)
                
                SET @SlotsCreated = @SlotsCreated + 1
            END
            
            -- Move to next slot
            SET @CurrentMinute = @CurrentMinute + @SlotDuration
            IF @CurrentMinute >= 60
            BEGIN
                SET @CurrentHour = @CurrentHour + (@CurrentMinute / 60)
                SET @CurrentMinute = @CurrentMinute % 60
            END
        END
        
        -- Insert audit log
        INSERT INTO AuditLogs (UserID, ActionType, EntityType, EntityID, ActionDetails, Timestamp)
        VALUES (@UserID, 'Create', 'InterviewSlots', @BoothID, 
                'Created ' + CAST(@SlotsCreated AS NVARCHAR) + ' interview slots for booth', 
                GETDATE())
        
        COMMIT TRANSACTION
        
        SELECT 1 AS Success, 'Created ' + CAST(@SlotsCreated AS NVARCHAR) + ' interview slots successfully' AS Message
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT 0 AS Success, 'Failed to create interview slots: ' + ERROR_MESSAGE() AS Message
    END CATCH
END
GO

-- Get All Job Fairs procedure
CREATE OR ALTER PROCEDURE sp_GetAllJobFairs
    @IncludePast BIT = 0
AS
BEGIN
    SELECT 
        e.EventID,
        e.EventName,
        e.StartDate,
        e.EndDate,
        e.Venue,
        e.Description,
        e.RegistrationDeadline,
        e.MaxBooths,
        e.EventStatus,
        e.CreatedAt,
        u.FirstName + ' ' + u.LastName AS CreatedByName,
        (SELECT COUNT(*) FROM EventBooths WHERE EventID = e.EventID) AS AssignedBooths,
        (SELECT COUNT(*) FROM JobPostings WHERE EventID = e.EventID) AS JobPostings,
        (SELECT COUNT(*) FROM EventParticipation WHERE EventID = e.EventID) AS RegisteredStudents
    FROM 
        JobFairEvents e
        INNER JOIN Users u ON e.CreatedBy = u.UserID
    WHERE 
        (@IncludePast = 1 OR e.EndDate >= GETDATE())
    ORDER BY 
        CASE 
            WHEN e.EventStatus = 'Upcoming' THEN 1
            WHEN e.EventStatus = 'Ongoing' THEN 2
            ELSE 3
        END,
        e.StartDate;
END;
GO

-- Get Job Fair Details procedure
CREATE OR ALTER PROCEDURE sp_GetJobFairDetails
    @EventID INT
AS
BEGIN
    -- Get event details
    SELECT 
        e.EventID,
        e.EventName,
        e.StartDate,
        e.EndDate,
        e.Venue,
        e.Description,
        e.RegistrationDeadline,
        e.MaxBooths,
        e.EventStatus,
        e.CreatedAt,
        u.FirstName + ' ' + u.LastName AS CreatedByName
    FROM 
        JobFairEvents e
        INNER JOIN Users u ON e.CreatedBy = u.UserID
    WHERE 
        e.EventID = @EventID;
        
    -- Get event booths
    SELECT 
        b.BoothID,
        b.BoothNumber,
        b.Location,
        b.BoothStatus,
        c.CompanyID,
        c.CompanyName,
        c.Industry,
        bc.CoordinatorID,
        u.FirstName + ' ' + u.LastName AS CoordinatorName,
        (SELECT COUNT(*) FROM JobPostings WHERE EventID = @EventID AND CompanyID = c.CompanyID) AS JobPostings,
        (SELECT COUNT(*) FROM BoothCheckIns WHERE BoothID = b.BoothID) AS VisitCount
    FROM 
        EventBooths b
        INNER JOIN Companies c ON b.CompanyID = c.CompanyID
        LEFT JOIN BoothCoordinators bc ON b.AssignedCoordinatorID = bc.CoordinatorID
        LEFT JOIN Users u ON bc.CoordinatorID = u.UserID
    WHERE 
        b.EventID = @EventID
    ORDER BY 
        b.BoothNumber;
        
    -- Get event job postings
    SELECT 
        j.JobID,
        j.JobTitle,
        j.JobType,
        c.CompanyID,
        c.CompanyName,
        j.MinSalary,
        j.MaxSalary,
        j.Location,
        j.DepartmentsOpen,
        j.MinGPA,
        j.ApplicationDeadline,
        (SELECT COUNT(*) FROM Applications WHERE JobID = j.JobID) AS ApplicationCount
    FROM 
        JobPostings j
        INNER JOIN Companies c ON j.CompanyID = c.CompanyID
    WHERE 
        j.EventID = @EventID AND j.IsActive = 1
    ORDER BY 
        c.CompanyName, j.JobTitle;
        
    -- Get event statistics
    SELECT 
        (SELECT COUNT(*) FROM EventBooths WHERE EventID = @EventID) AS TotalBooths,
        (SELECT COUNT(*) FROM JobPostings WHERE EventID = @EventID) AS TotalJobs,
        (SELECT COUNT(*) FROM EventParticipation WHERE EventID = @EventID) AS RegisteredStudents,
        (SELECT COUNT(*) FROM EventParticipation WHERE EventID = @EventID AND AttendanceStatus = 'Checked-In') AS CheckedInStudents,
        (SELECT COUNT(*) FROM InterviewSlots WHERE EventID = @EventID) AS TotalInterviewSlots,
        (SELECT COUNT(*) FROM InterviewSlots WHERE EventID = @EventID AND IsBooked = 1) AS BookedInterviewSlots
END;
GO 
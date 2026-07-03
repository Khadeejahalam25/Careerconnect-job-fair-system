-- StoredProcedures.sql
-- Authentication and User Management Stored Procedures

USE CareerConnectDB;
GO

-- Authentication procedure
CREATE OR ALTER PROCEDURE sp_AuthenticateUser
    @Email VARCHAR(100),
    @Password VARCHAR(100)
AS
BEGIN
    SELECT 
        u.UserID, 
        u.Email, 
        u.FirstName,
        u.LastName,
        u.UserRole,
        u.IsApproved,
        u.IsActive,
        CASE 
            WHEN u.UserRole = 'Student' THEN (SELECT StudentID FROM Students WHERE StudentID = u.UserID)
            WHEN u.UserRole = 'Recruiter' THEN (SELECT RecruiterID FROM Recruiters WHERE RecruiterID = u.UserID)
            WHEN u.UserRole = 'BoothCoordinator' THEN (SELECT CoordinatorID FROM BoothCoordinators WHERE CoordinatorID = u.UserID)
            ELSE NULL
        END AS RoleID
    FROM 
        Users u
    WHERE 
        u.Email = @Email 
        AND u.Password = @Password 
        AND u.IsActive = 1;
    
    -- Update last login time
    IF @@ROWCOUNT > 0
    BEGIN
        UPDATE Users
        SET LastLogin = GETDATE()
        WHERE Email = @Email;
    END
END;
GO

-- Register Student procedure
CREATE OR ALTER PROCEDURE sp_RegisterStudent
    @Email VARCHAR(100),
    @Password VARCHAR(100),
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @PhoneNumber VARCHAR(20),
    @FastID VARCHAR(20),
    @DegreeProgram VARCHAR(10),
    @CurrentSemester INT,
    @CGPA DECIMAL(3,2),
    @ExpectedGraduation DATE,
    @LinkedIn VARCHAR(100) = NULL,
    @GitHub VARCHAR(100) = NULL
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Insert into Users table
        INSERT INTO Users (Email, Password, FirstName, LastName, PhoneNumber, UserRole, IsApproved, IsActive)
        VALUES (@Email, @Password, @FirstName, @LastName, @PhoneNumber, 'Student', 0, 1);
        
        -- Get the newly inserted UserID
        DECLARE @UserID INT = SCOPE_IDENTITY();
        
        -- Insert into Students table
        INSERT INTO Students (StudentID, FastID, DegreeProgram, CurrentSemester, CGPA, ExpectedGraduation, LinkedIn, GitHub)
        VALUES (@UserID, @FastID, @DegreeProgram, @CurrentSemester, @CGPA, @ExpectedGraduation, @LinkedIn, @GitHub);
        
        -- Create a notification for admin
        INSERT INTO Notifications (UserID, Title, Message)
        SELECT UserID, 'New Student Registration', 'Student ' + @FirstName + ' ' + @LastName + ' (' + @FastID + ') has registered and needs approval.'
        FROM Users WHERE UserRole = 'Admin';
        
        COMMIT TRANSACTION;
        
        SELECT @UserID AS UserID, 'Registration successful. Please wait for admin approval.' AS Message;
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

-- Register Recruiter procedure
CREATE OR ALTER PROCEDURE sp_RegisterRecruiter
    @Email VARCHAR(100),
    @Password VARCHAR(100),
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @PhoneNumber VARCHAR(20),
    @Position VARCHAR(50),
    @Department VARCHAR(50),
    @CompanyID INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Insert into Users table
        INSERT INTO Users (Email, Password, FirstName, LastName, PhoneNumber, UserRole, IsApproved, IsActive)
        VALUES (@Email, @Password, @FirstName, @LastName, @PhoneNumber, 'Recruiter', 0, 1);
        
        -- Get the newly inserted UserID
        DECLARE @UserID INT = SCOPE_IDENTITY();
        
        -- Insert into Recruiters table
        INSERT INTO Recruiters (RecruiterID, Position, Department)
        VALUES (@UserID, @Position, @Department);
        
        -- Link recruiter to company
        INSERT INTO CompanyRecruiters (CompanyID, RecruiterID, IsMainContact)
        VALUES (@CompanyID, @UserID, 0);
        
        -- Create a notification for admin
        INSERT INTO Notifications (UserID, Title, Message)
        SELECT UserID, 'New Recruiter Registration', 'Recruiter ' + @FirstName + ' ' + @LastName + ' from company ID ' + CAST(@CompanyID AS VARCHAR) + ' has registered and needs approval.'
        FROM Users WHERE UserRole = 'Admin';
        
        COMMIT TRANSACTION;
        
        SELECT @UserID AS UserID, 'Registration successful. Please wait for admin approval.' AS Message;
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

-- Get User Profile procedure
CREATE OR ALTER PROCEDURE sp_GetUserProfile
    @UserID INT
AS
BEGIN
    DECLARE @UserRole VARCHAR(20);
    
    -- Get user role
    SELECT @UserRole = UserRole FROM Users WHERE UserID = @UserID;
    
    -- Return user data based on role
    IF @UserRole = 'Student'
    BEGIN
        SELECT 
            u.UserID,
            u.Email,
            u.FirstName,
            u.LastName,
            u.PhoneNumber,
            u.UserRole,
            u.IsApproved,
            s.FastID,
            s.DegreeProgram,
            s.CurrentSemester,
            s.CGPA,
            s.ExpectedGraduation,
            s.LinkedIn,
            s.GitHub
        FROM 
            Users u
            INNER JOIN Students s ON u.UserID = s.StudentID
        WHERE 
            u.UserID = @UserID;
            
        -- Get student skills
        SELECT 
            sk.SkillID,
            sk.SkillName,
            sk.Category,
            ss.ProficiencyLevel
        FROM 
            StudentSkills ss
            INNER JOIN Skills sk ON ss.SkillID = sk.SkillID
        WHERE 
            ss.StudentID = @UserID;
    END
    ELSE IF @UserRole = 'Recruiter'
    BEGIN
        SELECT 
            u.UserID,
            u.Email,
            u.FirstName,
            u.LastName,
            u.PhoneNumber,
            u.UserRole,
            u.IsApproved,
            r.Position,
            r.Department,
            c.CompanyID,
            c.CompanyName,
            c.Industry,
            c.Website,
            cr.IsMainContact
        FROM 
            Users u
            INNER JOIN Recruiters r ON u.UserID = r.RecruiterID
            INNER JOIN CompanyRecruiters cr ON r.RecruiterID = cr.RecruiterID
            INNER JOIN Companies c ON cr.CompanyID = c.CompanyID
        WHERE 
            u.UserID = @UserID;
    END
    ELSE IF @UserRole = 'BoothCoordinator'
    BEGIN
        SELECT 
            u.UserID,
            u.Email,
            u.FirstName,
            u.LastName,
            u.PhoneNumber,
            u.UserRole,
            u.IsApproved,
            bc.StaffID,
            bc.Department
        FROM 
            Users u
            INNER JOIN BoothCoordinators bc ON u.UserID = bc.CoordinatorID
        WHERE 
            u.UserID = @UserID;
    END
    ELSE -- Admin
    BEGIN
        SELECT 
            UserID,
            Email,
            FirstName,
            LastName,
            PhoneNumber,
            UserRole,
            IsApproved
        FROM 
            Users
        WHERE 
            UserID = @UserID;
    END
END;
GO

-- Update Student Profile procedure
CREATE OR ALTER PROCEDURE sp_UpdateStudentProfile
    @StudentID INT,
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @PhoneNumber VARCHAR(20),
    @CurrentSemester INT,
    @CGPA DECIMAL(3,2),
    @ExpectedGraduation DATE,
    @LinkedIn VARCHAR(100) = NULL,
    @GitHub VARCHAR(100) = NULL
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Update Users table
        UPDATE Users
        SET 
            FirstName = @FirstName,
            LastName = @LastName,
            PhoneNumber = @PhoneNumber
        WHERE 
            UserID = @StudentID;
            
        -- Update Students table
        UPDATE Students
        SET 
            CurrentSemester = @CurrentSemester,
            CGPA = @CGPA,
            ExpectedGraduation = @ExpectedGraduation,
            LinkedIn = @LinkedIn,
            GitHub = @GitHub
        WHERE 
            StudentID = @StudentID;
            
        COMMIT TRANSACTION;
        
        SELECT 'Profile updated successfully.' AS Message;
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

-- Approve or Reject User procedure
CREATE OR ALTER PROCEDURE sp_ApproveRejectUser
    @UserID INT,
    @IsApproved BIT,
    @AdminID INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Update user approval status
        UPDATE Users
        SET IsApproved = @IsApproved
        WHERE UserID = @UserID;
        
        -- Get user details
        DECLARE @UserFirstName VARCHAR(50), @UserLastName VARCHAR(50), @UserRole VARCHAR(20);
        SELECT @UserFirstName = FirstName, @UserLastName = LastName, @UserRole = UserRole
        FROM Users
        WHERE UserID = @UserID;
        
        -- Create notification for the user
        DECLARE @Title VARCHAR(100), @Message TEXT;
        
        IF @IsApproved = 1
        BEGIN
            SET @Title = 'Account Approved';
            SET @Message = 'Your ' + @UserRole + ' account has been approved. You can now use all the features of CareerConnect.';
        END
        ELSE
        BEGIN
            SET @Title = 'Account Rejected';
            SET @Message = 'Your ' + @UserRole + ' account has been rejected. Please contact the TPO office for more information.';
        END
        
        INSERT INTO Notifications (UserID, Title, Message)
        VALUES (@UserID, @Title, @Message);
        
        -- Log the action
        INSERT INTO AuditLogs (UserID, Action, TableName, RecordID, NewValues)
        VALUES (@AdminID, CASE WHEN @IsApproved = 1 THEN 'Approve' ELSE 'Reject' END, 'Users', @UserID, 
                'User: ' + @UserFirstName + ' ' + @UserLastName + ', Role: ' + @UserRole);
                
        COMMIT TRANSACTION;
        
        SELECT 'User ' + CASE WHEN @IsApproved = 1 THEN 'approved' ELSE 'rejected' END + ' successfully.' AS Message;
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

-- Get Pending Approvals procedure
CREATE OR ALTER PROCEDURE sp_GetPendingApprovals
AS
BEGIN
    SELECT 
        u.UserID,
        u.Email,
        u.FirstName,
        u.LastName,
        u.PhoneNumber,
        u.UserRole,
        u.CreatedAt,
        CASE 
            WHEN u.UserRole = 'Student' THEN s.FastID
            WHEN u.UserRole = 'Recruiter' THEN c.CompanyName
            WHEN u.UserRole = 'BoothCoordinator' THEN bc.StaffID
            ELSE NULL
        END AS AdditionalInfo
    FROM 
        Users u
        LEFT JOIN Students s ON u.UserID = s.StudentID AND u.UserRole = 'Student'
        LEFT JOIN Recruiters r ON u.UserID = r.RecruiterID AND u.UserRole = 'Recruiter'
        LEFT JOIN CompanyRecruiters cr ON r.RecruiterID = cr.RecruiterID
        LEFT JOIN Companies c ON cr.CompanyID = c.CompanyID
        LEFT JOIN BoothCoordinators bc ON u.UserID = bc.CoordinatorID AND u.UserRole = 'BoothCoordinator'
    WHERE 
        u.IsApproved = 0
    ORDER BY 
        u.CreatedAt DESC;
END;
GO

-- Get User Notifications procedure
CREATE OR ALTER PROCEDURE sp_GetUserNotifications
    @UserID INT
AS
BEGIN
    SELECT 
        NotificationID,
        Title,
        Message,
        IsRead,
        CreatedAt
    FROM 
        Notifications
    WHERE 
        UserID = @UserID
    ORDER BY 
        CreatedAt DESC;
END;
GO

-- Mark Notification As Read procedure
CREATE OR ALTER PROCEDURE sp_MarkNotificationAsRead
    @NotificationID INT
AS
BEGIN
    UPDATE Notifications
    SET IsRead = 1
    WHERE NotificationID = @NotificationID;
    
    SELECT 'Notification marked as read.' AS Message;
END;
GO

-- Get Companies procedure
CREATE OR ALTER PROCEDURE sp_GetCompanies
AS
BEGIN
    SELECT CompanyID, CompanyName, Industry, Website
    FROM Companies
    WHERE IsVerified = 1
    ORDER BY CompanyName;
END;
GO 
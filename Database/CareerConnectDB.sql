-- CareerConnectDB.sql
-- Database schema for CareerConnect Job Fair Management System

USE master;
GO

-- Drop database if it exists
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'CareerConnectDB')
BEGIN
    ALTER DATABASE CareerConnectDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE CareerConnectDB;
END
GO

-- Create database
CREATE DATABASE CareerConnectDB;
GO

USE CareerConnectDB;
GO

-- Create Users table (base table with shared fields)
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Password VARCHAR(100) NOT NULL,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    PhoneNumber VARCHAR(20),
    UserRole VARCHAR(20) NOT NULL CHECK(UserRole IN ('Student', 'Recruiter', 'Admin', 'BoothCoordinator')),
    IsApproved BIT DEFAULT 0,
    IsActive BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT GETDATE(),
    LastLogin DATETIME NULL
);

-- Create Students table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FastID VARCHAR(20) UNIQUE NOT NULL, -- Format: YYS-NNNN (e.g., 23I-1234)
    DegreeProgram VARCHAR(10) NOT NULL CHECK(DegreeProgram IN ('CS', 'SE', 'AI', 'DS')),
    CurrentSemester INT NOT NULL,
    CGPA DECIMAL(3,2) NOT NULL CHECK(CGPA BETWEEN 1.00 AND 4.00),
    ExpectedGraduation DATE,
    LinkedIn VARCHAR(100),
    GitHub VARCHAR(100),
    Resume VARBINARY(MAX),
    ProfilePicture VARBINARY(MAX),
    FOREIGN KEY (StudentID) REFERENCES Users(UserID) ON DELETE CASCADE
);

-- Create Recruiters table
CREATE TABLE Recruiters (
    RecruiterID INT PRIMARY KEY,
    Position VARCHAR(50) NOT NULL,
    Department VARCHAR(50),
    FOREIGN KEY (RecruiterID) REFERENCES Users(UserID) ON DELETE CASCADE
);

-- Create BoothCoordinators table
CREATE TABLE BoothCoordinators (
    CoordinatorID INT PRIMARY KEY,
    StaffID VARCHAR(20) UNIQUE NOT NULL,
    Department VARCHAR(50),
    FOREIGN KEY (CoordinatorID) REFERENCES Users(UserID) ON DELETE CASCADE
);

-- Create Companies table
CREATE TABLE Companies (
    CompanyID INT IDENTITY(1,1) PRIMARY KEY,
    CompanyName VARCHAR(100) UNIQUE NOT NULL,
    Industry VARCHAR(50) NOT NULL,
    Description TEXT,
    Website VARCHAR(100),
    LogoImage VARBINARY(MAX),
    Address VARCHAR(200),
    City VARCHAR(50),
    Country VARCHAR(50),
    CreatedAt DATETIME DEFAULT GETDATE(),
    IsVerified BIT DEFAULT 0
);

-- Create CompanyRecruiters mapping table
CREATE TABLE CompanyRecruiters (
    CompanyID INT,
    RecruiterID INT,
    IsMainContact BIT DEFAULT 0,
    JoinedDate DATETIME DEFAULT GETDATE(),
    PRIMARY KEY (CompanyID, RecruiterID),
    FOREIGN KEY (CompanyID) REFERENCES Companies(CompanyID),
    FOREIGN KEY (RecruiterID) REFERENCES Recruiters(RecruiterID)
);

-- Create JobFairEvents table
CREATE TABLE JobFairEvents (
    EventID INT IDENTITY(1,1) PRIMARY KEY,
    EventName VARCHAR(100) NOT NULL,
    StartDate DATETIME NOT NULL,
    EndDate DATETIME NOT NULL,
    Venue VARCHAR(100) NOT NULL,
    Description TEXT,
    RegistrationDeadline DATETIME NOT NULL,
    MaxBooths INT NOT NULL,
    EventStatus VARCHAR(20) DEFAULT 'Upcoming' CHECK(EventStatus IN ('Upcoming', 'Ongoing', 'Completed', 'Cancelled')),
    CreatedBy INT NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID)
);

-- Create EventBooths table
CREATE TABLE EventBooths (
    BoothID INT IDENTITY(1,1) PRIMARY KEY,
    EventID INT NOT NULL,
    CompanyID INT NOT NULL,
    BoothNumber VARCHAR(10) NOT NULL,
    Location VARCHAR(50) NOT NULL,
    AssignedCoordinatorID INT,
    BoothStatus VARCHAR(20) DEFAULT 'Available' CHECK(BoothStatus IN ('Available', 'Reserved', 'Occupied')),
    AssignedAt DATETIME,
    FOREIGN KEY (EventID) REFERENCES JobFairEvents(EventID),
    FOREIGN KEY (CompanyID) REFERENCES Companies(CompanyID),
    FOREIGN KEY (AssignedCoordinatorID) REFERENCES BoothCoordinators(CoordinatorID),
    CONSTRAINT UQ_EventBooth UNIQUE (EventID, BoothNumber)
);

-- Create Skills table
CREATE TABLE Skills (
    SkillID INT IDENTITY(1,1) PRIMARY KEY,
    SkillName VARCHAR(50) UNIQUE NOT NULL,
    Category VARCHAR(50) NOT NULL
);

-- Create StudentSkills mapping table
CREATE TABLE StudentSkills (
    StudentID INT,
    SkillID INT,
    ProficiencyLevel VARCHAR(20) CHECK(ProficiencyLevel IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    PRIMARY KEY (StudentID, SkillID),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (SkillID) REFERENCES Skills(SkillID)
);

-- Create JobPostings table
CREATE TABLE JobPostings (
    JobID INT IDENTITY(1,1) PRIMARY KEY,
    CompanyID INT NOT NULL,
    EventID INT NOT NULL,
    JobTitle VARCHAR(100) NOT NULL,
    JobType VARCHAR(20) NOT NULL CHECK(JobType IN ('Internship', 'Full-time', 'Part-time', 'Contract')),
    JobDescription TEXT NOT NULL,
    Requirements TEXT,
    MinSalary DECIMAL(10,2),
    MaxSalary DECIMAL(10,2),
    Location VARCHAR(100),
    DepartmentsOpen VARCHAR(100) CHECK(DepartmentsOpen IN ('CS', 'SE', 'AI', 'DS', 'CS,SE', 'CS,AI', 'CS,DS', 'SE,AI', 'SE,DS', 'AI,DS', 'CS,SE,AI', 'CS,SE,DS', 'CS,AI,DS', 'SE,AI,DS', 'CS,SE,AI,DS')),
    MinGPA DECIMAL(3,2) DEFAULT 2.00,
    PostedBy INT NOT NULL,
    PostedAt DATETIME DEFAULT GETDATE(),
    ApplicationDeadline DATETIME NOT NULL,
    IsActive BIT DEFAULT 1,
    FOREIGN KEY (CompanyID) REFERENCES Companies(CompanyID),
    FOREIGN KEY (EventID) REFERENCES JobFairEvents(EventID),
    FOREIGN KEY (PostedBy) REFERENCES Recruiters(RecruiterID)
);

-- Create JobSkills mapping table
CREATE TABLE JobSkills (
    JobID INT,
    SkillID INT,
    IsRequired BIT DEFAULT 1,
    PRIMARY KEY (JobID, SkillID),
    FOREIGN KEY (JobID) REFERENCES JobPostings(JobID) ON DELETE CASCADE,
    FOREIGN KEY (SkillID) REFERENCES Skills(SkillID)
);

-- Create Applications table
CREATE TABLE Applications (
    ApplicationID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    JobID INT NOT NULL,
    CoverLetter TEXT,
    ApplicationDate DATETIME DEFAULT GETDATE(),
    Status VARCHAR(20) DEFAULT 'Submitted' CHECK(Status IN ('Submitted', 'Under Review', 'Shortlisted', 'Rejected', 'Interviewed', 'Offered', 'Accepted', 'Declined')),
    ResumeVersion VARBINARY(MAX),
    ReviewedBy INT,
    ReviewedAt DATETIME,
    Notes TEXT,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (JobID) REFERENCES JobPostings(JobID),
    FOREIGN KEY (ReviewedBy) REFERENCES Recruiters(RecruiterID),
    CONSTRAINT UQ_StudentJob UNIQUE (StudentID, JobID)
);

-- Create InterviewSlots table
CREATE TABLE InterviewSlots (
    SlotID INT IDENTITY(1,1) PRIMARY KEY,
    EventID INT NOT NULL,
    CompanyID INT NOT NULL,
    BoothID INT NOT NULL,
    SlotDateTime DATETIME NOT NULL,
    Duration INT NOT NULL DEFAULT 30, -- in minutes
    IsBooked BIT DEFAULT 0,
    CreatedBy INT NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (EventID) REFERENCES JobFairEvents(EventID),
    FOREIGN KEY (CompanyID) REFERENCES Companies(CompanyID),
    FOREIGN KEY (BoothID) REFERENCES EventBooths(BoothID),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID)
);

-- Create Interviews table
CREATE TABLE Interviews (
    InterviewID INT IDENTITY(1,1) PRIMARY KEY,
    ApplicationID INT NOT NULL,
    SlotID INT NOT NULL,
    InterviewType VARCHAR(20) DEFAULT 'In-Person' CHECK(InterviewType IN ('In-Person', 'Online')),
    InterviewStatus VARCHAR(20) DEFAULT 'Scheduled' CHECK(InterviewStatus IN ('Scheduled', 'Completed', 'Cancelled', 'No-Show')),
    FeedbackByRecruiter TEXT,
    FeedbackByStudent TEXT,
    RecruiterRating INT CHECK(RecruiterRating BETWEEN 1 AND 5),
    StudentRating INT CHECK(StudentRating BETWEEN 1 AND 5),
    Outcome VARCHAR(20) CHECK(Outcome IN ('Pending', 'Offered', 'Rejected')),
    CreatedAt DATETIME DEFAULT GETDATE(),
    UpdatedAt DATETIME,
    FOREIGN KEY (ApplicationID) REFERENCES Applications(ApplicationID),
    FOREIGN KEY (SlotID) REFERENCES InterviewSlots(SlotID),
    CONSTRAINT UQ_ApplicationSlot UNIQUE (ApplicationID, SlotID)
);

-- Create BoothCheckIns table for tracking student visits to booths
CREATE TABLE BoothCheckIns (
    CheckInID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    BoothID INT NOT NULL,
    CheckInTime DATETIME DEFAULT GETDATE(),
    CheckedBy INT, -- Coordinator who checked in the student
    Notes VARCHAR(200),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (BoothID) REFERENCES EventBooths(BoothID),
    FOREIGN KEY (CheckedBy) REFERENCES BoothCoordinators(CoordinatorID)
);

-- Create Notifications table
CREATE TABLE Notifications (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Title VARCHAR(100) NOT NULL,
    Message TEXT NOT NULL,
    IsRead BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- Create AuditLogs table
CREATE TABLE AuditLogs (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT,
    Action VARCHAR(50) NOT NULL,
    TableName VARCHAR(50) NOT NULL,
    RecordID INT,
    OldValues TEXT,
    NewValues TEXT,
    IPAddress VARCHAR(50),
    LoggedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- Create StudentDocuments table to store student documents (transcripts, certificates, etc.)
CREATE TABLE StudentDocuments (
    DocumentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    DocumentType VARCHAR(50) NOT NULL,
    DocumentName VARCHAR(100) NOT NULL,
    FileData VARBINARY(MAX) NOT NULL,
    UploadedAt DATETIME DEFAULT GETDATE(),
    IsVerified BIT DEFAULT 0,
    VerifiedBy INT,
    VerifiedAt DATETIME,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (VerifiedBy) REFERENCES Users(UserID)
);

-- Create EventParticipation table to track which students registered for which job fair events
CREATE TABLE EventParticipation (
    ParticipationID INT IDENTITY(1,1) PRIMARY KEY,
    EventID INT NOT NULL,
    StudentID INT NOT NULL,
    RegistrationDate DATETIME DEFAULT GETDATE(),
    AttendanceStatus VARCHAR(20) DEFAULT 'Registered' CHECK(AttendanceStatus IN ('Registered', 'Checked-In', 'No-Show')),
    CheckInTime DATETIME,
    FOREIGN KEY (EventID) REFERENCES JobFairEvents(EventID),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT UQ_EventStudent UNIQUE (EventID, StudentID)
);

-- Create Placements table to track final job offers and acceptances
CREATE TABLE Placements (
    PlacementID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    CompanyID INT NOT NULL,
    JobID INT NOT NULL,
    ApplicationID INT NOT NULL,
    OfferDate DATETIME NOT NULL,
    OfferAccepted BIT,
    ResponseDate DATETIME,
    JoiningDate DATETIME,
    OfferSalary DECIMAL(10,2),
    OfferPosition VARCHAR(100),
    OfferLocation VARCHAR(100),
    OfferDetails TEXT,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CompanyID) REFERENCES Companies(CompanyID),
    FOREIGN KEY (JobID) REFERENCES JobPostings(JobID),
    FOREIGN KEY (ApplicationID) REFERENCES Applications(ApplicationID)
);

-- Create indexes for optimizing common queries
CREATE INDEX IX_Users_Email ON Users(Email);
CREATE INDEX IX_Students_FastID ON Students(FastID);
CREATE INDEX IX_Students_DegreeProgram ON Students(DegreeProgram);
CREATE INDEX IX_JobPostings_CompanyEvent ON JobPostings(CompanyID, EventID);
CREATE INDEX IX_JobPostings_Type ON JobPostings(JobType);
CREATE INDEX IX_Applications_Student ON Applications(StudentID);
CREATE INDEX IX_Applications_Status ON Applications(Status);
CREATE INDEX IX_InterviewSlots_Event ON InterviewSlots(EventID, CompanyID);
CREATE INDEX IX_InterviewSlots_Availability ON InterviewSlots(IsBooked);
CREATE INDEX IX_Interviews_Application ON Interviews(ApplicationID);
CREATE INDEX IX_EventBooths_Event ON EventBooths(EventID);
CREATE INDEX IX_BoothCheckIns_Booth ON BoothCheckIns(BoothID);
CREATE INDEX IX_Notifications_User ON Notifications(UserID, IsRead);
CREATE INDEX IX_CompanyRecruiters_Company ON CompanyRecruiters(CompanyID);
GO 
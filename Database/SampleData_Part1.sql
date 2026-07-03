-- CareerConnect Sample Data Script - Part 1
-- Users, Students, Recruiters and Companies

USE CareerConnectDB;
GO

-- Insert sample admin users
INSERT INTO Users (Email, Password, FirstName, LastName, PhoneNumber, UserRole, IsApproved, IsActive)
VALUES 
('admin@fast.edu.pk', 'admin123', 'Admin', 'User', '0300-1234567', 'Admin', 1, 1),
('ghulam.fatima@fast.edu.pk', 'tpo123', 'Ghulam', 'Fatima', '0300-7654321', 'Admin', 1, 1),
('tpo.director@fast.edu.pk', 'tpo456', 'Director', 'TPO', '0333-1234567', 'Admin', 1, 1);

-- Insert sample booth coordinators
INSERT INTO Users (Email, Password, FirstName, LastName, PhoneNumber, UserRole, IsApproved, IsActive)
VALUES 
('coord1@fast.edu.pk', 'coord123', 'Ahmed', 'Khan', '0321-1234567', 'BoothCoordinator', 1, 1),
('coord2@fast.edu.pk', 'coord456', 'Fatima', 'Ali', '0321-7654321', 'BoothCoordinator', 1, 1),
('coord3@fast.edu.pk', 'coord789', 'Saad', 'Malik', '0322-1234567', 'BoothCoordinator', 1, 1),
('coord4@fast.edu.pk', 'coord321', 'Ayesha', 'Tariq', '0322-7654321', 'BoothCoordinator', 1, 1),
('coord5@fast.edu.pk', 'coord654', 'Bilal', 'Ahmed', '0323-1234567', 'BoothCoordinator', 1, 1);

-- Map users to BoothCoordinators table
INSERT INTO BoothCoordinators (CoordinatorID, StaffID, Department)
VALUES 
(4, 'STAFF-001', 'Computer Science'),
(5, 'STAFF-002', 'Software Engineering'),
(6, 'STAFF-003', 'Artificial Intelligence'),
(7, 'STAFF-004', 'Data Science'),
(8, 'STAFF-005', 'Computer Science');

-- Insert sample companies
INSERT INTO Companies (CompanyName, Industry, Description, Website, Address, City, Country, IsVerified)
VALUES 
('Systems Limited', 'IT Services', 'Leading IT services company in Pakistan', 'www.systemsltd.com', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('NETSOL Technologies', 'Software', 'Financial software solutions provider', 'www.netsoltech.com', 'F-10', 'Islamabad', 'Pakistan', 1),
('Teradata', 'Data Analytics', 'Global data analytics company', 'www.teradata.com', 'DHA Phase 5', 'Islamabad', 'Pakistan', 1),
('Telenor Pakistan', 'Telecommunications', 'Leading telecom provider', 'www.telenor.com.pk', 'F-11', 'Islamabad', 'Pakistan', 1),
('TRG Pakistan', 'BPO', 'Technology and business process outsourcing', 'www.trgpcorp.com', 'G-10', 'Islamabad', 'Pakistan', 1),
('Microsoft Pakistan', 'Software', 'Global technology leader', 'www.microsoft.com', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('IBM Pakistan', 'IT Services', 'Global technology and consulting company', 'www.ibm.com', 'I-9', 'Islamabad', 'Pakistan', 1),
('Oracle Pakistan', 'Software', 'Enterprise software and cloud provider', 'www.oracle.com', 'F-8', 'Islamabad', 'Pakistan', 1),
('Google Pakistan', 'Technology', 'Global technology company', 'www.google.com.pk', 'F-7', 'Islamabad', 'Pakistan', 1),
('Amazon Web Services', 'Cloud Computing', 'Cloud computing provider', 'aws.amazon.com', 'E-11', 'Islamabad', 'Pakistan', 1),
('Careem', 'Transportation', 'Ride-hailing service', 'www.careem.com', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('Afiniti', 'AI', 'AI-powered customer service', 'www.afiniti.com', 'F-10', 'Islamabad', 'Pakistan', 1),
('National Bank of Pakistan', 'Banking', 'One of the largest commercial banks in Pakistan', 'www.nbp.com.pk', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('Jazz', 'Telecommunications', 'Largest telecom provider in Pakistan', 'www.jazz.com.pk', 'F-8', 'Islamabad', 'Pakistan', 1),
('Zong', 'Telecommunications', 'Telecom provider', 'www.zong.com.pk', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('Habib Bank Limited', 'Banking', 'One of the largest banks in Pakistan', 'www.hbl.com', 'Blue Area', 'Islamabad', 'Pakistan', 1),
('United Bank Limited', 'Banking', 'Major commercial bank', 'www.ubldigital.com', 'F-10', 'Islamabad', 'Pakistan', 1),
('i2c Inc.', 'Financial Technology', 'Global payments technology platform', 'www.i2cinc.com', 'DHA Phase 2', 'Islamabad', 'Pakistan', 1),
('Bentley Systems', 'Software', 'Infrastructure engineering software company', 'www.bentley.com', 'F-11', 'Islamabad', 'Pakistan', 1),
('NetCom Technologies', 'IT Services', 'IT services and solutions provider', 'www.netcomtechnologies.com', 'I-8', 'Islamabad', 'Pakistan', 1);

-- Insert sample recruiters
INSERT INTO Users (Email, Password, FirstName, LastName, PhoneNumber, UserRole, IsApproved, IsActive)
VALUES 
('recruiter1@systemsltd.com', 'rec123', 'Kamran', 'Ahmed', '0345-1234567', 'Recruiter', 1, 1),
('recruiter2@netsoltech.com', 'rec456', 'Sana', 'Malik', '0345-7654321', 'Recruiter', 1, 1),
('recruiter3@teradata.com', 'rec789', 'Imran', 'Khan', '0346-1234567', 'Recruiter', 1, 1),
('recruiter4@telenor.com.pk', 'rec321', 'Zainab', 'Ali', '0346-7654321', 'Recruiter', 1, 1),
('recruiter5@trgpcorp.com', 'rec654', 'Omar', 'Farooq', '0347-1234567', 'Recruiter', 1, 1),
('recruiter6@microsoft.com', 'rec987', 'Nadia', 'Hassan', '0347-7654321', 'Recruiter', 1, 1),
('recruiter7@ibm.com', 'rec135', 'Adeel', 'Ahmad', '0348-1234567', 'Recruiter', 1, 1),
('recruiter8@oracle.com', 'rec246', 'Saima', 'Khalid', '0348-7654321', 'Recruiter', 1, 1),
('recruiter9@google.com', 'rec357', 'Farhan', 'Iqbal', '0349-1234567', 'Recruiter', 1, 1),
('recruiter10@amazon.com', 'rec468', 'Hina', 'Bashir', '0349-7654321', 'Recruiter', 1, 1),
('recruiter11@careem.com', 'rec579', 'Rashid', 'Ali', '0350-1234567', 'Recruiter', 1, 1),
('recruiter12@afiniti.com', 'rec680', 'Noor', 'Fatima', '0350-7654321', 'Recruiter', 1, 1),
('recruiter13@nbp.com.pk', 'rec791', 'Sajid', 'Mehmood', '0351-1234567', 'Recruiter', 1, 1),
('recruiter14@jazz.com.pk', 'rec802', 'Amna', 'Riaz', '0351-7654321', 'Recruiter', 1, 1),
('recruiter15@zong.com.pk', 'rec913', 'Usman', 'Akram', '0352-1234567', 'Recruiter', 1, 1),
('recruiter16@hbl.com', 'rec024', 'Sadia', 'Naveed', '0352-7654321', 'Recruiter', 1, 1),
('recruiter17@ubldigital.com', 'rec135', 'Fahad', 'Mahmood', '0353-1234567', 'Recruiter', 1, 1),
('recruiter18@i2cinc.com', 'rec246', 'Rabia', 'Saleem', '0353-7654321', 'Recruiter', 1, 1),
('recruiter19@bentley.com', 'rec357', 'Asad', 'Hameed', '0354-1234567', 'Recruiter', 1, 1),
('recruiter20@netcomtechnologies.com', 'rec468', 'Mahnoor', 'Zafar', '0354-7654321', 'Recruiter', 1, 1);

-- Map users to Recruiters table
INSERT INTO Recruiters (RecruiterID, Position, Department)
VALUES 
(9, 'HR Manager', 'Human Resources'),
(10, 'Talent Acquisition Specialist', 'Human Resources'),
(11, 'HR Director', 'Human Resources'),
(12, 'Recruitment Specialist', 'Human Resources'),
(13, 'Talent Acquisition Manager', 'Human Resources'),
(14, 'HR Specialist', 'Human Resources'),
(15, 'Recruitment Manager', 'Human Resources'),
(16, 'HR Coordinator', 'Human Resources'),
(17, 'Talent Scout', 'Human Resources'),
(18, 'HR Business Partner', 'Human Resources'),
(19, 'Talent Acquisition Lead', 'Human Resources'),
(20, 'Senior Recruiter', 'Human Resources'),
(21, 'HR Officer', 'Human Resources'),
(22, 'Recruitment Coordinator', 'Human Resources'),
(23, 'HR Executive', 'Human Resources'),
(24, 'Talent Acquisition Specialist', 'Human Resources'),
(25, 'Senior HR Manager', 'Human Resources'),
(26, 'Technical Recruiter', 'Human Resources'),
(27, 'HR Generalist', 'Human Resources'),
(28, 'Recruitment Officer', 'Human Resources');

-- Map recruiters to companies
INSERT INTO CompanyRecruiters (CompanyID, RecruiterID, IsMainContact)
VALUES 
(1, 9, 1),
(2, 10, 1),
(3, 11, 1),
(4, 12, 1),
(5, 13, 1),
(6, 14, 1),
(7, 15, 1),
(8, 16, 1),
(9, 17, 1),
(10, 18, 1),
(11, 19, 1),
(12, 20, 1),
(13, 21, 1),
(14, 22, 1),
(15, 23, 1),
(16, 24, 1),
(17, 25, 1),
(18, 26, 1),
(19, 27, 1),
(20, 28, 1);

-- Insert common skills
INSERT INTO Skills (SkillName, Category)
VALUES 
-- Programming Languages
('Java', 'Programming'),
('Python', 'Programming'),
('C#', 'Programming'),
('JavaScript', 'Programming'),
('TypeScript', 'Programming'),
('C++', 'Programming'),
('PHP', 'Programming'),
('Swift', 'Programming'),
('Go', 'Programming'),
('Kotlin', 'Programming'),
('Ruby', 'Programming'),
('Rust', 'Programming'),
-- Web Technologies
('HTML/CSS', 'Web Development'),
('React.js', 'Web Development'),
('Angular', 'Web Development'),
('Vue.js', 'Web Development'),
('Node.js', 'Web Development'),
('ASP.NET', 'Web Development'),
('Django', 'Web Development'),
('Flask', 'Web Development'),
('Laravel', 'Web Development'),
-- Database Technologies
('SQL', 'Database'),
('MySQL', 'Database'),
('PostgreSQL', 'Database'),
('MongoDB', 'Database'),
('Oracle', 'Database'),
('SQL Server', 'Database'),
('Redis', 'Database'),
('Firebase', 'Database'),
-- Cloud Technologies
('AWS', 'Cloud'),
('Azure', 'Cloud'),
('Google Cloud', 'Cloud'),
('Docker', 'Cloud'),
('Kubernetes', 'Cloud'),
-- Data Science & AI
('Machine Learning', 'Data Science'),
('Deep Learning', 'Data Science'),
('Data Analysis', 'Data Science'),
('Natural Language Processing', 'Data Science'),
('Computer Vision', 'Data Science'),
('TensorFlow', 'Data Science'),
('PyTorch', 'Data Science'),
('R', 'Data Science'),
('Tableau', 'Data Science'),
('Power BI', 'Data Science'),
-- DevOps
('CI/CD', 'DevOps'),
('Jenkins', 'DevOps'),
('Git', 'DevOps'),
('GitHub', 'DevOps'),
('GitLab', 'DevOps'),
('Terraform', 'DevOps'),
('Ansible', 'DevOps'),
-- Mobile Development
('Android Development', 'Mobile Development'),
('iOS Development', 'Mobile Development'),
('React Native', 'Mobile Development'),
('Flutter', 'Mobile Development'),
('Xamarin', 'Mobile Development'),
-- Soft Skills
('Communication', 'Soft Skills'),
('Teamwork', 'Soft Skills'),
('Problem Solving', 'Soft Skills'),
('Leadership', 'Soft Skills'),
('Critical Thinking', 'Soft Skills'),
('Time Management', 'Soft Skills'),
('Project Management', 'Soft Skills'),
-- Certifications
('AWS Certified Solutions Architect', 'Certification'),
('Microsoft Certified: Azure', 'Certification'),
('Google Cloud Certified', 'Certification'),
('Certified Scrum Master', 'Certification'),
('CCNA', 'Certification'),
('CompTIA A+', 'Certification'),
('ITIL Foundation', 'Certification'),
('PMP', 'Certification');
GO 
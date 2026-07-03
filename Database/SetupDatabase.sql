-- SetupDatabase.sql
-- Run this script to set up the CareerConnect database

-- Create database schema
:r CareerConnectDB.sql

-- Create stored procedures
:r StoredProcedures.sql
:r StoredProcedures_Auth.sql
:r StoredProcedures_Events.sql
:r StoredProcedures_Jobs.sql
:r StoredProcedures_Reports.sql

-- Insert sample data
:r SampleData_Part1.sql
:r SampleData_Part2.sql
:r SampleData_Part3.sql
:r SampleData_Part4.sql
:r SampleData_Part5.sql

PRINT 'Database setup completed successfully.'
GO 
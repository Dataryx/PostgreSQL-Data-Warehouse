-- Drop and recreate the 'DataAnalytics' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataAnalytics')
BEGIN
    ALTER DATABASE DataAnalytics SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataAnalytics;
END;
GO

-- Create the 'DataAnalytics' database
CREATE DATABASE DataAnalytics;
GO


-- Switch / Use to DataAnalytics Database
USE DataAnalytics;
GO

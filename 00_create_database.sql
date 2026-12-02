/*
    Creates the mock database if it does not exist. Change the name for QA (DEMobile_Qa).
    Safe to run more than once.
*/
IF DB_ID(N'DEMobile_Dev') IS NULL
BEGIN
    CREATE DATABASE DEMobile_Dev;
END;
GO
ALTER DATABASE DEMobile_Dev SET RECOVERY SIMPLE;
GO

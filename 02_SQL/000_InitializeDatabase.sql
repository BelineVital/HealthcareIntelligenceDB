/*
===============================================================================
Project:        HealthcareIntelligenceDB
Script:         000_InitializeDatabase.sql
Purpose:        Initialize database and foundational schemas
Release:        Initial Portfolio Publication
===============================================================================

Description:
    Establishes the database and schema prerequisites required by the
    HealthcareIntelligenceDB implementation.

Execution:
    Run before deploying the remaining SQL implementation scripts.

Repeat Execution:
    Existing databases and schemas are preserved.

Safety:
    Does not drop, truncate, or modify existing tables or records.

Prerequisites:
    Microsoft SQL Server
    Appropriate database and schema creation permissions

===============================================================================
*/

USE [master];
GO

SET NOCOUNT ON;
GO

-- 1. Initialize database

IF DB_ID(N'HealthcareIntelligenceDB') IS NULL
BEGIN
    CREATE DATABASE [HealthcareIntelligenceDB];

    PRINT 'CREATED: HealthcareIntelligenceDB';
END;
ELSE
BEGIN
    PRINT 'EXISTS: HealthcareIntelligenceDB';
END;
GO

USE [HealthcareIntelligenceDB];
GO

-- 2. Initialize foundational schemas

IF SCHEMA_ID(N'raw') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [raw] AUTHORIZATION [dbo];');
    PRINT 'CREATED: raw';
END;
ELSE
    PRINT 'EXISTS: raw';
GO

IF SCHEMA_ID(N'audit') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [audit] AUTHORIZATION [dbo];');
    PRINT 'CREATED: audit';
END;
ELSE
    PRINT 'EXISTS: audit';
GO

IF SCHEMA_ID(N'stg') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [stg] AUTHORIZATION [dbo];');
    PRINT 'CREATED: stg';
END;
ELSE
    PRINT 'EXISTS: stg';
GO

IF SCHEMA_ID(N'dw') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [dw] AUTHORIZATION [dbo];');
    PRINT 'CREATED: dw';
END;
ELSE
    PRINT 'EXISTS: dw';
GO

IF SCHEMA_ID(N'rpt') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [rpt] AUTHORIZATION [dbo];');
    PRINT 'CREATED: rpt';
END;
ELSE
    PRINT 'EXISTS: rpt';
GO

-- 3. Validate initialization

IF DB_NAME() <> N'HealthcareIntelligenceDB'
BEGIN
    THROW 50000, 'Database context validation failed.', 1;
END;

IF EXISTS
(
    SELECT RequiredSchema.SchemaName
    FROM
    (
        VALUES
            (N'raw'),
            (N'audit'),
            (N'stg'),
            (N'dw'),
            (N'rpt')
    ) AS RequiredSchema(SchemaName)
    WHERE SCHEMA_ID(RequiredSchema.SchemaName) IS NULL
)
BEGIN
    THROW 50001, 'Required schema initialization failed.', 1;
END;

SELECT
    DB_NAME() AS DatabaseName,
    name AS SchemaName,
    'PASS' AS ValidationStatus
FROM sys.schemas
WHERE name IN
(
    N'raw',
    N'audit',
    N'stg',
    N'dw',
    N'rpt'
)
ORDER BY name;

PRINT 'PASS: Database initialization complete.';
GO

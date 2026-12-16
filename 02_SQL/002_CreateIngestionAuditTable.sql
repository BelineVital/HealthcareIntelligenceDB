-- ============================================================
-- Project: Healthcare Operational Intelligence
-- Script: 002_CreateIngestionAuditTable.sql
-- Purpose: Track source ingestion and reconciliation
-- ============================================================

USE HealthcareIntelligenceDB;
GO

IF OBJECT_ID('audit.IngestionLog', 'U') IS NULL
BEGIN

    CREATE TABLE audit.IngestionLog
    (
        IngestionLogID BIGINT IDENTITY(1,1)
            PRIMARY KEY,

        LoadBatchID UNIQUEIDENTIFIER NOT NULL,
        SourceFileName NVARCHAR(255) NOT NULL,
        SourceWorksheet NVARCHAR(128) NOT NULL,
        SourceReportingYear SMALLINT NOT NULL,

        TargetSchema NVARCHAR(128) NOT NULL,
        TargetTable NVARCHAR(128) NOT NULL,

        SourceRowCount BIGINT NULL,
        LoadedRowCount BIGINT NULL,

        LoadStartedAtUTC DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        LoadCompletedAtUTC DATETIME2(3) NULL,

        LoadStatus VARCHAR(20) NOT NULL
            DEFAULT 'Started',

        ErrorMessage NVARCHAR(MAX) NULL,

        CONSTRAINT CK_IngestionLog_Status
            CHECK (
                LoadStatus IN (
                    'Started',
                    'Completed',
                    'Failed'
                )
            )
    );

END;
GO

/*
===============================================================================
 Project:       Healthcare Intelligence Platform
 Database:      HealthcareIntelligenceDB
 Script:        009_CreateDimensionalWarehouseTables.sql
 Phase:         4 - Dimensional Modeling
 Release:       1 - Healthcare Organization and Site Intelligence
 Author:        Beline Vital
 Created:       2026-12-12
 Version:       1.0

 Purpose:
     Create the dimensional warehouse schema, foundational dimensions,
     fact tables, constraints and supporting indexes.

 Dependencies:
     006_CreateStagingHealthCenterTables.sql
     007_LoadStagingHealthCenterData.sql
     008_LoadStagingHealthCenterSiteData.sql

 Documentation:
     009_BusinessRequirements.md
     010_SourceCapabilityAssessment.md
     011_DimensionalModelDesign.md

 Notes:
     - No source data is loaded by this script.
     - Existing tables are not dropped or recreated.
     - Source-derived data types match verified staging metadata.
     - Site identity represents a retained source record, not a
       persistent physical facility identifier.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRY

    BEGIN TRANSACTION;

    /*
    ===========================================================================
    SECTION 1 - CREATE DIMENSIONAL WAREHOUSE SCHEMA
    ===========================================================================
    */

    IF SCHEMA_ID(N'dw') IS NULL
    BEGIN
        EXEC(N'CREATE SCHEMA dw AUTHORIZATION dbo;');

        PRINT 'Created schema: dw';
    END;
    ELSE
        PRINT 'Schema already exists: dw';


    /*
    ===========================================================================
    SECTION 2 - CREATE REPORTING YEAR DIMENSION
    ===========================================================================
    */

    IF OBJECT_ID(N'dw.DimReportingYear', N'U') IS NULL
    BEGIN

        CREATE TABLE dw.DimReportingYear
        (
            ReportingYearKey SMALLINT NOT NULL,
            ReportingYear SMALLINT NOT NULL,

            CreatedAtUTC DATETIME2(0) NOT NULL
                CONSTRAINT DF_DimReportingYear_CreatedAtUTC
                DEFAULT SYSUTCDATETIME(),

            CONSTRAINT PK_DimReportingYear
                PRIMARY KEY (ReportingYearKey),

            CONSTRAINT UQ_DimReportingYear_ReportingYear
                UNIQUE (ReportingYear),

            CONSTRAINT CK_DimReportingYear_KeyConsistency
                CHECK (ReportingYearKey = ReportingYear),

            CONSTRAINT CK_DimReportingYear_ValidYear
                CHECK (ReportingYear BETWEEN 1900 AND 9999)
        );

        PRINT 'Created table: dw.DimReportingYear';

    END;
    ELSE
        PRINT 'Table already exists: dw.DimReportingYear';


    /*
    ===========================================================================
    SECTION 3 - CREATE HEALTH CENTER DIMENSION

    Grain:
        One reported health center version per reporting year.
    ===========================================================================
    */

    IF OBJECT_ID(N'dw.DimHealthCenter', N'U') IS NULL
    BEGIN

        CREATE TABLE dw.DimHealthCenter
        (
            HealthCenterKey INT IDENTITY(1,1) NOT NULL,

            BHCMISID NVARCHAR(20)
                COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

            ReportingYear SMALLINT NOT NULL,

            GrantNumber NVARCHAR(20)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            HealthCenterName NVARCHAR(200)
                COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

            HealthCenterStreetAddress NVARCHAR(200)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            HealthCenterOtherAddress NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            HealthCenterCity NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            HealthCenterState NVARCHAR(2)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            HealthCenterZIPCode NVARCHAR(15)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            UrbanRuralFlag NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            -- Source lineage
            RawRecordID BIGINT NOT NULL,
            StagingRecordID BIGINT NOT NULL,
            LoadBatchID UNIQUEIDENTIFIER NOT NULL,

            CreatedAtUTC DATETIME2(0) NOT NULL
                CONSTRAINT DF_DimHealthCenter_CreatedAtUTC
                DEFAULT SYSUTCDATETIME(),

            CONSTRAINT PK_DimHealthCenter
                PRIMARY KEY (HealthCenterKey),

            CONSTRAINT UQ_DimHealthCenter_BusinessVersion
                UNIQUE (BHCMISID, ReportingYear),

            CONSTRAINT UQ_DimHealthCenter_KeyYear
                UNIQUE (HealthCenterKey, ReportingYear),

            CONSTRAINT UQ_DimHealthCenter_RawRecordID
                UNIQUE (RawRecordID),

            CONSTRAINT UQ_DimHealthCenter_StagingRecordID
                UNIQUE (StagingRecordID),

            CONSTRAINT CK_DimHealthCenter_RequiredIdentity
                CHECK
                (
                    LEN(LTRIM(RTRIM(BHCMISID))) > 0
                    AND
                    LEN(LTRIM(RTRIM(HealthCenterName))) > 0
                ),

            CONSTRAINT CK_DimHealthCenter_ValidYear
                CHECK (ReportingYear BETWEEN 1900 AND 9999)
        );

        PRINT 'Created table: dw.DimHealthCenter';

    END;
    ELSE
        PRINT 'Table already exists: dw.DimHealthCenter';


    /*
    ===========================================================================
    SECTION 4 - CREATE SERVICE SITE DIMENSION

    Grain:
        One retained reported site business record.

    Identity:
        RawRecordID identifies the source record.
        ServiceSiteKey identifies the warehouse dimension record.
        Neither establishes persistent physical facility identity.
    ===========================================================================
    */

    IF OBJECT_ID(N'dw.DimServiceSite', N'U') IS NULL
    BEGIN

        CREATE TABLE dw.DimServiceSite
        (
            ServiceSiteKey INT IDENTITY(1,1) NOT NULL,

            BHCMISID NVARCHAR(20)
                COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

            ReportingYear SMALLINT NOT NULL,

            SiteName NVARCHAR(200)
                COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

            SiteType NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            SiteStatus NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            LocationType NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            LocationSetting NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            OperationalSchedule NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            CalendarSchedule NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            ServiceAreaPopulation NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            SiteOperatedBy NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            -- Physical geography
            SiteStreetAddress NVARCHAR(200)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            SiteCity NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            SiteState NVARCHAR(2)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            SiteZIPCode NVARCHAR(15)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            -- Mailing geography
            MailingStreetAddress NVARCHAR(200)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            MailingCity NVARCHAR(100)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            MailingState NVARCHAR(2)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            MailingZIPCode NVARCHAR(15)
                COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

            -- Source lineage
            RawRecordID BIGINT NOT NULL,
            StagingRecordID BIGINT NOT NULL,
            LoadBatchID UNIQUEIDENTIFIER NOT NULL,

            CreatedAtUTC DATETIME2(0) NOT NULL
                CONSTRAINT DF_DimServiceSite_CreatedAtUTC
                DEFAULT SYSUTCDATETIME(),

            CONSTRAINT PK_DimServiceSite
                PRIMARY KEY (ServiceSiteKey),

            CONSTRAINT UQ_DimServiceSite_KeyYear
                UNIQUE (ServiceSiteKey, ReportingYear),

            CONSTRAINT UQ_DimServiceSite_RawRecordID
                UNIQUE (RawRecordID),

            CONSTRAINT UQ_DimServiceSite_StagingRecordID
                UNIQUE (StagingRecordID),

            CONSTRAINT CK_DimServiceSite_RequiredIdentity
                CHECK
                (
                    LEN(LTRIM(RTRIM(BHCMISID))) > 0
                    AND
                    LEN(LTRIM(RTRIM(SiteName))) > 0
                ),

            CONSTRAINT CK_DimServiceSite_ValidYear
                CHECK (ReportingYear BETWEEN 1900 AND 9999)
        );

        PRINT 'Created table: dw.DimServiceSite';

    END;
    ELSE
        PRINT 'Table already exists: dw.DimServiceSite';


    /*
    ===========================================================================
    SECTION 5 - CREATE ANNUAL HEALTH CENTER FACT

    Grain:
        One reporting health center per reporting year.
    ===========================================================================
    */

    IF OBJECT_ID(N'dw.FactHealthCenterAnnual', N'U') IS NULL
    BEGIN

        CREATE TABLE dw.FactHealthCenterAnnual
        (
            HealthCenterAnnualKey BIGINT IDENTITY(1,1) NOT NULL,

            HealthCenterKey INT NOT NULL,
            ReportingYearKey SMALLINT NOT NULL,

            -- Annual reporting measures
            HealthCenterCount TINYINT NOT NULL
                CONSTRAINT DF_FactHealthCenterAnnual_Count
                DEFAULT (1),

            FundingCHC BIT NOT NULL,
            FundingMSAW BIT NOT NULL,
            FundingHP BIT NOT NULL,
            FundingRPH BIT NOT NULL,

            -- Source lineage
            RawRecordID BIGINT NOT NULL,
            StagingRecordID BIGINT NOT NULL,
            LoadBatchID UNIQUEIDENTIFIER NOT NULL,

            CreatedAtUTC DATETIME2(0) NOT NULL
                CONSTRAINT DF_FactHealthCenterAnnual_CreatedAtUTC
                DEFAULT SYSUTCDATETIME(),

            CONSTRAINT PK_FactHealthCenterAnnual
                PRIMARY KEY (HealthCenterAnnualKey),

            CONSTRAINT FK_FactHealthCenterAnnual_HealthCenter
                FOREIGN KEY (HealthCenterKey, ReportingYearKey)
                REFERENCES dw.DimHealthCenter
                    (HealthCenterKey, ReportingYear),

            CONSTRAINT FK_FactHealthCenterAnnual_ReportingYear
                FOREIGN KEY (ReportingYearKey)
                REFERENCES dw.DimReportingYear
                    (ReportingYearKey),

            CONSTRAINT UQ_FactHealthCenterAnnual_Grain
                UNIQUE (HealthCenterKey, ReportingYearKey),

            CONSTRAINT UQ_FactHealthCenterAnnual_RawRecordID
                UNIQUE (RawRecordID),

            CONSTRAINT UQ_FactHealthCenterAnnual_StagingRecordID
                UNIQUE (StagingRecordID),

            CONSTRAINT CK_FactHealthCenterAnnual_Count
                CHECK (HealthCenterCount = 1)
        );

        PRINT 'Created table: dw.FactHealthCenterAnnual';

    END;
    ELSE
        PRINT 'Table already exists: dw.FactHealthCenterAnnual';


    /*
    ===========================================================================
    SECTION 6 - CREATE SITE OPERATIONS FACT

    Grain:
        One retained source site business record within a reporting year.
    ===========================================================================
    */

    IF OBJECT_ID(N'dw.FactSiteOperations', N'U') IS NULL
    BEGIN

        CREATE TABLE dw.FactSiteOperations
        (
            SiteOperationsKey BIGINT IDENTITY(1,1) NOT NULL,

            HealthCenterKey INT NOT NULL,
            ReportingYearKey SMALLINT NOT NULL,
            ServiceSiteKey INT NOT NULL,

            -- Site operating measures
            SiteRecordCount TINYINT NOT NULL
                CONSTRAINT DF_FactSiteOperations_Count
                DEFAULT (1),

            WeeklyOperatingHours DECIMAL(7,2) NULL,

            OperatingHoursReportedCount AS
                CONVERT
                (
                    TINYINT,
                    CASE
                        WHEN WeeklyOperatingHours IS NOT NULL
                            THEN 1
                        ELSE 0
                    END
                ) PERSISTED,

            OperatingHoursMissingCount AS
                CONVERT
                (
                    TINYINT,
                    CASE
                        WHEN WeeklyOperatingHours IS NULL
                            THEN 1
                        ELSE 0
                    END
                ) PERSISTED,

            DataAsof DATETIMEOFFSET(0) NOT NULL,

            -- Source lineage
            RawRecordID BIGINT NOT NULL,
            StagingRecordID BIGINT NOT NULL,
            LoadBatchID UNIQUEIDENTIFIER NOT NULL,

            CreatedAtUTC DATETIME2(0) NOT NULL
                CONSTRAINT DF_FactSiteOperations_CreatedAtUTC
                DEFAULT SYSUTCDATETIME(),

            CONSTRAINT PK_FactSiteOperations
                PRIMARY KEY (SiteOperationsKey),

            CONSTRAINT FK_FactSiteOperations_HealthCenter
                FOREIGN KEY (HealthCenterKey, ReportingYearKey)
                REFERENCES dw.DimHealthCenter
                    (HealthCenterKey, ReportingYear),

            CONSTRAINT FK_FactSiteOperations_ReportingYear
                FOREIGN KEY (ReportingYearKey)
                REFERENCES dw.DimReportingYear
                    (ReportingYearKey),

            CONSTRAINT FK_FactSiteOperations_ServiceSite
                FOREIGN KEY (ServiceSiteKey, ReportingYearKey)
                REFERENCES dw.DimServiceSite
                    (ServiceSiteKey, ReportingYear),

            CONSTRAINT UQ_FactSiteOperations_Grain
                UNIQUE (ServiceSiteKey),

            CONSTRAINT UQ_FactSiteOperations_RawRecordID
                UNIQUE (RawRecordID),

            CONSTRAINT UQ_FactSiteOperations_StagingRecordID
                UNIQUE (StagingRecordID),

            CONSTRAINT CK_FactSiteOperations_Count
                CHECK (SiteRecordCount = 1),

            CONSTRAINT CK_FactSiteOperations_WeeklyHours
                CHECK
                (
                    WeeklyOperatingHours IS NULL
                    OR WeeklyOperatingHours BETWEEN 0 AND 168
                )
        );

        PRINT 'Created table: dw.FactSiteOperations';

    END;
    ELSE
        PRINT 'Table already exists: dw.FactSiteOperations';


    /*
    ===========================================================================
    SECTION 7 - CREATE SUPPORTING INDEXES
    ===========================================================================
    */

    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.indexes
        WHERE object_id =
            OBJECT_ID(N'dw.FactHealthCenterAnnual')
        AND name =
            N'IX_FactHealthCenterAnnual_ReportingYear'
    )
    BEGIN

        CREATE NONCLUSTERED INDEX
            IX_FactHealthCenterAnnual_ReportingYear
        ON dw.FactHealthCenterAnnual
            (ReportingYearKey);

        PRINT 'Created annual fact reporting year index';

    END;


    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.indexes
        WHERE object_id =
            OBJECT_ID(N'dw.FactSiteOperations')
        AND name =
            N'IX_FactSiteOperations_HealthCenterYear'
    )
    BEGIN

        CREATE NONCLUSTERED INDEX
            IX_FactSiteOperations_HealthCenterYear
        ON dw.FactSiteOperations
            (HealthCenterKey, ReportingYearKey);

        PRINT 'Created site fact health center/year index';

    END;


    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.indexes
        WHERE object_id =
            OBJECT_ID(N'dw.FactSiteOperations')
        AND name =
            N'IX_FactSiteOperations_ReportingYear'
    )
    BEGIN

        CREATE NONCLUSTERED INDEX
            IX_FactSiteOperations_ReportingYear
        ON dw.FactSiteOperations
            (ReportingYearKey);

        PRINT 'Created site fact reporting year index';

    END;


    /*
    ===========================================================================
    SECTION 8 - COMMIT WAREHOUSE CREATION
    ===========================================================================
    */

    COMMIT TRANSACTION;

    PRINT '============================================';
    PRINT 'Dimensional warehouse creation completed.';
    PRINT '============================================';

END TRY

BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT 'Dimensional warehouse creation failed.';

    THROW;

END CATCH;
GO

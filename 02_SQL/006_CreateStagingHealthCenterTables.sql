USE HealthcareIntelligenceDB;
GO

-- =====================================================
-- 006_CreateStagingHealthCenterTables.sql
-- Purpose:
-- Create typed and standardized staging tables
-- for HRSA health center and site data.
-- =====================================================

-- A1. Health center staging table

IF OBJECT_ID(N'stg.HealthCenterInfo', N'U') IS NULL
BEGIN

    CREATE TABLE stg.HealthCenterInfo
    (
        -- Technical identifiers and source lineage

        StagingRecordID BIGINT IDENTITY(1,1) NOT NULL,
        RawRecordID BIGINT NOT NULL,
        SourceReportingYear SMALLINT NOT NULL,
        LoadBatchID UNIQUEIDENTIFIER NOT NULL,

        StagedAtUTC DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        -- Health center identification

        BHCMISID NVARCHAR(20) NOT NULL,
        GrantNumber NVARCHAR(20) NULL,
        ReportingYear SMALLINT NOT NULL,
        HealthCenterName NVARCHAR(200) NOT NULL,

        -- Health center address

        HealthCenterStreetAddress NVARCHAR(200) NULL,
        HealthCenterOtherAddress NVARCHAR(100) NULL,
        HealthCenterCity NVARCHAR(100) NULL,
        HealthCenterState NVARCHAR(2) NULL,
        HealthCenterZIPCode NVARCHAR(15) NULL,

        -- Project director contact information

        ProjectDirector NVARCHAR(100) NULL,
        ProjectDirectorEmail NVARCHAR(254) NULL,
        ProjectDirectorPhone NVARCHAR(30) NULL,
        ProjectDirectorPhoneExt NVARCHAR(20) NULL,
        ProjectDirectorFax NVARCHAR(30) NULL,

        -- Funding classifications

        FundingCHC BIT NULL,
        FundingMSAW BIT NULL,
        FundingHP BIT NULL,
        FundingRPH BIT NULL,

        -- Geographic classification

        UrbanRuralFlag NVARCHAR(100) NULL,

        -- Constraints

        CONSTRAINT PK_stg_HealthCenterInfo
            PRIMARY KEY (StagingRecordID),

        CONSTRAINT UQ_stg_HealthCenterInfo_BusinessKey
            UNIQUE (SourceReportingYear, BHCMISID),

        CONSTRAINT FK_stg_HealthCenterInfo_RawRecord
            FOREIGN KEY (RawRecordID)
            REFERENCES raw.HealthCenterInfo (RawRecordID),

        CONSTRAINT CK_stg_HealthCenterInfo_ReportingYear
            CHECK (ReportingYear = SourceReportingYear)
    );

END;
GO

-- A2. Health center site staging table

IF OBJECT_ID(N'stg.HealthCenterSiteInfo', N'U') IS NULL
BEGIN

    CREATE TABLE stg.HealthCenterSiteInfo
    (
        -- Technical identifiers and source lineage

        StagingRecordID BIGINT IDENTITY(1,1) NOT NULL,
        RawRecordID BIGINT NOT NULL,
        SourceReportingYear SMALLINT NOT NULL,
        LoadBatchID UNIQUEIDENTIFIER NOT NULL,

        StagedAtUTC DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        -- Health center and site identification

        BHCMISID NVARCHAR(20) NOT NULL,
        GrantNumber NVARCHAR(20) NULL,
        HealthCenterName NVARCHAR(200) NOT NULL,
        SiteName NVARCHAR(200) NOT NULL,

        -- Site classifications

        SiteType NVARCHAR(100) NULL,
        SiteStatus NVARCHAR(100) NULL,
        LocationType NVARCHAR(100) NULL,
        LocationSetting NVARCHAR(100) NULL,

        -- Operational characteristics

        OperationalSchedule NVARCHAR(100) NULL,
        CalendarSchedule NVARCHAR(100) NULL,
        TotalWeeklyHoursOfOperation DECIMAL(7,2) NULL,
        ServiceAreaPopulation NVARCHAR(100) NULL,
        SiteOperatedBy NVARCHAR(100) NULL,

        -- Physical site address

        SiteStreetAddress NVARCHAR(200) NULL,
        SiteCity NVARCHAR(100) NULL,
        SiteState NVARCHAR(2) NULL,
        SiteZIPCode NVARCHAR(15) NULL,

        -- Mailing address

        MailingStreetAddress NVARCHAR(200) NULL,
        MailingCity NVARCHAR(100) NULL,
        MailingState NVARCHAR(2) NULL,
        MailingZIPCode NVARCHAR(15) NULL,

        -- Medicaid identifiers

        MedicaidNumber NVARCHAR(100) NULL,
        MedicaidPharmNumber NVARCHAR(100) NULL,

        -- Source reporting timestamp

        DataAsof DATETIMEOFFSET(0) NULL,

        -- Constraints

        CONSTRAINT PK_stg_HealthCenterSiteInfo
            PRIMARY KEY (StagingRecordID),

        CONSTRAINT UQ_stg_HealthCenterSiteInfo_RawRecord
            UNIQUE (RawRecordID),

        CONSTRAINT FK_stg_HealthCenterSiteInfo_RawRecord
            FOREIGN KEY (RawRecordID)
            REFERENCES raw.HealthCenterSiteInfo (RawRecordID),

        CONSTRAINT CK_stg_HealthCenterSiteInfo_WeeklyHours
            CHECK (
                TotalWeeklyHoursOfOperation >= 0
                AND TotalWeeklyHoursOfOperation <= 168
            )
    );

END;
GO
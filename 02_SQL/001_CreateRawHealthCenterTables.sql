-- ============================================================
-- Project: Healthcare Operational Intelligence
-- Script: 001_CreateRawHealthCenterTables.sql
-- Purpose: Establish foundational raw ingestion tables
-- Source: HRSA Uniform Data System (UDS)
-- ============================================================

USE HealthcareIntelligenceDB;
GO

CREATE TABLE raw.HealthCenterInfo
(
    -- Technical metadata
    RawRecordID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceFileName NVARCHAR(255) NOT NULL,
    SourceWorksheet NVARCHAR(128) NOT NULL,
    SourceRowNumber INT NOT NULL,
    SourceReportingYear SMALLINT NOT NULL,
    LoadBatchID UNIQUEIDENTIFIER NOT NULL,
    LoadedAtUTC DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    -- Original source fields
    BHCMISID NVARCHAR(MAX),
    GrantNumber NVARCHAR(MAX),
    ReportingYear NVARCHAR(MAX),
    HealthCenterName NVARCHAR(MAX),
    HealthCenterStreetAddress NVARCHAR(MAX),
    HealthCenterOtherAddress NVARCHAR(MAX),
    HealthCenterCity NVARCHAR(MAX),
    HealthCenterState NVARCHAR(MAX),
    HealthCenterZIPCode NVARCHAR(MAX),
    ProjectDirector NVARCHAR(MAX),
    ProjectDirectorPhone NVARCHAR(MAX),
    ProjectDirectorPhoneExt NVARCHAR(MAX),
    ProjectDirectorFax NVARCHAR(MAX),
    ProjectDirectorEmail NVARCHAR(MAX),
    FundingCHC NVARCHAR(MAX),
    FundingMSAW NVARCHAR(MAX),
    FundingHP NVARCHAR(MAX),
    FundingRPH NVARCHAR(MAX),
    UrbanRuralFlag NVARCHAR(MAX)
);
GO

CREATE TABLE raw.HealthCenterSiteInfo
(
    -- Technical metadata
    RawRecordID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceFileName NVARCHAR(255) NOT NULL,
    SourceWorksheet NVARCHAR(128) NOT NULL,
    SourceRowNumber INT NOT NULL,
    SourceReportingYear SMALLINT NOT NULL,
    LoadBatchID UNIQUEIDENTIFIER NOT NULL,
    LoadedAtUTC DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    -- Original source fields
    BHCMISID NVARCHAR(MAX),
    GrantNumber NVARCHAR(MAX),
    HealthCenterName NVARCHAR(MAX),
    SiteName NVARCHAR(MAX),
    SiteType NVARCHAR(MAX),
    SiteStatus NVARCHAR(MAX),
    LocationType NVARCHAR(MAX),
    LocationSetting NVARCHAR(MAX),
    OperationalSchedule NVARCHAR(MAX),
    CalendarSchedule NVARCHAR(MAX),
    TotalWeeklyHoursOfOperation NVARCHAR(MAX),
    ServiceAreaPopulation NVARCHAR(MAX),
    SiteOperatedBy NVARCHAR(MAX),
    SiteStreetAddress NVARCHAR(MAX),
    SiteCity NVARCHAR(MAX),
    SiteState NVARCHAR(MAX),
    SiteZIPCode NVARCHAR(MAX),
    MailingStreetAddress NVARCHAR(MAX),
    MailingCity NVARCHAR(MAX),
    MailingState NVARCHAR(MAX),
    MailingZIPCode NVARCHAR(MAX),
    MedicaidNumber NVARCHAR(MAX),
    MedicaidPharmNumber NVARCHAR(MAX),
    DataAsof NVARCHAR(MAX)
);
GO
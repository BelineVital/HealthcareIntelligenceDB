
/*
===============================================================================
 Project:       Healthcare Intelligence Platform
 Database:      HealthcareIntelligenceDB
 Script:        010_LoadWarehouseDimensions.sql
 Phase:         4 - Dimensional Modeling
 Release:       1 - Healthcare Organization and Site Intelligence
 Author:        Beline Vital
 Created:       2026-12-12
 Version:       1.0

 Purpose:
     Populate foundational warehouse dimensions using validated
     staging records.

 Dependencies:
     009_CreateDimensionalWarehouseTables.sql

 Documentation:
     011_DimensionalModelDesign.md

 Load Strategy:
     - Insert new dimension records only.
     - Preserve existing surrogate keys.
     - Detect conflicting source and target records.
     - Preserve source lineage.
     - Support repeat execution against unchanged staging data.
     - Roll back the entire dimension load if validation fails.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @ReportingYearsInserted INT = 0;
DECLARE @HealthCentersInserted INT = 0;
DECLARE @ServiceSitesInserted INT = 0;

BEGIN TRY

    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    BEGIN TRANSACTION;

    /*
    ===========================================================================
    SECTION 1 - SOURCE PRE-LOAD VALIDATION
    ===========================================================================
    */

    IF NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo
    )
        THROW 51001, 'Health center staging is empty.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo
    )
        THROW 51002, 'Service site staging is empty.', 1;


    -- Validate organization reporting year consistency.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo
        WHERE ReportingYear <> SourceReportingYear
    )
        THROW 51003, 'Organization reporting year mismatch.', 1;


    -- Validate site-to-organization relationships.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM stg.HealthCenterInfo AS h
            WHERE h.BHCMISID = s.BHCMISID
              AND h.ReportingYear = s.SourceReportingYear
        )
    )
        THROW 51004, 'Unresolved site parent organization.', 1;


    -- Validate required annual funding indicators.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo
        WHERE FundingCHC IS NULL
           OR FundingMSAW IS NULL
           OR FundingHP IS NULL
           OR FundingRPH IS NULL
    )
        THROW 51005, 'Missing required funding indicators.', 1;


    -- Validate required site reference timestamps.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo
        WHERE DataAsof IS NULL
    )
        THROW 51006, 'Missing site DataAsof timestamp.', 1;

    PRINT 'Source pre-load validation passed.';


    /*
    ===========================================================================
    SECTION 2 - DETECT EXISTING HEALTH CENTER VERSION CONFLICTS

    EXCEPT provides NULL-aware comparison of source and target
    attributes using their SQL comparison semantics.
    ===========================================================================
    */

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        INNER JOIN dw.DimHealthCenter AS d
            ON s.BHCMISID = d.BHCMISID
           AND s.ReportingYear = d.ReportingYear
        WHERE EXISTS
        (
            SELECT
                s.GrantNumber,
                s.HealthCenterName,
                s.HealthCenterStreetAddress,
                s.HealthCenterOtherAddress,
                s.HealthCenterCity,
                s.HealthCenterState,
                s.HealthCenterZIPCode,
                s.UrbanRuralFlag,
                s.RawRecordID,
                s.StagingRecordID,
                s.LoadBatchID

            EXCEPT

            SELECT
                d.GrantNumber,
                d.HealthCenterName,
                d.HealthCenterStreetAddress,
                d.HealthCenterOtherAddress,
                d.HealthCenterCity,
                d.HealthCenterState,
                d.HealthCenterZIPCode,
                d.UrbanRuralFlag,
                d.RawRecordID,
                d.StagingRecordID,
                d.LoadBatchID
        )
    )
        THROW 51007, 'Existing health center version conflict detected.', 1;


    /*
    ===========================================================================
    SECTION 3 - DETECT EXISTING SERVICE SITE CONFLICTS
    ===========================================================================
    */

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        INNER JOIN dw.DimServiceSite AS d
            ON s.RawRecordID = d.RawRecordID
        WHERE EXISTS
        (
            SELECT
                s.BHCMISID,
                s.SourceReportingYear,
                s.SiteName,
                s.SiteType,
                s.SiteStatus,
                s.LocationType,
                s.LocationSetting,
                s.OperationalSchedule,
                s.CalendarSchedule,
                s.ServiceAreaPopulation,
                s.SiteOperatedBy,
                s.SiteStreetAddress,
                s.SiteCity,
                s.SiteState,
                s.SiteZIPCode,
                s.MailingStreetAddress,
                s.MailingCity,
                s.MailingState,
                s.MailingZIPCode,
                s.StagingRecordID,
                s.LoadBatchID

            EXCEPT

            SELECT
                d.BHCMISID,
                d.ReportingYear,
                d.SiteName,
                d.SiteType,
                d.SiteStatus,
                d.LocationType,
                d.LocationSetting,
                d.OperationalSchedule,
                d.CalendarSchedule,
                d.ServiceAreaPopulation,
                d.SiteOperatedBy,
                d.SiteStreetAddress,
                d.SiteCity,
                d.SiteState,
                d.SiteZIPCode,
                d.MailingStreetAddress,
                d.MailingCity,
                d.MailingState,
                d.MailingZIPCode,
                d.StagingRecordID,
                d.LoadBatchID
        )
    )
        THROW 51008, 'Existing service site record conflict detected.', 1;

    PRINT 'Existing dimension conflict checks passed.';


    /*
    ===========================================================================
    SECTION 4 - LOAD REPORTING YEAR DIMENSION
    ===========================================================================
    */

    ;WITH ReportingYears AS
    (
        SELECT ReportingYear
        FROM stg.HealthCenterInfo

        UNION

        SELECT SourceReportingYear
        FROM stg.HealthCenterSiteInfo
    )
    INSERT INTO dw.DimReportingYear
    (
        ReportingYearKey,
        ReportingYear
    )
    SELECT
        s.ReportingYear,
        s.ReportingYear
    FROM ReportingYears AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimReportingYear AS d
            WITH (UPDLOCK, HOLDLOCK)
        WHERE d.ReportingYearKey = s.ReportingYear
    );

    SET @ReportingYearsInserted = @@ROWCOUNT;


    /*
    ===========================================================================
    SECTION 5 - LOAD HEALTH CENTER DIMENSION
    ===========================================================================
    */

    INSERT INTO dw.DimHealthCenter
    (
        BHCMISID,
        ReportingYear,
        GrantNumber,
        HealthCenterName,
        HealthCenterStreetAddress,
        HealthCenterOtherAddress,
        HealthCenterCity,
        HealthCenterState,
        HealthCenterZIPCode,
        UrbanRuralFlag,
        RawRecordID,
        StagingRecordID,
        LoadBatchID
    )
    SELECT
        s.BHCMISID,
        s.ReportingYear,
        s.GrantNumber,
        s.HealthCenterName,
        s.HealthCenterStreetAddress,
        s.HealthCenterOtherAddress,
        s.HealthCenterCity,
        s.HealthCenterState,
        s.HealthCenterZIPCode,
        s.UrbanRuralFlag,
        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID
    FROM stg.HealthCenterInfo AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimHealthCenter AS d
            WITH (UPDLOCK, HOLDLOCK)
        WHERE d.BHCMISID = s.BHCMISID
          AND d.ReportingYear = s.ReportingYear
    );

    SET @HealthCentersInserted = @@ROWCOUNT;


    /*
    ===========================================================================
    SECTION 6 - LOAD SERVICE SITE DIMENSION
    ===========================================================================
    */

    INSERT INTO dw.DimServiceSite
    (
        BHCMISID,
        ReportingYear,
        SiteName,
        SiteType,
        SiteStatus,
        LocationType,
        LocationSetting,
        OperationalSchedule,
        CalendarSchedule,
        ServiceAreaPopulation,
        SiteOperatedBy,
        SiteStreetAddress,
        SiteCity,
        SiteState,
        SiteZIPCode,
        MailingStreetAddress,
        MailingCity,
        MailingState,
        MailingZIPCode,
        RawRecordID,
        StagingRecordID,
        LoadBatchID
    )
    SELECT
        s.BHCMISID,
        s.SourceReportingYear,
        s.SiteName,
        s.SiteType,
        s.SiteStatus,
        s.LocationType,
        s.LocationSetting,
        s.OperationalSchedule,
        s.CalendarSchedule,
        s.ServiceAreaPopulation,
        s.SiteOperatedBy,
        s.SiteStreetAddress,
        s.SiteCity,
        s.SiteState,
        s.SiteZIPCode,
        s.MailingStreetAddress,
        s.MailingCity,
        s.MailingState,
        s.MailingZIPCode,
        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID
    FROM stg.HealthCenterSiteInfo AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimServiceSite AS d
            WITH (UPDLOCK, HOLDLOCK)
        WHERE d.RawRecordID = s.RawRecordID
    );

    SET @ServiceSitesInserted = @@ROWCOUNT;


    /*
    ===========================================================================
    SECTION 7 - POST-LOAD VALIDATION
    ===========================================================================
    */

    -- Verify all staged reporting years are represented.

    IF EXISTS
    (
        SELECT ReportingYear
        FROM stg.HealthCenterInfo

        UNION

        SELECT SourceReportingYear
        FROM stg.HealthCenterSiteInfo

        EXCEPT

        SELECT ReportingYear
        FROM dw.DimReportingYear
    )
        THROW 51009, 'Missing reporting year dimension records.', 1;


    -- Verify complete organization dimension coverage.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimHealthCenter AS d
            WHERE d.BHCMISID = s.BHCMISID
              AND d.ReportingYear = s.ReportingYear
              AND d.RawRecordID = s.RawRecordID
              AND d.StagingRecordID = s.StagingRecordID
              AND d.LoadBatchID = s.LoadBatchID
        )
    )
        THROW 51010, 'Incomplete health center dimension coverage.', 1;


    -- Verify complete site dimension coverage.

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimServiceSite AS d
            WHERE d.RawRecordID = s.RawRecordID
              AND d.StagingRecordID = s.StagingRecordID
              AND d.ReportingYear = s.SourceReportingYear
              AND d.BHCMISID = s.BHCMISID
              AND d.LoadBatchID = s.LoadBatchID
        )
    )
        THROW 51011, 'Incomplete service site dimension coverage.', 1;


    -- Detect warehouse records absent from current staging.
    -- Restrict checks to reporting years present in staging.

    IF EXISTS
    (
        SELECT 1
        FROM dw.DimHealthCenter AS d
        WHERE EXISTS
        (
            SELECT 1
            FROM stg.HealthCenterInfo AS y
            WHERE y.ReportingYear = d.ReportingYear
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM stg.HealthCenterInfo AS s
            WHERE s.RawRecordID = d.RawRecordID
        )
    )
        THROW 51012, 'Unexpected health center dimension records.', 1;


    IF EXISTS
    (
        SELECT 1
        FROM dw.DimServiceSite AS d
        WHERE EXISTS
        (
            SELECT 1
            FROM stg.HealthCenterInfo AS y
            WHERE y.ReportingYear = d.ReportingYear
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM stg.HealthCenterSiteInfo AS s
            WHERE s.RawRecordID = d.RawRecordID
        )
    )
        THROW 51013, 'Unexpected service site dimension records.', 1;

    PRINT 'Dimension post-load validation passed.';


    /*
    ===========================================================================
    SECTION 8 - COMMIT AND REPORT LOAD RESULTS
    ===========================================================================
    */

    COMMIT TRANSACTION;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    SELECT
        'DimReportingYear' AS TableName,
        @ReportingYearsInserted AS RecordsInserted

    UNION ALL

    SELECT
        'DimHealthCenter',
        @HealthCentersInserted

    UNION ALL

    SELECT
        'DimServiceSite',
        @ServiceSitesInserted;

    PRINT '============================================';
    PRINT 'Warehouse dimension load completed.';
    PRINT '============================================';

END TRY

BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    PRINT 'Warehouse dimension load failed.';

    THROW;

END CATCH;
GO


/*
===============================================================================
 Project:       Healthcare Intelligence Platform
 Database:      HealthcareIntelligenceDB
 Script:        011_LoadWarehouseFacts.sql
 Phase:         4 - Dimensional Modeling
 Release:       1 - Healthcare Organization and Site Intelligence
 Author:        Beline Vital
 Created:       2026-12-12
 Version:       1.0

 Purpose:
     Populate annual health center reporting and site operations
     fact tables using validated staging records and warehouse
     dimension keys.

 Dependencies:
     009_CreateDimensionalWarehouseTables.sql
     010_LoadWarehouseDimensions.sql

 Documentation:
     011_DimensionalModelDesign.md

 Load Strategy:
     - Preserve distinct analytical business process grains.
     - Resolve dimension keys using validated source identifiers.
     - Preserve source lineage.
     - Detect existing fact conflicts.
     - Insert new records only.
     - Support repeat execution against unchanged staging data.
     - Roll back both fact loads if validation fails.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @HealthCenterFactsInserted INT = 0;
DECLARE @SiteFactsInserted INT = 0;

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
        THROW 51101, 'Health center staging is empty.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo
    )
        THROW 51102, 'Service site staging is empty.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo
        WHERE ReportingYear <> SourceReportingYear
           OR FundingCHC IS NULL
           OR FundingMSAW IS NULL
           OR FundingHP IS NULL
           OR FundingRPH IS NULL
    )
        THROW 51103, 'Invalid annual organization source records.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo
        WHERE DataAsof IS NULL
           OR TotalWeeklyHoursOfOperation < 0
           OR TotalWeeklyHoursOfOperation > 168
    )
        THROW 51104, 'Invalid site operations source records.', 1;

    PRINT 'Fact source pre-load validation passed.';


    /*
    ===========================================================================
    SECTION 2 - RESOLVE ANNUAL ORGANIZATION FACT SOURCE

    Grain:
        One reporting health center per reporting year.
    ===========================================================================
    */

    SELECT
        d.HealthCenterKey,
        y.ReportingYearKey,

        CONVERT(TINYINT, 1) AS HealthCenterCount,

        s.FundingCHC,
        s.FundingMSAW,
        s.FundingHP,
        s.FundingRPH,

        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID

    INTO #HealthCenterFactSource

    FROM stg.HealthCenterInfo AS s

    INNER JOIN dw.DimHealthCenter AS d
        ON d.BHCMISID = s.BHCMISID
       AND d.ReportingYear = s.ReportingYear
       AND d.RawRecordID = s.RawRecordID
       AND d.StagingRecordID = s.StagingRecordID
       AND d.LoadBatchID = s.LoadBatchID

    INNER JOIN dw.DimReportingYear AS y
        ON y.ReportingYear = s.ReportingYear;


    IF
    (
        SELECT COUNT_BIG(*)
        FROM #HealthCenterFactSource
    )
    <>
    (
        SELECT COUNT_BIG(*)
        FROM stg.HealthCenterInfo
    )
        THROW 51105, 'Incomplete annual fact dimension resolution.', 1;


    CREATE UNIQUE CLUSTERED INDEX
        IX_HealthCenterFactSource_Grain
    ON #HealthCenterFactSource
        (HealthCenterKey, ReportingYearKey);


    /*
    ===========================================================================
    SECTION 3 - RESOLVE SITE OPERATIONS FACT SOURCE

    Grain:
        One retained source site business record within a reporting year.
    ===========================================================================
    */

    SELECT
        h.HealthCenterKey,
        y.ReportingYearKey,
        d.ServiceSiteKey,

        CONVERT(TINYINT, 1) AS SiteRecordCount,

        s.TotalWeeklyHoursOfOperation AS WeeklyOperatingHours,
        s.DataAsof,

        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID

    INTO #SiteFactSource

    FROM stg.HealthCenterSiteInfo AS s

    INNER JOIN dw.DimHealthCenter AS h
        ON h.BHCMISID = s.BHCMISID
       AND h.ReportingYear = s.SourceReportingYear

    INNER JOIN dw.DimServiceSite AS d
        ON d.RawRecordID = s.RawRecordID
       AND d.StagingRecordID = s.StagingRecordID
       AND d.BHCMISID = s.BHCMISID
       AND d.ReportingYear = s.SourceReportingYear
       AND d.LoadBatchID = s.LoadBatchID

    INNER JOIN dw.DimReportingYear AS y
        ON y.ReportingYear = s.SourceReportingYear;


    IF
    (
        SELECT COUNT_BIG(*)
        FROM #SiteFactSource
    )
    <>
    (
        SELECT COUNT_BIG(*)
        FROM stg.HealthCenterSiteInfo
    )
        THROW 51106, 'Incomplete site fact dimension resolution.', 1;


    CREATE UNIQUE CLUSTERED INDEX
        IX_SiteFactSource_Grain
    ON #SiteFactSource
        (ServiceSiteKey);


    -- Verify that every site resolves to an annual reporting organization.

    IF EXISTS
    (
        SELECT 1
        FROM #SiteFactSource AS s
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #HealthCenterFactSource AS h
            WHERE h.HealthCenterKey = s.HealthCenterKey
              AND h.ReportingYearKey = s.ReportingYearKey
        )
    )
        THROW 51107, 'Site fact parent reporting organization missing.', 1;

    PRINT 'Fact dimension resolution passed.';


    /*
    ===========================================================================
    SECTION 4 - DETECT EXISTING ANNUAL FACT CONFLICTS
    ===========================================================================
    */

    IF EXISTS
    (
        SELECT 1
        FROM #HealthCenterFactSource AS s

        INNER JOIN dw.FactHealthCenterAnnual AS f
            ON f.HealthCenterKey = s.HealthCenterKey
           AND f.ReportingYearKey = s.ReportingYearKey

        WHERE EXISTS
        (
            SELECT
                s.HealthCenterCount,
                s.FundingCHC,
                s.FundingMSAW,
                s.FundingHP,
                s.FundingRPH,
                s.RawRecordID,
                s.StagingRecordID,
                s.LoadBatchID

            EXCEPT

            SELECT
                f.HealthCenterCount,
                f.FundingCHC,
                f.FundingMSAW,
                f.FundingHP,
                f.FundingRPH,
                f.RawRecordID,
                f.StagingRecordID,
                f.LoadBatchID
        )
    )
        THROW 51108, 'Existing annual organization fact conflict.', 1;


    /*
    ===========================================================================
    SECTION 5 - DETECT EXISTING SITE FACT CONFLICTS
    ===========================================================================
    */

    IF EXISTS
    (
        SELECT 1
        FROM #SiteFactSource AS s

        INNER JOIN dw.FactSiteOperations AS f
            ON f.ServiceSiteKey = s.ServiceSiteKey

        WHERE EXISTS
        (
            SELECT
                s.HealthCenterKey,
                s.ReportingYearKey,
                s.SiteRecordCount,
                s.WeeklyOperatingHours,
                s.DataAsof,
                DATEPART(TZOFFSET, s.DataAsof),
                s.RawRecordID,
                s.StagingRecordID,
                s.LoadBatchID

            EXCEPT

            SELECT
                f.HealthCenterKey,
                f.ReportingYearKey,
                f.SiteRecordCount,
                f.WeeklyOperatingHours,
                f.DataAsof,
                DATEPART(TZOFFSET, f.DataAsof),
                f.RawRecordID,
                f.StagingRecordID,
                f.LoadBatchID
        )
    )
        THROW 51109, 'Existing site operations fact conflict.', 1;

    PRINT 'Existing fact conflict checks passed.';


    /*
    ===========================================================================
    SECTION 6 - LOAD ANNUAL HEALTH CENTER FACT
    ===========================================================================
    */

    INSERT INTO dw.FactHealthCenterAnnual
    (
        HealthCenterKey,
        ReportingYearKey,
        HealthCenterCount,
        FundingCHC,
        FundingMSAW,
        FundingHP,
        FundingRPH,
        RawRecordID,
        StagingRecordID,
        LoadBatchID
    )
    SELECT
        s.HealthCenterKey,
        s.ReportingYearKey,
        s.HealthCenterCount,
        s.FundingCHC,
        s.FundingMSAW,
        s.FundingHP,
        s.FundingRPH,
        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID

    FROM #HealthCenterFactSource AS s

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.FactHealthCenterAnnual AS f
            WITH (UPDLOCK, HOLDLOCK)
        WHERE f.HealthCenterKey = s.HealthCenterKey
          AND f.ReportingYearKey = s.ReportingYearKey
    );

    SET @HealthCenterFactsInserted = @@ROWCOUNT;


    /*
    ===========================================================================
    SECTION 7 - LOAD SITE OPERATIONS FACT

    OperatingHoursReportedCount and OperatingHoursMissingCount
    are persisted computed columns and are not inserted manually.
    ===========================================================================
    */

    INSERT INTO dw.FactSiteOperations
    (
        HealthCenterKey,
        ReportingYearKey,
        ServiceSiteKey,
        SiteRecordCount,
        WeeklyOperatingHours,
        DataAsof,
        RawRecordID,
        StagingRecordID,
        LoadBatchID
    )
    SELECT
        s.HealthCenterKey,
        s.ReportingYearKey,
        s.ServiceSiteKey,
        s.SiteRecordCount,
        s.WeeklyOperatingHours,
        s.DataAsof,
        s.RawRecordID,
        s.StagingRecordID,
        s.LoadBatchID

    FROM #SiteFactSource AS s

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.FactSiteOperations AS f
            WITH (UPDLOCK, HOLDLOCK)
        WHERE f.ServiceSiteKey = s.ServiceSiteKey
    );

    SET @SiteFactsInserted = @@ROWCOUNT;


    /*
    ===========================================================================
    SECTION 8 - POST-LOAD RECONCILIATION
    ===========================================================================
    */

    -- Verify complete annual fact coverage and measure consistency.

    IF EXISTS
    (
        SELECT
            HealthCenterKey,
            ReportingYearKey,
            HealthCenterCount,
            FundingCHC,
            FundingMSAW,
            FundingHP,
            FundingRPH,
            RawRecordID,
            StagingRecordID,
            LoadBatchID
        FROM #HealthCenterFactSource

        EXCEPT

        SELECT
            HealthCenterKey,
            ReportingYearKey,
            HealthCenterCount,
            FundingCHC,
            FundingMSAW,
            FundingHP,
            FundingRPH,
            RawRecordID,
            StagingRecordID,
            LoadBatchID
        FROM dw.FactHealthCenterAnnual
    )
        THROW 51110, 'Annual fact reconciliation failed.', 1;


    -- Verify complete site fact coverage and measure consistency.

    IF EXISTS
    (
        SELECT
            HealthCenterKey,
            ReportingYearKey,
            ServiceSiteKey,
            SiteRecordCount,
            WeeklyOperatingHours,
            DataAsof,
            DATEPART(TZOFFSET, DataAsof),
            RawRecordID,
            StagingRecordID,
            LoadBatchID
        FROM #SiteFactSource

        EXCEPT

        SELECT
            HealthCenterKey,
            ReportingYearKey,
            ServiceSiteKey,
            SiteRecordCount,
            WeeklyOperatingHours,
            DataAsof,
            DATEPART(TZOFFSET, DataAsof),
            RawRecordID,
            StagingRecordID,
            LoadBatchID
        FROM dw.FactSiteOperations
    )
        THROW 51111, 'Site fact reconciliation failed.', 1;


    -- Detect unexpected annual facts in the loaded reporting years.

    IF EXISTS
    (
        SELECT 1
        FROM dw.FactHealthCenterAnnual AS f
        WHERE EXISTS
        (
            SELECT 1
            FROM #HealthCenterFactSource AS y
            WHERE y.ReportingYearKey = f.ReportingYearKey
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM #HealthCenterFactSource AS s
            WHERE s.HealthCenterKey = f.HealthCenterKey
              AND s.ReportingYearKey = f.ReportingYearKey
        )
    )
        THROW 51112, 'Unexpected annual fact records.', 1;


    -- Detect unexpected site facts in the loaded reporting years.

    IF EXISTS
    (
        SELECT 1
        FROM dw.FactSiteOperations AS f
        WHERE EXISTS
        (
            SELECT 1
            FROM #HealthCenterFactSource AS y
            WHERE y.ReportingYearKey = f.ReportingYearKey
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM #SiteFactSource AS s
            WHERE s.ServiceSiteKey = f.ServiceSiteKey
        )
    )
        THROW 51113, 'Unexpected site fact records.', 1;


    -- Verify computed operating hours indicators.

    IF EXISTS
    (
        SELECT 1
        FROM dw.FactSiteOperations
        WHERE OperatingHoursReportedCount
                + OperatingHoursMissingCount <> 1

           OR OperatingHoursReportedCount <>
                CASE
                    WHEN WeeklyOperatingHours IS NOT NULL THEN 1
                    ELSE 0
                END

           OR OperatingHoursMissingCount <>
                CASE
                    WHEN WeeklyOperatingHours IS NULL THEN 1
                    ELSE 0
                END
    )
        THROW 51114, 'Operating hours indicator reconciliation failed.', 1;

    PRINT 'Fact post-load reconciliation passed.';


    /*
    ===========================================================================
    SECTION 9 - COMMIT AND REPORT RESULTS
    ===========================================================================
    */

    DROP TABLE #HealthCenterFactSource;
    DROP TABLE #SiteFactSource;

    COMMIT TRANSACTION;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    SELECT
        'FactHealthCenterAnnual' AS TableName,
        @HealthCenterFactsInserted AS RecordsInserted

    UNION ALL

    SELECT
        'FactSiteOperations',
        @SiteFactsInserted;

    PRINT '============================================';
    PRINT 'Warehouse fact load completed.';
    PRINT '============================================';

END TRY

BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    DROP TABLE IF EXISTS #HealthCenterFactSource;
    DROP TABLE IF EXISTS #SiteFactSource;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    PRINT 'Warehouse fact load failed.';

    THROW;

END CATCH;
GO

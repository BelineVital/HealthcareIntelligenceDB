
/*
===============================================================================
 Project:       Healthcare Intelligence Platform
 Database:      HealthcareIntelligenceDB
 Script:        012_ValidateDimensionalWarehouse.sql
 Phase:         4 - Dimensional Modeling
 Release:       1 - Healthcare Organization and Site Intelligence
 Author:        Beline Vital
 Created:       2026-12-12
 Version:       1.0

 Purpose:
     Independently validate dimensional warehouse population,
     business grain, referential integrity, source lineage,
     measure accuracy and repeat-execution behavior.

 Dependencies:
     009_CreateDimensionalWarehouseTables.sql
     010_LoadWarehouseDimensions.sql
     011_LoadWarehouseFacts.sql

 Documentation:
     011_DimensionalModelDesign.md
     Section 17 - Dimensional Validation and Acceptance Criteria

 Notes:
     - Initial acceptance baseline: Reporting Year 2025.
     - No permanent warehouse records are modified.
     - Validation results are stored in a temporary table.
     - Known source limitations are evaluated against
       documented acceptance criteria.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;

DECLARE @ReportingYear SMALLINT = 2025;

DROP TABLE IF EXISTS #WarehouseQA;

CREATE TABLE #WarehouseQA
(
    ValidationID VARCHAR(15) NOT NULL PRIMARY KEY,
    ValidationCategory VARCHAR(50) NOT NULL,
    ValidationName NVARCHAR(200) NOT NULL,
    ExpectedValue DECIMAL(28,6) NOT NULL,
    ActualValue DECIMAL(28,6) NOT NULL,

    ValidationStatus AS
    (
        CASE
            WHEN ExpectedValue = ActualValue
                THEN 'PASS'
            ELSE 'FAIL'
        END
    )
);


/*
===============================================================================
 SECTION A1 - POPULATION RECONCILIATION

 DW-QA-001 through DW-QA-005
===============================================================================
*/

INSERT INTO #WarehouseQA
(
    ValidationID,
    ValidationCategory,
    ValidationName,
    ExpectedValue,
    ActualValue
)

SELECT
    'DW-QA-001',
    'Population',
    'Reporting year dimension records',
    1,
    COUNT_BIG(*)
FROM dw.DimReportingYear
WHERE ReportingYear = @ReportingYear

UNION ALL

SELECT
    'DW-QA-002',
    'Population',
    'Health center dimension records',
    1356,
    COUNT_BIG(*)
FROM dw.DimHealthCenter
WHERE ReportingYear = @ReportingYear

UNION ALL

SELECT
    'DW-QA-003',
    'Population',
    'Service site dimension records',
    16661,
    COUNT_BIG(*)
FROM dw.DimServiceSite
WHERE ReportingYear = @ReportingYear

UNION ALL

SELECT
    'DW-QA-004',
    'Population',
    'Annual health center fact records',
    1356,
    COUNT_BIG(*)
FROM dw.FactHealthCenterAnnual
WHERE ReportingYearKey = @ReportingYear

UNION ALL

SELECT
    'DW-QA-005',
    'Population',
    'Site operations fact records',
    16661,
    COUNT_BIG(*)
FROM dw.FactSiteOperations
WHERE ReportingYearKey = @ReportingYear;


/*
===============================================================================
 SECTION A2 - BUSINESS GRAIN AND UNIQUENESS

 DW-QA-006 through DW-QA-009

 Duplicate counts represent duplicate key groups.
===============================================================================
*/

INSERT INTO #WarehouseQA
(
    ValidationID,
    ValidationCategory,
    ValidationName,
    ExpectedValue,
    ActualValue
)

SELECT
    'DW-QA-006',
    'Uniqueness',
    'Duplicate health center annual versions',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        BHCMISID,
        ReportingYear
    FROM dw.DimHealthCenter
    GROUP BY
        BHCMISID,
        ReportingYear
    HAVING COUNT_BIG(*) > 1
) AS DuplicateGroups

UNION ALL

SELECT
    'DW-QA-007',
    'Uniqueness',
    'Duplicate retained site record identities',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT RawRecordID
    FROM dw.DimServiceSite
    GROUP BY RawRecordID
    HAVING COUNT_BIG(*) > 1
) AS DuplicateGroups

UNION ALL

SELECT
    'DW-QA-008',
    'Uniqueness',
    'Duplicate annual health center facts',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        HealthCenterKey,
        ReportingYearKey
    FROM dw.FactHealthCenterAnnual
    GROUP BY
        HealthCenterKey,
        ReportingYearKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateGroups

UNION ALL

SELECT
    'DW-QA-009',
    'Uniqueness',
    'Duplicate site operations facts',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT ServiceSiteKey
    FROM dw.FactSiteOperations
    GROUP BY ServiceSiteKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateGroups;



/*
===============================================================================
 SECTION B1 - REFERENTIAL INTEGRITY AND LINEAGE

 DW-QA-010 through DW-QA-020

 Purpose:
     Independently validate dimension relationships,
     reporting year consistency, source lineage,
     staging coverage and duplicate exclusion integrity.

 Validation Scope:
     Relationship and lineage checks cover all loaded records.
     Known population exceptions are evaluated for the
     approved reporting year.
===============================================================================
*/


/*
-------------------------------------------------------------------------------
 DW-QA-010 - Unresolved organization dimension keys
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
(
    ValidationID,
    ValidationCategory,
    ValidationName,
    ExpectedValue,
    ActualValue
)
SELECT
    'DW-QA-010',
    'Referential Integrity',
    'Unresolved organization dimension keys',
    0,
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactHealthCenterAnnual AS f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimHealthCenter AS d
            WHERE d.HealthCenterKey = f.HealthCenterKey
        )
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactSiteOperations AS f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimHealthCenter AS d
            WHERE d.HealthCenterKey = f.HealthCenterKey
        )
    );


/*
-------------------------------------------------------------------------------
 DW-QA-011 - Unresolved site dimension keys
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-011',
    'Referential Integrity',
    'Unresolved site dimension keys',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f
WHERE NOT EXISTS
(
    SELECT 1
    FROM dw.DimServiceSite AS d
    WHERE d.ServiceSiteKey = f.ServiceSiteKey
);


/*
-------------------------------------------------------------------------------
 DW-QA-012 - Unresolved reporting year keys
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-012',
    'Referential Integrity',
    'Unresolved reporting year keys',
    0,
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactHealthCenterAnnual AS f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimReportingYear AS d
            WHERE d.ReportingYearKey = f.ReportingYearKey
        )
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactSiteOperations AS f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimReportingYear AS d
            WHERE d.ReportingYearKey = f.ReportingYearKey
        )
    );


/*
-------------------------------------------------------------------------------
 DW-QA-013 - Organization reporting year mismatches
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-013',
    'Referential Integrity',
    'Organization reporting year mismatches',
    0,
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactHealthCenterAnnual AS f
        INNER JOIN dw.DimHealthCenter AS d
            ON d.HealthCenterKey = f.HealthCenterKey
        WHERE d.ReportingYear <> f.ReportingYearKey
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactSiteOperations AS f
        INNER JOIN dw.DimHealthCenter AS d
            ON d.HealthCenterKey = f.HealthCenterKey
        WHERE d.ReportingYear <> f.ReportingYearKey
    );


/*
-------------------------------------------------------------------------------
 DW-QA-014 - Site reporting year mismatches
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-014',
    'Referential Integrity',
    'Site reporting year mismatches',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f
INNER JOIN dw.DimServiceSite AS d
    ON d.ServiceSiteKey = f.ServiceSiteKey
WHERE d.ReportingYear <> f.ReportingYearKey;


/*
-------------------------------------------------------------------------------
 DW-QA-015 - Site parent organization mismatches
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-015',
    'Referential Integrity',
    'Site parent organization mismatches',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f
INNER JOIN dw.DimServiceSite AS s
    ON s.ServiceSiteKey = f.ServiceSiteKey
INNER JOIN dw.DimHealthCenter AS h
    ON h.HealthCenterKey = f.HealthCenterKey
WHERE s.BHCMISID <> h.BHCMISID;


/*
-------------------------------------------------------------------------------
 DW-QA-016 - Raw or staging lineage mismatches

 Validate:
     - Warehouse-to-staging lineage.
     - Staging-to-raw lineage.
     - Fact-to-dimension lineage.
     - Source organization identity and reporting year.

 Count represents affected warehouse records.
-------------------------------------------------------------------------------
*/

;WITH LineageFailures AS
(
    -- Health center dimension lineage.

    SELECT
        'DimHealthCenter' AS TableName,
        CONVERT(BIGINT, d.HealthCenterKey) AS WarehouseKey
    FROM dw.DimHealthCenter AS d

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        INNER JOIN raw.HealthCenterInfo AS r
            ON r.RawRecordID = s.RawRecordID
           AND r.LoadBatchID = s.LoadBatchID
           AND r.SourceReportingYear = s.SourceReportingYear

        WHERE s.StagingRecordID = d.StagingRecordID
          AND s.RawRecordID = d.RawRecordID
          AND s.LoadBatchID = d.LoadBatchID
          AND s.BHCMISID = d.BHCMISID
          AND s.ReportingYear = d.ReportingYear
          AND s.SourceReportingYear = d.ReportingYear
    )

    UNION ALL

    -- Service site dimension lineage.

    SELECT
        'DimServiceSite',
        CONVERT(BIGINT, d.ServiceSiteKey)
    FROM dw.DimServiceSite AS d

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        INNER JOIN raw.HealthCenterSiteInfo AS r
            ON r.RawRecordID = s.RawRecordID
           AND r.LoadBatchID = s.LoadBatchID
           AND r.SourceReportingYear = s.SourceReportingYear

        WHERE s.StagingRecordID = d.StagingRecordID
          AND s.RawRecordID = d.RawRecordID
          AND s.LoadBatchID = d.LoadBatchID
          AND s.BHCMISID = d.BHCMISID
          AND s.SourceReportingYear = d.ReportingYear
    )

    UNION ALL

    -- Annual organization fact lineage.

    SELECT
        'FactHealthCenterAnnual',
        f.HealthCenterAnnualKey
    FROM dw.FactHealthCenterAnnual AS f

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimHealthCenter AS d
        INNER JOIN stg.HealthCenterInfo AS s
            ON s.StagingRecordID = d.StagingRecordID
           AND s.RawRecordID = d.RawRecordID
           AND s.LoadBatchID = d.LoadBatchID
           AND s.BHCMISID = d.BHCMISID
           AND s.ReportingYear = d.ReportingYear
        INNER JOIN raw.HealthCenterInfo AS r
            ON r.RawRecordID = s.RawRecordID
           AND r.LoadBatchID = s.LoadBatchID
           AND r.SourceReportingYear = s.SourceReportingYear

        WHERE d.HealthCenterKey = f.HealthCenterKey
          AND d.ReportingYear = f.ReportingYearKey
          AND s.SourceReportingYear = f.ReportingYearKey
          AND s.RawRecordID = f.RawRecordID
          AND s.StagingRecordID = f.StagingRecordID
          AND s.LoadBatchID = f.LoadBatchID
    )

    UNION ALL

    -- Site operations fact lineage.

    SELECT
        'FactSiteOperations',
        f.SiteOperationsKey
    FROM dw.FactSiteOperations AS f

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimServiceSite AS d
        INNER JOIN stg.HealthCenterSiteInfo AS s
            ON s.StagingRecordID = d.StagingRecordID
           AND s.RawRecordID = d.RawRecordID
           AND s.LoadBatchID = d.LoadBatchID
           AND s.BHCMISID = d.BHCMISID
           AND s.SourceReportingYear = d.ReportingYear
        INNER JOIN raw.HealthCenterSiteInfo AS r
            ON r.RawRecordID = s.RawRecordID
           AND r.LoadBatchID = s.LoadBatchID
           AND r.SourceReportingYear = s.SourceReportingYear
        INNER JOIN dw.DimHealthCenter AS h
            ON h.HealthCenterKey = f.HealthCenterKey
           AND h.BHCMISID = s.BHCMISID
           AND h.ReportingYear = s.SourceReportingYear

        WHERE d.ServiceSiteKey = f.ServiceSiteKey
          AND d.ReportingYear = f.ReportingYearKey
          AND s.RawRecordID = f.RawRecordID
          AND s.StagingRecordID = f.StagingRecordID
          AND s.LoadBatchID = f.LoadBatchID
    )
)

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-016',
    'Source Lineage',
    'Raw or staging lineage mismatches',
    0,
    COUNT_BIG(*)
FROM LineageFailures;


/*
-------------------------------------------------------------------------------
 DW-QA-017 - Validated staging records missing from warehouse

 A staging record is counted once if either its required
 dimension or fact record is absent.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-017',
    'Source Coverage',
    'Validated staging records missing from warehouse',
    0,
    (
        SELECT COUNT_BIG(*)
        FROM stg.HealthCenterInfo AS s

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimHealthCenter AS d
            WHERE d.RawRecordID = s.RawRecordID
        )
        OR NOT EXISTS
        (
            SELECT 1
            FROM dw.FactHealthCenterAnnual AS f
            WHERE f.RawRecordID = s.RawRecordID
        )
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM stg.HealthCenterSiteInfo AS s

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dw.DimServiceSite AS d
            WHERE d.RawRecordID = s.RawRecordID
        )
        OR NOT EXISTS
        (
            SELECT 1
            FROM dw.FactSiteOperations AS f
            WHERE f.RawRecordID = s.RawRecordID
        )
    );


/*
-------------------------------------------------------------------------------
 DW-QA-018 - Excluded duplicate site records in warehouse

 Confirm that records excluded during staging have not
 reappeared in either site warehouse table.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-018',
    'Source Coverage',
    'Excluded duplicate site records present in warehouse',
    0,
    COUNT_BIG(*)
FROM audit.HealthCenterSiteDuplicateExclusion AS a

WHERE EXISTS
(
    SELECT 1
    FROM dw.DimServiceSite AS d
    WHERE d.RawRecordID = a.ExcludedRawRecordID
)
OR EXISTS
(
    SELECT 1
    FROM dw.FactSiteOperations AS f
    WHERE f.RawRecordID = a.ExcludedRawRecordID
);


/*
-------------------------------------------------------------------------------
 DW-QA-019 - Health centers without associated site facts

 Known source limitation:
     Four reporting organizations have no associated
     retained site records for reporting year 2025.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-019',
    'Source Coverage',
    'Health centers without associated site facts',
    4,
    COUNT_BIG(*)
FROM dw.FactHealthCenterAnnual AS h

WHERE h.ReportingYearKey = @ReportingYear
AND NOT EXISTS
(
    SELECT 1
    FROM dw.FactSiteOperations AS s
    WHERE s.HealthCenterKey = h.HealthCenterKey
      AND s.ReportingYearKey = h.ReportingYearKey
);


/*
-------------------------------------------------------------------------------
 DW-QA-020 - Unexpected warehouse records

 Identify source-derived warehouse records without
 corresponding validated staging records.

 Count represents affected warehouse rows, including
 reporting year dimension rows.
-------------------------------------------------------------------------------
*/

;WITH UnexpectedRecords AS
(
    SELECT
        'DimReportingYear' AS TableName,
        CONVERT(BIGINT, d.ReportingYearKey) AS WarehouseKey
    FROM dw.DimReportingYear AS d
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        WHERE s.ReportingYear = d.ReportingYear
    )
    AND NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        WHERE s.SourceReportingYear = d.ReportingYear
    )

    UNION ALL

    SELECT
        'DimHealthCenter',
        CONVERT(BIGINT, d.HealthCenterKey)
    FROM dw.DimHealthCenter AS d
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        WHERE s.RawRecordID = d.RawRecordID
    )

    UNION ALL

    SELECT
        'DimServiceSite',
        CONVERT(BIGINT, d.ServiceSiteKey)
    FROM dw.DimServiceSite AS d
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        WHERE s.RawRecordID = d.RawRecordID
    )

    UNION ALL

    SELECT
        'FactHealthCenterAnnual',
        f.HealthCenterAnnualKey
    FROM dw.FactHealthCenterAnnual AS f
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo AS s
        WHERE s.RawRecordID = f.RawRecordID
    )

    UNION ALL

    SELECT
        'FactSiteOperations',
        f.SiteOperationsKey
    FROM dw.FactSiteOperations AS f
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo AS s
        WHERE s.RawRecordID = f.RawRecordID
    )
)

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-020',
    'Source Coverage',
    'Unexpected warehouse records without staging records',
    0,
    COUNT_BIG(*)
FROM UnexpectedRecords;


/*
===============================================================================
 SECTION B2 - MEASURE AND ATTRIBUTE RECONCILIATION

 DW-QA-021 through DW-QA-032

 Purpose:
     Independently reconcile warehouse measures and descriptive
     attributes against validated staging records.

 Validation Scope:
     Population and aggregate measures use the approved reporting year.
     Record-level consistency checks cover all loaded records.
===============================================================================
*/


/*
-------------------------------------------------------------------------------
 DW-QA-021 through DW-QA-024 - Foundational measures
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-021',
    'Measure Reconciliation',
    'Sum of HealthCenterCount',
    1356,
    COALESCE(SUM(CONVERT(BIGINT, HealthCenterCount)), 0)
FROM dw.FactHealthCenterAnnual
WHERE ReportingYearKey = @ReportingYear

UNION ALL

SELECT
    'DW-QA-022',
    'Measure Reconciliation',
    'Sum of SiteRecordCount',
    16661,
    COALESCE(SUM(CONVERT(BIGINT, SiteRecordCount)), 0)
FROM dw.FactSiteOperations
WHERE ReportingYearKey = @ReportingYear

UNION ALL

SELECT
    'DW-QA-023',
    'Measure Reconciliation',
    'Sites with reported weekly hours',
    16658,
    COALESCE(SUM(CONVERT(BIGINT, OperatingHoursReportedCount)), 0)
FROM dw.FactSiteOperations
WHERE ReportingYearKey = @ReportingYear

UNION ALL

SELECT
    'DW-QA-024',
    'Measure Reconciliation',
    'Sites with missing weekly hours',
    3,
    COALESCE(SUM(CONVERT(BIGINT, OperatingHoursMissingCount)), 0)
FROM dw.FactSiteOperations
WHERE ReportingYearKey = @ReportingYear;


/*
-------------------------------------------------------------------------------
 DW-QA-025 - Invalid weekly operating hours

 NULL values are permitted.
 Reported numeric values must be between 0 and 168.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-025',
    'Measure Reconciliation',
    'Invalid weekly operating hours',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations
WHERE WeeklyOperatingHours < 0
   OR WeeklyOperatingHours > 168;


/*
-------------------------------------------------------------------------------
 DW-QA-026 - Operating hours indicator inconsistencies
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-026',
    'Measure Reconciliation',
    'Operating hours indicator inconsistencies',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations
WHERE OperatingHoursReportedCount IS NULL
   OR OperatingHoursMissingCount IS NULL
   OR OperatingHoursReportedCount NOT IN (0, 1)
   OR OperatingHoursMissingCount NOT IN (0, 1)
   OR OperatingHoursReportedCount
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
        END;


/*
-------------------------------------------------------------------------------
 DW-QA-027 - Funding indicator mismatches

 Count affected annual organization fact records.
 EXCEPT provides NULL-aware value comparison.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-027',
    'Measure Reconciliation',
    'Funding indicator mismatches',
    0,
    COUNT_BIG(*)
FROM dw.FactHealthCenterAnnual AS f

INNER JOIN stg.HealthCenterInfo AS s
    ON s.RawRecordID = f.RawRecordID

WHERE EXISTS
(
    SELECT
        s.FundingCHC,
        s.FundingMSAW,
        s.FundingHP,
        s.FundingRPH

    EXCEPT

    SELECT
        f.FundingCHC,
        f.FundingMSAW,
        f.FundingHP,
        f.FundingRPH
);


/*
-------------------------------------------------------------------------------
 DW-QA-028 - Weekly operating hours mismatches

 Preserve the distinction between NULL and zero.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-028',
    'Measure Reconciliation',
    'Weekly operating hours mismatches',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f

INNER JOIN stg.HealthCenterSiteInfo AS s
    ON s.RawRecordID = f.RawRecordID

WHERE EXISTS
(
    SELECT s.TotalWeeklyHoursOfOperation

    EXCEPT

    SELECT f.WeeklyOperatingHours
);


/*
-------------------------------------------------------------------------------
 DW-QA-029 - Total reported weekly hours

 Expected value is calculated independently from staging.
 Actual value is calculated from the warehouse.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-029',
    'Measure Reconciliation',
    'Total reported weekly operating hours',

    (
        SELECT COALESCE(SUM(TotalWeeklyHoursOfOperation), 0)
        FROM stg.HealthCenterSiteInfo
        WHERE SourceReportingYear = @ReportingYear
    ),

    (
        SELECT COALESCE(SUM(WeeklyOperatingHours), 0)
        FROM dw.FactSiteOperations
        WHERE ReportingYearKey = @ReportingYear
    );


/*
-------------------------------------------------------------------------------
 DW-QA-030 - Funding classification totals

 Reconcile each funding classification independently.

 Expected: 0 mismatched funding classifications.
 Actual: Number of classifications with unequal totals.

 Funding classifications overlap and must not be combined
 into a distinct organization count.
-------------------------------------------------------------------------------
*/

;WITH StagingFunding AS
(
    SELECT
        COALESCE(SUM(CONVERT(BIGINT, FundingCHC)), 0)
            AS CHC,
        COALESCE(SUM(CONVERT(BIGINT, FundingMSAW)), 0)
            AS MSAW,
        COALESCE(SUM(CONVERT(BIGINT, FundingHP)), 0)
            AS HP,
        COALESCE(SUM(CONVERT(BIGINT, FundingRPH)), 0)
            AS RPH
    FROM stg.HealthCenterInfo
    WHERE ReportingYear = @ReportingYear
),
WarehouseFunding AS
(
    SELECT
        COALESCE(SUM(CONVERT(BIGINT, FundingCHC)), 0)
            AS CHC,
        COALESCE(SUM(CONVERT(BIGINT, FundingMSAW)), 0)
            AS MSAW,
        COALESCE(SUM(CONVERT(BIGINT, FundingHP)), 0)
            AS HP,
        COALESCE(SUM(CONVERT(BIGINT, FundingRPH)), 0)
            AS RPH
    FROM dw.FactHealthCenterAnnual
    WHERE ReportingYearKey = @ReportingYear
)

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-030',
    'Measure Reconciliation',
    'Funding classification total mismatches',
    0,

    CASE WHEN s.CHC <> w.CHC THEN 1 ELSE 0 END
    +
    CASE WHEN s.MSAW <> w.MSAW THEN 1 ELSE 0 END
    +
    CASE WHEN s.HP <> w.HP THEN 1 ELSE 0 END
    +
    CASE WHEN s.RPH <> w.RPH THEN 1 ELSE 0 END

FROM StagingFunding AS s
CROSS JOIN WarehouseFunding AS w;


/*
-------------------------------------------------------------------------------
 DW-QA-031 - Descriptive attribute mismatches

 Compare all approved descriptive attributes retained in
 DimHealthCenter and DimServiceSite.

 Binary conversion provides exact text comparison,
 including case and trailing spaces.

 Count represents affected dimension records.
-------------------------------------------------------------------------------
*/

;WITH AttributeMismatches AS
(
    -- Organization descriptive attributes.

    SELECT
        'DimHealthCenter' AS TableName,
        CONVERT(BIGINT, d.HealthCenterKey) AS WarehouseKey

    FROM dw.DimHealthCenter AS d

    INNER JOIN stg.HealthCenterInfo AS s
        ON s.RawRecordID = d.RawRecordID

    WHERE EXISTS
    (
        SELECT
            CONVERT(VARBINARY(MAX), s.BHCMISID),
            s.ReportingYear,
            CONVERT(VARBINARY(MAX), s.GrantNumber),
            CONVERT(VARBINARY(MAX), s.HealthCenterName),
            CONVERT(VARBINARY(MAX), s.HealthCenterStreetAddress),
            CONVERT(VARBINARY(MAX), s.HealthCenterOtherAddress),
            CONVERT(VARBINARY(MAX), s.HealthCenterCity),
            CONVERT(VARBINARY(MAX), s.HealthCenterState),
            CONVERT(VARBINARY(MAX), s.HealthCenterZIPCode),
            CONVERT(VARBINARY(MAX), s.UrbanRuralFlag)

        EXCEPT

        SELECT
            CONVERT(VARBINARY(MAX), d.BHCMISID),
            d.ReportingYear,
            CONVERT(VARBINARY(MAX), d.GrantNumber),
            CONVERT(VARBINARY(MAX), d.HealthCenterName),
            CONVERT(VARBINARY(MAX), d.HealthCenterStreetAddress),
            CONVERT(VARBINARY(MAX), d.HealthCenterOtherAddress),
            CONVERT(VARBINARY(MAX), d.HealthCenterCity),
            CONVERT(VARBINARY(MAX), d.HealthCenterState),
            CONVERT(VARBINARY(MAX), d.HealthCenterZIPCode),
            CONVERT(VARBINARY(MAX), d.UrbanRuralFlag)
    )

    UNION ALL

    -- Service site descriptive attributes.

    SELECT
        'DimServiceSite',
        CONVERT(BIGINT, d.ServiceSiteKey)

    FROM dw.DimServiceSite AS d

    INNER JOIN stg.HealthCenterSiteInfo AS s
        ON s.RawRecordID = d.RawRecordID

    WHERE EXISTS
    (
        SELECT
            CONVERT(VARBINARY(MAX), s.BHCMISID),
            s.SourceReportingYear,
            CONVERT(VARBINARY(MAX), s.SiteName),
            CONVERT(VARBINARY(MAX), s.SiteType),
            CONVERT(VARBINARY(MAX), s.SiteStatus),
            CONVERT(VARBINARY(MAX), s.LocationType),
            CONVERT(VARBINARY(MAX), s.LocationSetting),
            CONVERT(VARBINARY(MAX), s.OperationalSchedule),
            CONVERT(VARBINARY(MAX), s.CalendarSchedule),
            CONVERT(VARBINARY(MAX), s.ServiceAreaPopulation),
            CONVERT(VARBINARY(MAX), s.SiteOperatedBy),
            CONVERT(VARBINARY(MAX), s.SiteStreetAddress),
            CONVERT(VARBINARY(MAX), s.SiteCity),
            CONVERT(VARBINARY(MAX), s.SiteState),
            CONVERT(VARBINARY(MAX), s.SiteZIPCode),
            CONVERT(VARBINARY(MAX), s.MailingStreetAddress),
            CONVERT(VARBINARY(MAX), s.MailingCity),
            CONVERT(VARBINARY(MAX), s.MailingState),
            CONVERT(VARBINARY(MAX), s.MailingZIPCode)

        EXCEPT

        SELECT
            CONVERT(VARBINARY(MAX), d.BHCMISID),
            d.ReportingYear,
            CONVERT(VARBINARY(MAX), d.SiteName),
            CONVERT(VARBINARY(MAX), d.SiteType),
            CONVERT(VARBINARY(MAX), d.SiteStatus),
            CONVERT(VARBINARY(MAX), d.LocationType),
            CONVERT(VARBINARY(MAX), d.LocationSetting),
            CONVERT(VARBINARY(MAX), d.OperationalSchedule),
            CONVERT(VARBINARY(MAX), d.CalendarSchedule),
            CONVERT(VARBINARY(MAX), d.ServiceAreaPopulation),
            CONVERT(VARBINARY(MAX), d.SiteOperatedBy),
            CONVERT(VARBINARY(MAX), d.SiteStreetAddress),
            CONVERT(VARBINARY(MAX), d.SiteCity),
            CONVERT(VARBINARY(MAX), d.SiteState),
            CONVERT(VARBINARY(MAX), d.SiteZIPCode),
            CONVERT(VARBINARY(MAX), d.MailingStreetAddress),
            CONVERT(VARBINARY(MAX), d.MailingCity),
            CONVERT(VARBINARY(MAX), d.MailingState),
            CONVERT(VARBINARY(MAX), d.MailingZIPCode)
    )
)

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-031',
    'Attribute Reconciliation',
    'Descriptive attribute mismatches',
    0,
    COUNT_BIG(*)
FROM AttributeMismatches;


/*
-------------------------------------------------------------------------------
 DW-QA-032 - DataAsof mismatches

 Compare both timestamp value and original timezone offset.
-------------------------------------------------------------------------------
*/

INSERT INTO #WarehouseQA
SELECT
    'DW-QA-032',
    'Attribute Reconciliation',
    'DataAsof mismatches',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f

INNER JOIN stg.HealthCenterSiteInfo AS s
    ON s.RawRecordID = f.RawRecordID

WHERE EXISTS
(
    SELECT
        s.DataAsof,
        DATEPART(TZOFFSET, s.DataAsof)

    EXCEPT

    SELECT
        f.DataAsof,
        DATEPART(TZOFFSET, f.DataAsof)
);



/*
===============================================================================
 SECTION A3 - VALIDATION RESULTS

 This output section will eventually be moved to the end
 of the completed validation script.
===============================================================================
*/

SELECT
    ValidationID,
    ValidationCategory,
    ValidationName,
    ExpectedValue,
    ActualValue,
    ValidationStatus
FROM #WarehouseQA
ORDER BY ValidationID;


-- Validation summary

SELECT
    COUNT(*) AS TotalChecks,

    SUM
    (
        CASE
            WHEN ValidationStatus = 'PASS' THEN 1
            ELSE 0
        END
    ) AS PassedChecks,

    SUM
    (
        CASE
            WHEN ValidationStatus = 'FAIL' THEN 1
            ELSE 0
        END
    ) AS FailedChecks,

    CAST
    (
        100.0 *
        SUM
        (
            CASE
                WHEN ValidationStatus = 'PASS' THEN 1
                ELSE 0
            END
        )
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS PassRatePct

FROM #WarehouseQA;



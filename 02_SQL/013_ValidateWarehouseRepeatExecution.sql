/*
===============================================================================
 Project:       Healthcare Intelligence Platform
 Database:      HealthcareIntelligenceDB
 Script:        013_ValidateWarehouseRepeatExecution.sql
 Phase:         4 - Dimensional Modeling
 Release:       1 - Healthcare Organization and Site Intelligence
 Author:        Beline Vital
 Created:       2026-12-12
 Version:       1.0

 Purpose:
     Validate warehouse repeat execution and surrogate key
     stability under unchanged source conditions.

 Dependencies:
     009_CreateDimensionalWarehouseTables.sql
     010_LoadWarehouseDimensions.sql
     011_LoadWarehouseFacts.sql

 Documentation:
     011_DimensionalModelDesign.md
     012_DimensionalImplementationAndValidation.md

 Acceptance Criteria:
     DW-QA-033 through DW-QA-038

 Execution Procedure:
     1. Execute only the baseline capture section.
     2. Keep the baseline SQL session open.
     3. Execute script 010 in a separate session.
     4. Confirm zero additional dimension inserts.
     5. Execute script 011 in a separate session.
     6. Confirm zero additional fact inserts.
     7. Return to the original baseline session.
     8. Execute only the key comparison section.
     9. Review reconciliation and exception results.

 IMPORTANT:
     Do not execute the entire script as a single operation.
     Warehouse loads must occur between baseline capture
     and post-execution comparison.

     Do not modify staging records or execute concurrent
     warehouse loads during the validation procedure.

 Validation Baseline:
     Reporting Year:             2025
     Expected Key Mappings:      36,035
     Expected Additional Rows:   0
     Expected Missing Rows:      0
     Expected Changed Keys:      0

 Limitations:
     Validates controlled repeat execution only.
     Does not establish concurrent execution safety,
     source correction handling or cross-year site identity.
===============================================================================
*/



USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;

DROP TABLE IF EXISTS #BaselineWarehouseKeys;

CREATE TABLE #BaselineWarehouseKeys
(
    TableName SYSNAME NOT NULL,
    SourceIdentity BIGINT NOT NULL,
    WarehouseKey BIGINT NOT NULL,

    PRIMARY KEY (TableName, SourceIdentity)
);

INSERT INTO #BaselineWarehouseKeys
(
    TableName,
    SourceIdentity,
    WarehouseKey
)

SELECT
    'DimReportingYear',
    ReportingYear,
    ReportingYearKey
FROM dw.DimReportingYear

UNION ALL

SELECT
    'DimHealthCenter',
    RawRecordID,
    HealthCenterKey
FROM dw.DimHealthCenter

UNION ALL

SELECT
    'DimServiceSite',
    RawRecordID,
    ServiceSiteKey
FROM dw.DimServiceSite

UNION ALL

SELECT
    'FactHealthCenterAnnual',
    RawRecordID,
    HealthCenterAnnualKey
FROM dw.FactHealthCenterAnnual

UNION ALL

SELECT
    'FactSiteOperations',
    RawRecordID,
    SiteOperationsKey
FROM dw.FactSiteOperations;

SELECT
    TableName,
    COUNT_BIG(*) AS BaselineRecords
FROM #BaselineWarehouseKeys
GROUP BY TableName
ORDER BY TableName;

SELECT
    COUNT_BIG(*) AS TotalBaselineRecords
FROM #BaselineWarehouseKeys;


/*
===============================================================================
 SECTION C3 - WAREHOUSE KEY STABILITY VALIDATION

 Validation: DW-QA-038

 Purpose:
     Compare warehouse source identities and surrogate keys
     before and after controlled repeat execution.

 Acceptance Criteria:
     - No additional source identities.
     - No missing source identities.
     - No changes to existing warehouse keys.
===============================================================================
*/

SET NOCOUNT ON;

IF OBJECT_ID('tempdb..#BaselineWarehouseKeys') IS NULL
    THROW 51201, 'Baseline snapshot is unavailable.', 1;

IF
(
    SELECT COUNT_BIG(*)
    FROM #BaselineWarehouseKeys
) <> 36035
    THROW 51202, 'Baseline population is incomplete.', 1;


DROP TABLE IF EXISTS #CurrentWarehouseKeys;

CREATE TABLE #CurrentWarehouseKeys
(
    TableName SYSNAME NOT NULL,
    SourceIdentity BIGINT NOT NULL,
    WarehouseKey BIGINT NOT NULL,

    PRIMARY KEY (TableName, SourceIdentity)
);


/*
-------------------------------------------------------------------------------
 Capture post-execution warehouse key mappings.
-------------------------------------------------------------------------------
*/

INSERT INTO #CurrentWarehouseKeys
(
    TableName,
    SourceIdentity,
    WarehouseKey
)

SELECT
    'DimReportingYear',
    ReportingYear,
    ReportingYearKey
FROM dw.DimReportingYear

UNION ALL

SELECT
    'DimHealthCenter',
    RawRecordID,
    HealthCenterKey
FROM dw.DimHealthCenter

UNION ALL

SELECT
    'DimServiceSite',
    RawRecordID,
    ServiceSiteKey
FROM dw.DimServiceSite

UNION ALL

SELECT
    'FactHealthCenterAnnual',
    RawRecordID,
    HealthCenterAnnualKey
FROM dw.FactHealthCenterAnnual

UNION ALL

SELECT
    'FactSiteOperations',
    RawRecordID,
    SiteOperationsKey
FROM dw.FactSiteOperations;


/*
-------------------------------------------------------------------------------
 Compare baseline and current warehouse key mappings.
-------------------------------------------------------------------------------
*/

DROP TABLE IF EXISTS #WarehouseKeyComparison;

SELECT
    COALESCE(b.TableName, c.TableName) AS TableName,

    COALESCE(b.SourceIdentity, c.SourceIdentity)
        AS SourceIdentity,

    b.WarehouseKey AS BaselineWarehouseKey,
    c.WarehouseKey AS CurrentWarehouseKey,

    CASE
        WHEN b.SourceIdentity IS NULL
            THEN 'ADDED'

        WHEN c.SourceIdentity IS NULL
            THEN 'MISSING'

        WHEN b.WarehouseKey <> c.WarehouseKey
            THEN 'KEY_CHANGED'

        ELSE 'UNCHANGED'

    END AS ComparisonStatus

INTO #WarehouseKeyComparison

FROM #BaselineWarehouseKeys AS b

FULL OUTER JOIN #CurrentWarehouseKeys AS c
    ON c.TableName = b.TableName
   AND c.SourceIdentity = b.SourceIdentity;


/*
-------------------------------------------------------------------------------
 Result 1 - Table-level reconciliation.
-------------------------------------------------------------------------------
*/

SELECT
    TableName,

    COUNT_BIG(BaselineWarehouseKey)
        AS BaselineRecords,

    COUNT_BIG(CurrentWarehouseKey)
        AS CurrentRecords,

    SUM(CASE
        WHEN ComparisonStatus = 'UNCHANGED'
        THEN 1 ELSE 0
    END) AS UnchangedKeys,

    SUM(CASE
        WHEN ComparisonStatus = 'ADDED'
        THEN 1 ELSE 0
    END) AS AddedRecords,

    SUM(CASE
        WHEN ComparisonStatus = 'MISSING'
        THEN 1 ELSE 0
    END) AS MissingRecords,

    SUM(CASE
        WHEN ComparisonStatus = 'KEY_CHANGED'
        THEN 1 ELSE 0
    END) AS ChangedKeys,

    CASE
        WHEN SUM(CASE
            WHEN ComparisonStatus <> 'UNCHANGED'
            THEN 1 ELSE 0
        END) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus

FROM #WarehouseKeyComparison

GROUP BY TableName
ORDER BY TableName;


/*
-------------------------------------------------------------------------------
 Result 2 - Overall key stability acceptance.
-------------------------------------------------------------------------------
*/

SELECT
    'DW-QA-038' AS ValidationID,

    'Existing surrogate key stability'
        AS ValidationName,

    COUNT_BIG(BaselineWarehouseKey)
        AS BaselineRecords,

    COUNT_BIG(CurrentWarehouseKey)
        AS CurrentRecords,

    SUM(CASE
        WHEN ComparisonStatus = 'UNCHANGED'
        THEN 1 ELSE 0
    END) AS UnchangedKeys,

    0 AS ExpectedExceptions,

    SUM(CASE
        WHEN ComparisonStatus <> 'UNCHANGED'
        THEN 1 ELSE 0
    END) AS ActualExceptions,

    CASE
        WHEN SUM(CASE
            WHEN ComparisonStatus <> 'UNCHANGED'
            THEN 1 ELSE 0
        END) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus

FROM #WarehouseKeyComparison;


/*
-------------------------------------------------------------------------------
 Result 3 - Exception details.

 Expected: zero rows.
-------------------------------------------------------------------------------
*/

SELECT
    TableName,
    SourceIdentity,
    BaselineWarehouseKey,
    CurrentWarehouseKey,
    ComparisonStatus

FROM #WarehouseKeyComparison

WHERE ComparisonStatus <> 'UNCHANGED'

ORDER BY
    TableName,
    SourceIdentity;

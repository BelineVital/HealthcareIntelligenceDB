/*
===============================================================================
Project: Healthcare Intelligence Platform
Script: 015_ValidateAnalyticalReportingViews.sql
Phase: 05 - Analytical Reporting Layer
Author: Beline Vital
Created: 2026-12-12
Version: 1.0

Purpose:
    Validate the physical implementation, analytical grains,
    business metrics and reporting integrity of the foundational
    analytical reporting layer.

Design Reference:
    013_AnalyticalReportingLayerDesign.md

Implementation Reference:
    014_CreateAnalyticalReportingViews.sql

Validation Scope:
    RPT-001 - Health Center Annual
    RPT-002 - Site Operations
    RPT-003 - Health Center Operations Summary
    RPT-004 - Reporting Year Summary

Validation Standards:
    - Reconcile reporting outputs to independent warehouse results.
    - Verify approved reporting contracts.
    - Preserve analytical grain.
    - Validate missing and not-applicable conditions.
    - Verify calculation accuracy and precision.
    - Do not modify authoritative warehouse records.

Baseline Reporting Year:
    2025

Execution:
    Execute validation sections sequentially within the same
    SSMS session to preserve temporary validation results.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

SET NOCOUNT ON;

/*=============================================================================
SECTION A0 - INITIALIZE VALIDATION RESULTS
=============================================================================*/

DROP TABLE IF EXISTS #ReportingQAResults;

CREATE TABLE #ReportingQAResults
(
    CheckID         varchar(20)     NOT NULL PRIMARY KEY,
    CheckCategory   varchar(100)    NOT NULL,
    CheckDescription nvarchar(250)  NOT NULL,
    ExpectedValue   decimal(28,8)   NOT NULL,
    ActualValue     decimal(28,8)   NOT NULL,

    ValidationResult AS
    (
        CASE
            WHEN ExpectedValue = ActualValue
                THEN 'PASS'
            ELSE 'FAIL'
        END
    )
);

/*=============================================================================
SECTION A1 - PHYSICAL DEPLOYMENT
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-001',
    'Physical Deployment',
    'Reporting schema exists',
    1,
    CASE
        WHEN SCHEMA_ID(N'rpt') IS NOT NULL THEN 1
        ELSE 0
    END

UNION ALL

SELECT
    'RPT-QA-002',
    'Physical Deployment',
    'Foundational reporting views deployed',
    4,
    COUNT_BIG(*)
FROM sys.views
WHERE schema_id = SCHEMA_ID(N'rpt')
    AND name IN
    (
        'vw_HealthCenterAnnual',
        'vw_SiteOperations',
        'vw_HealthCenterOperationsSummary',
        'vw_ReportingYearSummary'
    )

UNION ALL

SELECT
    'RPT-QA-003',
    'Contract Compliance',
    'RPT-001 physical field count',
    17,
    COUNT_BIG(*)
FROM sys.columns
WHERE object_id =
    OBJECT_ID(N'rpt.vw_HealthCenterAnnual')

UNION ALL

SELECT
    'RPT-QA-004',
    'Contract Compliance',
    'RPT-002 physical field count',
    25,
    COUNT_BIG(*)
FROM sys.columns
WHERE object_id =
    OBJECT_ID(N'rpt.vw_SiteOperations')

UNION ALL

SELECT
    'RPT-QA-005',
    'Contract Compliance',
    'RPT-003 physical field count',
    29,
    COUNT_BIG(*)
FROM sys.columns
WHERE object_id =
    OBJECT_ID(N'rpt.vw_HealthCenterOperationsSummary')

UNION ALL

SELECT
    'RPT-QA-006',
    'Contract Compliance',
    'RPT-004 physical field count',
    15,
    COUNT_BIG(*)
FROM sys.columns
WHERE object_id =
    OBJECT_ID(N'rpt.vw_ReportingYearSummary');

/*=============================================================================
SECTION A2 - REPORTING RECORD COUNTS
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-007',
    'Record Reconciliation',
    'RPT-001 reconciles to annual organization fact',
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactHealthCenterAnnual
    ),
    (
        SELECT COUNT_BIG(*)
        FROM rpt.vw_HealthCenterAnnual
    )

UNION ALL

SELECT
    'RPT-QA-008',
    'Record Reconciliation',
    'RPT-002 reconciles to site operations fact',
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactSiteOperations
    ),
    (
        SELECT COUNT_BIG(*)
        FROM rpt.vw_SiteOperations
    )

UNION ALL

SELECT
    'RPT-QA-009',
    'Record Reconciliation',
    'RPT-003 preserves annual organization records',
    (
        SELECT COUNT_BIG(*)
        FROM dw.FactHealthCenterAnnual
    ),
    (
        SELECT COUNT_BIG(*)
        FROM rpt.vw_HealthCenterOperationsSummary
    )

UNION ALL

SELECT
    'RPT-QA-010',
    'Record Reconciliation',
    'RPT-004 preserves represented reporting years',
    (
        SELECT COUNT(DISTINCT ReportingYearKey)
        FROM dw.FactHealthCenterAnnual
    ),
    (
        SELECT COUNT_BIG(*)
        FROM rpt.vw_ReportingYearSummary
    );

/*=============================================================================
SECTION A3 - REPORTING GRAIN INTEGRITY
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-011',
    'Grain Integrity',
    'RPT-001 duplicate organization/year groups',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        HealthCenterKey,
        ReportingYearKey
    FROM rpt.vw_HealthCenterAnnual
    GROUP BY
        HealthCenterKey,
        ReportingYearKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateOrganizations

UNION ALL

SELECT
    'RPT-QA-012',
    'Grain Integrity',
    'RPT-002 duplicate site operations records',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT SiteOperationsKey
    FROM rpt.vw_SiteOperations
    GROUP BY SiteOperationsKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateSites

UNION ALL

SELECT
    'RPT-QA-013',
    'Grain Integrity',
    'RPT-003 duplicate organization/year groups',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        HealthCenterKey,
        ReportingYearKey
    FROM rpt.vw_HealthCenterOperationsSummary
    GROUP BY
        HealthCenterKey,
        ReportingYearKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateOrganizationSummaries

UNION ALL

SELECT
    'RPT-QA-014',
    'Grain Integrity',
    'RPT-004 duplicate reporting year groups',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT ReportingYearKey
    FROM rpt.vw_ReportingYearSummary
    GROUP BY ReportingYearKey
    HAVING COUNT_BIG(*) > 1
) AS DuplicateAnnualSummaries;

/*=============================================================================
SECTION A4 - VALIDATION RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult
FROM #ReportingQAResults
ORDER BY CheckID;

SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION B1A - RPT-001 ORGANIZATION DETAIL RECONCILIATION

Purpose:
    Validate organization record coverage, descriptive attributes,
    reporting relationships, funding indicators and additive measures.

Expected Exceptions:
    Zero for all checks.
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-015',
    'Detail Reconciliation',
    'Warehouse organizations missing from RPT-001',
    0,
    COUNT_BIG(*)
FROM dw.FactHealthCenterAnnual AS f
WHERE NOT EXISTS
(
    SELECT 1
    FROM rpt.vw_HealthCenterAnnual AS r
    WHERE r.HealthCenterKey = f.HealthCenterKey
        AND r.ReportingYearKey = f.ReportingYearKey
)

UNION ALL

SELECT
    'RPT-QA-016',
    'Detail Reconciliation',
    'Unexpected organizations in RPT-001',
    0,
    COUNT_BIG(*)
FROM rpt.vw_HealthCenterAnnual AS r
WHERE NOT EXISTS
(
    SELECT 1
    FROM dw.FactHealthCenterAnnual AS f
    WHERE f.HealthCenterKey = r.HealthCenterKey
        AND f.ReportingYearKey = r.ReportingYearKey
)

UNION ALL

SELECT
    'RPT-QA-017',
    'Attribute Accuracy',
    'Organization descriptive attribute mismatches',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        HealthCenterKey,
        ReportingYear,
        BHCMISID,
        GrantNumber,
        HealthCenterName,
        HealthCenterStreetAddress,
        HealthCenterOtherAddress,
        HealthCenterCity,
        HealthCenterState,
        HealthCenterZIPCode,
        UrbanRuralFlag
    FROM dw.DimHealthCenter

    EXCEPT

    SELECT
        HealthCenterKey,
        ReportingYear,
        BHCMISID,
        GrantNumber,
        HealthCenterName,
        HealthCenterStreetAddress,
        HealthCenterOtherAddress,
        HealthCenterCity,
        HealthCenterState,
        HealthCenterZIPCode,
        UrbanRuralFlag
    FROM rpt.vw_HealthCenterAnnual
) AS AttributeExceptions

UNION ALL

SELECT
    'RPT-QA-018',
    'Measure Accuracy',
    'Organization measure and funding mismatches',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        HealthCenterKey,
        ReportingYearKey,
        HealthCenterCount,
        FundingCHC,
        FundingMSAW,
        FundingHP,
        FundingRPH
    FROM dw.FactHealthCenterAnnual

    EXCEPT

    SELECT
        HealthCenterKey,
        ReportingYearKey,
        HealthCenterCount,
        FundingCHC,
        FundingMSAW,
        FundingHP,
        FundingRPH
    FROM rpt.vw_HealthCenterAnnual
) AS MeasureExceptions;
/*=============================================================================
SECTION B1B - RPT-002 SITE OPERATIONS RECONCILIATION

Purpose:
    Validate retained site record coverage, descriptive attributes,
    organizational relationships and operational measures.

Expected Exceptions:
    Zero for all checks.
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-019',
    'Detail Reconciliation',
    'Warehouse site records missing from RPT-002',
    0,
    COUNT_BIG(*)
FROM dw.FactSiteOperations AS f
WHERE NOT EXISTS
(
    SELECT 1
    FROM rpt.vw_SiteOperations AS r
    WHERE r.SiteOperationsKey = f.SiteOperationsKey
)

UNION ALL

SELECT
    'RPT-QA-020',
    'Detail Reconciliation',
    'Unexpected site records in RPT-002',
    0,
    COUNT_BIG(*)
FROM rpt.vw_SiteOperations AS r
WHERE NOT EXISTS
(
    SELECT 1
    FROM dw.FactSiteOperations AS f
    WHERE f.SiteOperationsKey = r.SiteOperationsKey
)

UNION ALL

SELECT
    'RPT-QA-021',
    'Attribute Accuracy',
    'Site descriptive attribute mismatches',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        f.SiteOperationsKey,
        s.ServiceSiteKey,
        s.ReportingYear,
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
        s.SiteZIPCode

    FROM dw.FactSiteOperations AS f

    INNER JOIN dw.DimServiceSite AS s
        ON f.ServiceSiteKey = s.ServiceSiteKey
        AND f.ReportingYearKey = s.ReportingYear

    EXCEPT

    SELECT
        SiteOperationsKey,
        ServiceSiteKey,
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
        SiteZIPCode

    FROM rpt.vw_SiteOperations
) AS AttributeExceptions

UNION ALL

SELECT
    'RPT-QA-022',
    'Measure Accuracy',
    'Site relationship and operational measure mismatches',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        f.SiteOperationsKey,
        f.ServiceSiteKey,
        f.HealthCenterKey,
        f.ReportingYearKey,
        y.ReportingYear,
        h.BHCMISID,
        h.HealthCenterName,
        f.SiteRecordCount,
        f.WeeklyOperatingHours,
        f.OperatingHoursReportedCount,
        f.OperatingHoursMissingCount,
        f.DataAsof,
        DATEPART(TZOFFSET, f.DataAsof) AS DataAsofOffset

    FROM dw.FactSiteOperations AS f

    INNER JOIN dw.DimHealthCenter AS h
        ON f.HealthCenterKey = h.HealthCenterKey
        AND f.ReportingYearKey = h.ReportingYear

    INNER JOIN dw.DimReportingYear AS y
        ON f.ReportingYearKey = y.ReportingYearKey

    EXCEPT

    SELECT
        SiteOperationsKey,
        ServiceSiteKey,
        HealthCenterKey,
        ReportingYearKey,
        ReportingYear,
        BHCMISID,
        HealthCenterName,
        SiteRecordCount,
        TotalWeeklyHoursOfOperation,
        ReportedHoursCount,
        MissingHoursCount,
        DataAsof,
        DATEPART(TZOFFSET, DataAsof) AS DataAsofOffset

    FROM rpt.vw_SiteOperations
) AS MeasureExceptions;

SELECT
    CheckID,
    ValidationResult
FROM #ReportingQAResults
ORDER BY CheckID;

/*=============================================================================
SECTION B2A - INDEPENDENT ORGANIZATION SUMMARY BASELINE

Purpose:
    Calculate expected organization-level operational measures
    directly from the dimensional warehouse.

Grain:
    One reporting organization per reporting year.

Note:
    This baseline does not depend on any rpt reporting views.
=============================================================================*/

DROP TABLE IF EXISTS #ExpectedOrganizationSummary;

SELECT
    f.HealthCenterKey,
    f.ReportingYearKey,
    y.ReportingYear,

    -- Organizational footprint
    COUNT_BIG(o.SiteOperationsKey)
        AS ReportedSiteCount,

    CAST(
        CASE
            WHEN COUNT_BIG(o.SiteOperationsKey) > 0
            THEN 1 ELSE 0
        END AS bit
    ) AS HasAssociatedSites,

    CAST(
        CASE
            WHEN COUNT_BIG(o.SiteOperationsKey) = 0
            THEN 1 ELSE 0
        END AS bit
    ) AS HasNoAssociatedSites,

    -- Geographic distribution
    COUNT(
        DISTINCT NULLIF(TRIM(s.SiteState), '')
    ) AS DistinctSiteStateCount,

    SUM(
        CAST(
            CASE
                WHEN o.SiteOperationsKey IS NOT NULL
                    AND NULLIF(TRIM(s.SiteState), '') IS NULL
                THEN 1 ELSE 0
            END AS bigint
        )
    ) AS MissingSiteStateCount,

    -- Operational availability
    SUM(o.WeeklyOperatingHours)
        AS TotalReportedWeeklyHours,

    COUNT_BIG(o.WeeklyOperatingHours)
        AS ReportedHoursCount,

    COUNT_BIG(o.SiteOperationsKey)
        - COUNT_BIG(o.WeeklyOperatingHours)
        AS MissingHoursCount

INTO #ExpectedOrganizationSummary

FROM dw.FactHealthCenterAnnual AS f

INNER JOIN dw.DimReportingYear AS y
    ON f.ReportingYearKey = y.ReportingYearKey

LEFT JOIN dw.FactSiteOperations AS o
    ON f.HealthCenterKey = o.HealthCenterKey
    AND f.ReportingYearKey = o.ReportingYearKey

LEFT JOIN dw.DimServiceSite AS s
    ON o.ServiceSiteKey = s.ServiceSiteKey
    AND o.ReportingYearKey = s.ReportingYear

GROUP BY
    f.HealthCenterKey,
    f.ReportingYearKey,
    y.ReportingYear;

/*=============================================================================
SECTION B2B - ORGANIZATION SUMMARY RECORD COVERAGE
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-023',
    'Summary Reconciliation',
    'Missing organization summary records',
    0,
    COUNT_BIG(*)
FROM #ExpectedOrganizationSummary AS e
WHERE NOT EXISTS
(
    SELECT 1
    FROM rpt.vw_HealthCenterOperationsSummary AS r
    WHERE r.HealthCenterKey = e.HealthCenterKey
        AND r.ReportingYearKey = e.ReportingYearKey
)

UNION ALL

SELECT
    'RPT-QA-024',
    'Summary Reconciliation',
    'Unexpected organization summary records',
    0,
    COUNT_BIG(*)
FROM rpt.vw_HealthCenterOperationsSummary AS r
WHERE NOT EXISTS
(
    SELECT 1
    FROM #ExpectedOrganizationSummary AS e
    WHERE e.HealthCenterKey = r.HealthCenterKey
        AND e.ReportingYearKey = r.ReportingYearKey
)

UNION ALL

SELECT
    'RPT-QA-025',
    'Attribute Accuracy',
    'Organization summary attribute and funding mismatches',
    0,
    COUNT_BIG(*)
FROM
(
    SELECT
        f.HealthCenterKey,
        f.ReportingYearKey,
        y.ReportingYear,
        h.BHCMISID,
        h.GrantNumber,
        h.HealthCenterName,
        h.HealthCenterStreetAddress,
        h.HealthCenterOtherAddress,
        h.HealthCenterCity,
        h.HealthCenterState,
        h.HealthCenterZIPCode,
        h.UrbanRuralFlag,
        f.FundingCHC,
        f.FundingMSAW,
        f.FundingHP,
        f.FundingRPH,
        f.HealthCenterCount

    FROM dw.FactHealthCenterAnnual AS f

    INNER JOIN dw.DimHealthCenter AS h
        ON f.HealthCenterKey = h.HealthCenterKey
        AND f.ReportingYearKey = h.ReportingYear

    INNER JOIN dw.DimReportingYear AS y
        ON f.ReportingYearKey = y.ReportingYearKey

    EXCEPT

    SELECT
        HealthCenterKey,
        ReportingYearKey,
        ReportingYear,
        BHCMISID,
        GrantNumber,
        HealthCenterName,
        HealthCenterStreetAddress,
        HealthCenterOtherAddress,
        HealthCenterCity,
        HealthCenterState,
        HealthCenterZIPCode,
        UrbanRuralFlag,
        FundingCHC,
        FundingMSAW,
        FundingHP,
        FundingRPH,
        HealthCenterCount

    FROM rpt.vw_HealthCenterOperationsSummary
) AS AttributeExceptions;

/*=============================================================================
SECTION B2C - ORGANIZATION SUMMARY MEASURE ACCURACY
=============================================================================*/

;WITH ExpectedIndicators AS
(
    SELECT
        e.*,

        CAST(
            CASE
                WHEN ReportedSiteCount = 0
                    THEN NULL

                WHEN DistinctSiteStateCount >= 2
                    THEN 1

                WHEN MissingSiteStateCount > 0
                    THEN NULL

                WHEN DistinctSiteStateCount = 1
                    THEN 0

                ELSE NULL
            END AS bit
        ) AS IsMultiStateOrganization,

        CAST(
            CASE
                WHEN MissingHoursCount > 0
                THEN 1 ELSE 0
            END AS bit
        ) AS HasMissingOperatingHours

    FROM #ExpectedOrganizationSummary AS e
),
Comparison AS
(
    SELECT
        e.HealthCenterKey,
        e.ReportingYearKey,

        CASE WHEN EXISTS
        (
            SELECT e.ReportedSiteCount
            EXCEPT
            SELECT r.ReportedSiteCount
        ) THEN 1 ELSE 0 END
            AS SiteCountMismatch,

        CASE WHEN EXISTS
        (
            SELECT
                e.HasAssociatedSites,
                e.HasNoAssociatedSites
            EXCEPT
            SELECT
                r.HasAssociatedSites,
                r.HasNoAssociatedSites
        ) THEN 1 ELSE 0 END
            AS SiteAssociationMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.DistinctSiteStateCount
            EXCEPT
            SELECT r.DistinctSiteStateCount
        ) THEN 1 ELSE 0 END
            AS DistinctStateMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.MissingSiteStateCount
            EXCEPT
            SELECT r.MissingSiteStateCount
        ) THEN 1 ELSE 0 END
            AS MissingStateMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.IsMultiStateOrganization
            EXCEPT
            SELECT r.IsMultiStateOrganization
        ) THEN 1 ELSE 0 END
            AS MultiStateMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.TotalReportedWeeklyHours
            EXCEPT
            SELECT r.TotalReportedWeeklyHours
        ) THEN 1 ELSE 0 END
            AS TotalHoursMismatch,

        CASE WHEN EXISTS
        (
            SELECT
                e.ReportedHoursCount,
                e.MissingHoursCount
            EXCEPT
            SELECT
                r.ReportedHoursCount,
                r.MissingHoursCount
        ) THEN 1 ELSE 0 END
            AS HoursCountMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.HasMissingOperatingHours
            EXCEPT
            SELECT r.HasMissingOperatingHours
        ) THEN 1 ELSE 0 END
            AS MissingHoursIndicatorMismatch

    FROM ExpectedIndicators AS e

    INNER JOIN rpt.vw_HealthCenterOperationsSummary AS r
        ON e.HealthCenterKey = r.HealthCenterKey
        AND e.ReportingYearKey = r.ReportingYearKey
)

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    v.CheckID,
    'Summary Measure Accuracy',
    v.CheckDescription,
    0,
    SUM(CAST(v.IsMismatch AS bigint))

FROM Comparison AS c

CROSS APPLY
(
    VALUES
    (
        'RPT-QA-026',
        'Reported site count mismatches',
        c.SiteCountMismatch
    ),
    (
        'RPT-QA-027',
        'Site association indicator mismatches',
        c.SiteAssociationMismatch
    ),
    (
        'RPT-QA-028',
        'Distinct site state count mismatches',
        c.DistinctStateMismatch
    ),
    (
        'RPT-QA-029',
        'Missing site state count mismatches',
        c.MissingStateMismatch
    ),
    (
        'RPT-QA-030',
        'Multi-state classification mismatches',
        c.MultiStateMismatch
    ),
    (
        'RPT-QA-031',
        'Total reported weekly hours mismatches',
        c.TotalHoursMismatch
    ),
    (
        'RPT-QA-032',
        'Operating hours count mismatches',
        c.HoursCountMismatch
    ),
    (
        'RPT-QA-033',
        'Missing operating hours indicator mismatches',
        c.MissingHoursIndicatorMismatch
    )
) AS v
(
    CheckID,
    CheckDescription,
    IsMismatch
)

GROUP BY
    v.CheckID,
    v.CheckDescription;

/*=============================================================================
SECTION B2D - CUMULATIVE VALIDATION RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult
FROM #ReportingQAResults
ORDER BY CheckID;

SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION B3A - INDEPENDENT ANNUAL REPORTING BASELINE

Purpose:
    Independently calculate annual organization, funding,
    site footprint and operational measures directly from
    the dimensional warehouse.

Grain:
    One record per reporting year.

Business Rules:
    - Aggregate organization and site processes independently.
    - Preserve overlapping funding classifications.
    - Count reported operating hours using non-NULL observations.
    - Preserve missing operating hours.
    - Avoid fact-to-fact fanout.
=============================================================================*/

DROP TABLE IF EXISTS #ExpectedAnnualSummary;

;WITH OrganizationAggregation AS
(
    SELECT
        f.ReportingYearKey,

        COUNT_BIG(*)
            AS ReportingOrganizationCount,

        SUM(CAST(f.FundingCHC AS bigint))
            AS CHCFundedOrganizationCount,

        SUM(CAST(f.FundingMSAW AS bigint))
            AS MSAWFundedOrganizationCount,

        SUM(CAST(f.FundingHP AS bigint))
            AS HPFundedOrganizationCount,

        SUM(CAST(f.FundingRPH AS bigint))
            AS RPHFundedOrganizationCount

    FROM dw.FactHealthCenterAnnual AS f

    GROUP BY
        f.ReportingYearKey
),
SiteAggregation AS
(
    SELECT
        ReportingYearKey,

        COUNT(DISTINCT HealthCenterKey)
            AS OrganizationsWithSitesCount,

        COUNT_BIG(*)
            AS ReportedSiteCount,

        SUM(WeeklyOperatingHours)
            AS TotalReportedWeeklyHours,

        COUNT_BIG(WeeklyOperatingHours)
            AS ReportedHoursCount,

        COUNT_BIG(*)
            - COUNT_BIG(WeeklyOperatingHours)
            AS MissingHoursCount

    FROM dw.FactSiteOperations

    GROUP BY
        ReportingYearKey
)

SELECT
    o.ReportingYearKey,
    y.ReportingYear,

    o.ReportingOrganizationCount,

    COALESCE(s.OrganizationsWithSitesCount, 0)
        AS OrganizationsWithSitesCount,

    o.ReportingOrganizationCount
        - COALESCE(s.OrganizationsWithSitesCount, 0)
        AS OrganizationsWithoutSitesCount,

    o.CHCFundedOrganizationCount,
    o.MSAWFundedOrganizationCount,
    o.HPFundedOrganizationCount,
    o.RPHFundedOrganizationCount,

    COALESCE(s.ReportedSiteCount, 0)
        AS ReportedSiteCount,

    s.TotalReportedWeeklyHours,

    COALESCE(s.ReportedHoursCount, 0)
        AS ReportedHoursCount,

    COALESCE(s.MissingHoursCount, 0)
        AS MissingHoursCount

INTO #ExpectedAnnualSummary

FROM OrganizationAggregation AS o

INNER JOIN dw.DimReportingYear AS y
    ON o.ReportingYearKey = y.ReportingYearKey

LEFT JOIN SiteAggregation AS s
    ON o.ReportingYearKey = s.ReportingYearKey;

/*=============================================================================
SECTION B3B - ANNUAL SUMMARY RECORD COVERAGE
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-034',
    'Annual Reconciliation',
    'Missing annual summary records',
    0,
    COUNT_BIG(*)

FROM #ExpectedAnnualSummary AS e

WHERE NOT EXISTS
(
    SELECT 1
    FROM rpt.vw_ReportingYearSummary AS r
    WHERE r.ReportingYearKey = e.ReportingYearKey
)

UNION ALL

SELECT
    'RPT-QA-035',
    'Annual Reconciliation',
    'Unexpected annual summary records',
    0,
    COUNT_BIG(*)

FROM rpt.vw_ReportingYearSummary AS r

WHERE NOT EXISTS
(
    SELECT 1
    FROM #ExpectedAnnualSummary AS e
    WHERE e.ReportingYearKey = r.ReportingYearKey
);

/*=============================================================================
SECTION B3C - ANNUAL SUMMARY MEASURE ACCURACY
=============================================================================*/

;WITH Comparison AS
(
    SELECT
        e.ReportingYearKey,

        CASE WHEN EXISTS
        (
            SELECT e.ReportingOrganizationCount
            EXCEPT
            SELECT r.ReportingOrganizationCount
        ) THEN 1 ELSE 0 END
            AS OrganizationCountMismatch,

        CASE WHEN EXISTS
        (
            SELECT
                e.OrganizationsWithSitesCount,
                e.OrganizationsWithoutSitesCount
            EXCEPT
            SELECT
                r.OrganizationsWithSitesCount,
                r.OrganizationsWithoutSitesCount
        ) THEN 1 ELSE 0 END
            AS SiteAssociationMismatch,

        CASE WHEN EXISTS
        (
            SELECT
                e.CHCFundedOrganizationCount,
                e.MSAWFundedOrganizationCount,
                e.HPFundedOrganizationCount,
                e.RPHFundedOrganizationCount
            EXCEPT
            SELECT
                r.CHCFundedOrganizationCount,
                r.MSAWFundedOrganizationCount,
                r.HPFundedOrganizationCount,
                r.RPHFundedOrganizationCount
        ) THEN 1 ELSE 0 END
            AS FundingMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.ReportedSiteCount
            EXCEPT
            SELECT r.ReportedSiteCount
        ) THEN 1 ELSE 0 END
            AS SiteCountMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.TotalReportedWeeklyHours
            EXCEPT
            SELECT r.TotalReportedWeeklyHours
        ) THEN 1 ELSE 0 END
            AS TotalHoursMismatch,

        CASE WHEN EXISTS
        (
            SELECT
                e.ReportedHoursCount,
                e.MissingHoursCount
            EXCEPT
            SELECT
                r.ReportedHoursCount,
                r.MissingHoursCount
        ) THEN 1 ELSE 0 END
            AS HoursCountMismatch,

        CASE WHEN EXISTS
        (
            SELECT e.ReportingYear
            EXCEPT
            SELECT r.ReportingYear
        ) THEN 1 ELSE 0 END
            AS ReportingYearMismatch

    FROM #ExpectedAnnualSummary AS e

    INNER JOIN rpt.vw_ReportingYearSummary AS r
        ON e.ReportingYearKey = r.ReportingYearKey
)

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    v.CheckID,
    'Annual Measure Accuracy',
    v.CheckDescription,
    0,
    SUM(CAST(v.IsMismatch AS bigint))

FROM Comparison AS c

CROSS APPLY
(
    VALUES
    (
        'RPT-QA-036',
        'Annual organization count mismatches',
        c.OrganizationCountMismatch
    ),
    (
        'RPT-QA-037',
        'Annual site association count mismatches',
        c.SiteAssociationMismatch
    ),
    (
        'RPT-QA-038',
        'Annual funding classification mismatches',
        c.FundingMismatch
    ),
    (
        'RPT-QA-039',
        'Annual reported site count mismatches',
        c.SiteCountMismatch
    ),
    (
        'RPT-QA-040',
        'Annual total operating hours mismatches',
        c.TotalHoursMismatch
    ),
    (
        'RPT-QA-041',
        'Annual operating hours count mismatches',
        c.HoursCountMismatch
    ),
    (
        'RPT-QA-042',
        'Annual reporting year attribute mismatches',
        c.ReportingYearMismatch
    )
) AS v
(
    CheckID,
    CheckDescription,
    IsMismatch
)

GROUP BY
    v.CheckID,
    v.CheckDescription;

/*=============================================================================
SECTION B3D - CUMULATIVE VALIDATION RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult

FROM #ReportingQAResults

ORDER BY CheckID;

SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION C1A - OBSERVED ORGANIZATION REPORTING CONDITIONS

Purpose:
    Validate missing, zero-value and not-applicable reporting
    conditions represented in the current reporting dataset.

Design Reference:
    ADR-020 - Explicit missing and zero-value handling

Baseline Reporting Year:
    2025
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-043',
    'Missing Data Handling',
    'Organizations without associated sites',
    4,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE ReportingYear = 2025
    AND ReportedSiteCount = 0

UNION ALL

SELECT
    'RPT-QA-044',
    'Not Applicable Handling',
    'Incorrect no-site reporting conditions',
    0,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE ReportedSiteCount = 0
    AND EXISTS
    (
        SELECT
            HasAssociatedSites,
            HasNoAssociatedSites,
            DistinctSiteStateCount,
            MissingSiteStateCount,
            IsMultiStateOrganization,
            TotalReportedWeeklyHours,
            AverageReportedWeeklyHours,
            ReportedHoursCount,
            MissingHoursCount,
            HoursReportingCompletenessPct,
            HasMissingOperatingHours

        EXCEPT

        SELECT
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            NULL,
            0,
            0,
            NULL,
            0
    )

UNION ALL

SELECT
    'RPT-QA-045',
    'Missing Data Handling',
    'Organizations with missing operating hours',
    3,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE ReportingYear = 2025
    AND HasMissingOperatingHours = 1

UNION ALL

SELECT
    'RPT-QA-046',
    'Missing Data Handling',
    'Incorrect missing-hours indicators',
    0,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE EXISTS
(
    SELECT HasMissingOperatingHours

    EXCEPT

    SELECT
        CASE
            WHEN MissingHoursCount > 0
                THEN 1
            ELSE 0
        END
)

UNION ALL

SELECT
    'RPT-QA-047',
    'Missing Data Handling',
    'Site operating hours indicator inconsistencies',
    0,
    COUNT_BIG(*)

FROM rpt.vw_SiteOperations

WHERE EXISTS
(
    SELECT
        ReportedHoursCount,
        MissingHoursCount

    EXCEPT

    SELECT
        CASE
            WHEN TotalWeeklyHoursOfOperation IS NOT NULL
                THEN 1
            ELSE 0
        END,

        CASE
            WHEN TotalWeeklyHoursOfOperation IS NULL
                THEN 1
            ELSE 0
        END
)

UNION ALL

SELECT
    'RPT-QA-048',
    'Measure Consistency',
    'Organization hours count inconsistencies',
    0,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE EXISTS
(
    SELECT ReportedSiteCount

    EXCEPT

    SELECT ReportedHoursCount + MissingHoursCount
);

/*=============================================================================
SECTION C1B - GEOGRAPHIC AND ZERO-VALUE CONDITIONS
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-049',
    'Geographic Classification',
    'Confirmed single-state organizations',
    1300,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE ReportingYear = 2025
    AND IsMultiStateOrganization = 0

UNION ALL

SELECT
    'RPT-QA-050',
    'Geographic Classification',
    'Confirmed multi-state organizations',
    52,
    COUNT_BIG(*)

FROM rpt.vw_HealthCenterOperationsSummary

WHERE ReportingYear = 2025
    AND IsMultiStateOrganization = 1

UNION ALL

SELECT
    'RPT-QA-051',
    'Zero Value Handling',
    'Incorrect zero-hours handling',
    0,
    COUNT_BIG(*)

FROM dw.FactSiteOperations AS f

INNER JOIN rpt.vw_SiteOperations AS r
    ON f.SiteOperationsKey = r.SiteOperationsKey

WHERE f.WeeklyOperatingHours = 0
    AND EXISTS
    (
        SELECT
            r.TotalWeeklyHoursOfOperation,
            r.ReportedHoursCount,
            r.MissingHoursCount

        EXCEPT

        SELECT
            0,
            1,
            0
    );

/*=============================================================================
SECTION C1C - OBSERVED EDGE-CASE COVERAGE

Purpose:
    Identify business-rule scenarios represented in the
    current warehouse and reporting dataset.

Note:
    These results determine controlled test coverage.
    They are not scored validation checks.
=============================================================================*/

SELECT
    ReportingYearKey,

    COUNT_BIG(*) AS TotalSiteRecords,

    COUNT_BIG(
        CASE
            WHEN WeeklyOperatingHours = 0
                THEN 1
        END
    ) AS ZeroHoursSiteRecords,

    COUNT_BIG(
        CASE
            WHEN WeeklyOperatingHours IS NULL
                THEN 1
        END
    ) AS MissingHoursSiteRecords

FROM dw.FactSiteOperations

GROUP BY ReportingYearKey;


SELECT
    ReportingYear,

    COUNT_BIG(
        CASE
            WHEN ReportedSiteCount = 0
                THEN 1
        END
    ) AS OrganizationsWithoutSites,

    COUNT_BIG(
        CASE
            WHEN ReportedSiteCount > 0
                AND ReportedHoursCount = 0
                THEN 1
        END
    ) AS OrganizationsWithAllHoursMissing,

    COUNT_BIG(
        CASE
            WHEN ReportedHoursCount > 0
                AND TotalReportedWeeklyHours = 0
                THEN 1
        END
    ) AS OrganizationsWithZeroTotalHours,

    COUNT_BIG(
        CASE
            WHEN MissingSiteStateCount > 0
                THEN 1
        END
    ) AS OrganizationsWithMissingGeography,

    COUNT_BIG(
        CASE
            WHEN ReportedSiteCount > 0
                AND IsMultiStateOrganization IS NULL
                THEN 1
        END
    ) AS OrganizationsWithUnknownGeographicClassification

FROM rpt.vw_HealthCenterOperationsSummary

GROUP BY ReportingYear;

/*=============================================================================
SECTION C1D - CUMULATIVE VALIDATION RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult

FROM #ReportingQAResults

ORDER BY CheckID;


SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION C2A - CONTROLLED BUSINESS-RULE TEST DATA

Purpose:
    Establish synthetic test scenarios for missing values,
    reported zero values and geographic classification.

Design Reference:
    ADR-020 - Explicit missing and zero-value handling

Scope:
    Temporary test data only.
    No permanent warehouse or reporting objects are modified.
=============================================================================*/

DROP TABLE IF EXISTS #ControlledOrganizations;
DROP TABLE IF EXISTS #ControlledSites;
DROP TABLE IF EXISTS #ControlledExpected;
DROP TABLE IF EXISTS #ControlledActual;

CREATE TABLE #ControlledOrganizations
(
    TestCaseID varchar(10) NOT NULL PRIMARY KEY,
    TestDescription varchar(150) NOT NULL
);

INSERT INTO #ControlledOrganizations
VALUES
    ('TC-01', 'No associated sites'),
    ('TC-02', 'All operating hours missing'),
    ('TC-03', 'Explicitly reported zero hours'),
    ('TC-04', 'Zero hours mixed with missing hours'),
    ('TC-05', 'Positive hours mixed with missing hours'),
    ('TC-06', 'One known state and one missing state'),
    ('TC-07', 'Two known states and one missing state'),
    ('TC-08', 'All geographic information missing'),
    ('TC-09', 'Multiple sites in the same state'),
    ('TC-10', 'Sites in two different states');


CREATE TABLE #ControlledSites
(
    TestSiteID int IDENTITY(1,1) PRIMARY KEY,
    TestCaseID varchar(10) NOT NULL,
    SiteState nvarchar(2) NULL,
    WeeklyOperatingHours decimal(7,2) NULL
);

INSERT INTO #ControlledSites
(
    TestCaseID,
    SiteState,
    WeeklyOperatingHours
)
VALUES
    ('TC-02', 'GA', NULL),
    ('TC-02', 'GA', NULL),

    ('TC-03', 'GA', 0),

    ('TC-04', 'GA', 0),
    ('TC-04', 'GA', NULL),

    ('TC-05', 'GA', 40),
    ('TC-05', 'GA', 20),
    ('TC-05', 'GA', NULL),

    ('TC-06', 'GA', 40),
    ('TC-06', NULL, 40),

    ('TC-07', 'GA', 40),
    ('TC-07', 'AL', 40),
    ('TC-07', NULL, 40),

    ('TC-08', NULL, 40),
    ('TC-08', NULL, 40),

    ('TC-09', 'GA', 40),
    ('TC-09', 'GA', 40),

    ('TC-10', 'GA', 40),
    ('TC-10', 'AL', 40);

/*=============================================================================
SECTION C2B - CONTROLLED EXPECTED OUTCOMES

Purpose:
    Establish independently specified expected results
    for each controlled business-rule scenario.
=============================================================================*/

CREATE TABLE #ControlledExpected
(
    TestCaseID varchar(10) PRIMARY KEY,
    ReportedSiteCount bigint NOT NULL,
    DistinctSiteStateCount int NOT NULL,
    MissingSiteStateCount bigint NOT NULL,
    IsMultiStateOrganization bit NULL,
    TotalReportedWeeklyHours decimal(19,2) NULL,
    AverageReportedWeeklyHours decimal(19,6) NULL,
    ReportedHoursCount bigint NOT NULL,
    MissingHoursCount bigint NOT NULL,
    HoursReportingCompletenessPct decimal(9,6) NULL,
    HasMissingOperatingHours bit NOT NULL
);

INSERT INTO #ControlledExpected
VALUES
-- ID, Sites, States, Missing States, Multi-State,
-- Total Hours, Average Hours, Reported, Missing,
-- Completeness, Missing Hours Flag

('TC-01', 0, 0, 0, NULL,
 NULL, NULL, 0, 0, NULL, 0),

('TC-02', 2, 1, 0, 0,
 NULL, NULL, 0, 2, 0, 1),

('TC-03', 1, 1, 0, 0,
 0, 0, 1, 0, 100, 0),

('TC-04', 2, 1, 0, 0,
 0, 0, 1, 1, 50, 1),

('TC-05', 3, 1, 0, 0,
 60, 30, 2, 1, 66.666667, 1),

('TC-06', 2, 1, 1, NULL,
 80, 40, 2, 0, 100, 0),

('TC-07', 3, 2, 1, 1,
 120, 40, 3, 0, 100, 0),

('TC-08', 2, 0, 2, NULL,
 80, 40, 2, 0, 100, 0),

('TC-09', 2, 1, 0, 0,
 80, 40, 2, 0, 100, 0),

('TC-10', 2, 2, 0, 1,
 80, 40, 2, 0, 100, 0);

 /*=============================================================================
SECTION C2C - CONTROLLED BUSINESS-RULE EVALUATION

Purpose:
    Evaluate the approved aggregation and classification
    rules against controlled test scenarios.
=============================================================================*/

;WITH SiteAggregation AS
(
    SELECT
        TestCaseID,

        COUNT_BIG(*) AS ReportedSiteCount,

        COUNT(
            DISTINCT NULLIF(TRIM(SiteState), '')
        ) AS DistinctSiteStateCount,

        SUM(
            CAST(
                CASE
                    WHEN NULLIF(TRIM(SiteState), '') IS NULL
                    THEN 1 ELSE 0
                END AS bigint
            )
        ) AS MissingSiteStateCount,

        SUM(WeeklyOperatingHours)
            AS TotalReportedWeeklyHours,

        COUNT_BIG(WeeklyOperatingHours)
            AS ReportedHoursCount,

        COUNT_BIG(*) - COUNT_BIG(WeeklyOperatingHours)
            AS MissingHoursCount

    FROM #ControlledSites

    GROUP BY TestCaseID
),
OrganizationAggregation AS
(
    SELECT
        o.TestCaseID,

        COALESCE(s.ReportedSiteCount, 0)
            AS ReportedSiteCount,

        COALESCE(s.DistinctSiteStateCount, 0)
            AS DistinctSiteStateCount,

        COALESCE(s.MissingSiteStateCount, 0)
            AS MissingSiteStateCount,

        s.TotalReportedWeeklyHours,

        COALESCE(s.ReportedHoursCount, 0)
            AS ReportedHoursCount,

        COALESCE(s.MissingHoursCount, 0)
            AS MissingHoursCount

    FROM #ControlledOrganizations AS o

    LEFT JOIN SiteAggregation AS s
        ON o.TestCaseID = s.TestCaseID
)

SELECT
    TestCaseID,
    ReportedSiteCount,
    DistinctSiteStateCount,
    MissingSiteStateCount,

    CAST(
        CASE
            WHEN ReportedSiteCount = 0
                THEN NULL

            WHEN DistinctSiteStateCount >= 2
                THEN 1

            WHEN MissingSiteStateCount > 0
                THEN NULL

            WHEN DistinctSiteStateCount = 1
                THEN 0

            ELSE NULL
        END AS bit
    ) AS IsMultiStateOrganization,

    TotalReportedWeeklyHours,

    CAST(
        CAST(TotalReportedWeeklyHours AS decimal(28,8))
        / NULLIF(ReportedHoursCount, 0)
        AS decimal(19,6)
    ) AS AverageReportedWeeklyHours,

    ReportedHoursCount,
    MissingHoursCount,

    CAST(
        CAST(ReportedHoursCount AS decimal(28,8))
        * 100
        / NULLIF(ReportedSiteCount, 0)
        AS decimal(9,6)
    ) AS HoursReportingCompletenessPct,

    CAST(
        CASE
            WHEN MissingHoursCount > 0
                THEN 1
            ELSE 0
        END AS bit
    ) AS HasMissingOperatingHours

INTO #ControlledActual

FROM OrganizationAggregation;

/*=============================================================================
SECTION C2D - CONTROLLED SCENARIO VALIDATION

Expected Exceptions:
    Zero per scenario.
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    CONCAT(
        'RPT-QA-',
        RIGHT(
            '000' + CAST(
                51 + CAST(RIGHT(e.TestCaseID, 2) AS int)
                AS varchar(3)
            ),
            3
        )
    ) AS CheckID,

    'Controlled Business Rules',

    CONCAT(
        e.TestCaseID,
        ' - ',
        o.TestDescription
    ),

    0,

    CASE
        WHEN a.TestCaseID IS NULL THEN 1

        WHEN EXISTS
        (
            SELECT
                e.ReportedSiteCount,
                e.DistinctSiteStateCount,
                e.MissingSiteStateCount,
                e.IsMultiStateOrganization,
                e.TotalReportedWeeklyHours,
                e.AverageReportedWeeklyHours,
                e.ReportedHoursCount,
                e.MissingHoursCount,
                e.HoursReportingCompletenessPct,
                e.HasMissingOperatingHours

            EXCEPT

            SELECT
                a.ReportedSiteCount,
                a.DistinctSiteStateCount,
                a.MissingSiteStateCount,
                a.IsMultiStateOrganization,
                a.TotalReportedWeeklyHours,
                a.AverageReportedWeeklyHours,
                a.ReportedHoursCount,
                a.MissingHoursCount,
                a.HoursReportingCompletenessPct,
                a.HasMissingOperatingHours
        )
        THEN 1
        ELSE 0
    END

FROM #ControlledExpected AS e

INNER JOIN #ControlledOrganizations AS o
    ON e.TestCaseID = o.TestCaseID

LEFT JOIN #ControlledActual AS a
    ON e.TestCaseID = a.TestCaseID;

/*=============================================================================
SECTION C2E - CONTROLLED TEST EVIDENCE
=============================================================================*/

-- Controlled scenario outcomes
SELECT
    o.TestDescription,
    a.*

FROM #ControlledActual AS a

INNER JOIN #ControlledOrganizations AS o
    ON a.TestCaseID = o.TestCaseID

ORDER BY a.TestCaseID;


-- Controlled validation results
SELECT *
FROM #ReportingQAResults
WHERE CheckID BETWEEN 'RPT-QA-052' AND 'RPT-QA-061'
ORDER BY CheckID;


-- Outstanding observed zero-hours baseline
SELECT
    ReportingYearKey,
    COUNT_BIG(*) AS TotalSiteRecords,

    COUNT_BIG(
        CASE WHEN WeeklyOperatingHours = 0
        THEN 1 END
    ) AS ZeroHoursSiteRecords,

    COUNT_BIG(
        CASE WHEN WeeklyOperatingHours IS NULL
        THEN 1 END
    ) AS MissingHoursSiteRecords

FROM dw.FactSiteOperations

GROUP BY ReportingYearKey;


-- Cumulative validation results
SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION D1 - INDEPENDENT CALCULATION PRECISION BASELINE

Purpose:
    Independently calculate organization-level and annual
    averages and percentages with sufficient intermediate
    decimal precision.

Design Reference:
    AGR-012 - Calculation precision

Reporting Measures:
    AverageReportedWeeklyHours
    HoursReportingCompletenessPct

Scope:
    Read-only validation against permanent database objects.
=============================================================================*/

DROP TABLE IF EXISTS #ReportingPrecisionComparison;

;WITH ExpectedCalculations AS
(
    SELECT
        'Organization' AS ReportingGrain,
        HealthCenterKey,
        ReportingYearKey,

        CAST(
            CAST(TotalReportedWeeklyHours AS decimal(28,8))
            / NULLIF(
                CAST(ReportedHoursCount AS decimal(18,0)),
                0
            )
            AS decimal(19,6)
        ) AS ExpectedAverageHours,

        CAST(
            (
                CAST(ReportedHoursCount AS decimal(24,8))
                * CAST(100 AS decimal(3,0))
            )
            / NULLIF(
                CAST(ReportedSiteCount AS decimal(18,0)),
                0
            )
            AS decimal(9,6)
        ) AS ExpectedCompletenessPct

    FROM #ExpectedOrganizationSummary

    UNION ALL

    SELECT
        'Annual',
        CAST(NULL AS int),
        ReportingYearKey,

        CAST(
            CAST(TotalReportedWeeklyHours AS decimal(28,8))
            / NULLIF(
                CAST(ReportedHoursCount AS decimal(18,0)),
                0
            )
            AS decimal(19,6)
        ),

        CAST(
            (
                CAST(ReportedHoursCount AS decimal(24,8))
                * CAST(100 AS decimal(3,0))
            )
            / NULLIF(
                CAST(ReportedSiteCount AS decimal(18,0)),
                0
            )
            AS decimal(9,6)
        )

    FROM #ExpectedAnnualSummary
),
ActualCalculations AS
(
    SELECT
        'Organization' AS ReportingGrain,
        HealthCenterKey,
        ReportingYearKey,
        AverageReportedWeeklyHours,
        HoursReportingCompletenessPct

    FROM rpt.vw_HealthCenterOperationsSummary

    UNION ALL

    SELECT
        'Annual',
        CAST(NULL AS int),
        ReportingYearKey,
        AverageReportedWeeklyHours,
        HoursReportingCompletenessPct

    FROM rpt.vw_ReportingYearSummary
)

SELECT
    e.ReportingGrain,
    e.HealthCenterKey,
    e.ReportingYearKey,

    e.ExpectedAverageHours,
    a.AverageReportedWeeklyHours AS ActualAverageHours,

    ABS(
        e.ExpectedAverageHours
        - a.AverageReportedWeeklyHours
    ) AS AverageHoursDifference,

    e.ExpectedCompletenessPct,
    a.HoursReportingCompletenessPct AS ActualCompletenessPct,

    ABS(
        e.ExpectedCompletenessPct
        - a.HoursReportingCompletenessPct
    ) AS CompletenessPctDifference,

    CASE WHEN EXISTS
    (
        SELECT e.ExpectedAverageHours
        EXCEPT
        SELECT a.AverageReportedWeeklyHours
    )
    THEN 1 ELSE 0 END AS AverageHoursMismatch,

    CASE WHEN EXISTS
    (
        SELECT e.ExpectedCompletenessPct
        EXCEPT
        SELECT a.HoursReportingCompletenessPct
    )
    THEN 1 ELSE 0 END AS CompletenessPctMismatch

INTO #ReportingPrecisionComparison

FROM ExpectedCalculations AS e

INNER JOIN ActualCalculations AS a
    ON e.ReportingGrain = a.ReportingGrain
    AND e.ReportingYearKey = a.ReportingYearKey
    AND
    (
        e.HealthCenterKey = a.HealthCenterKey
        OR
        (
            e.HealthCenterKey IS NULL
            AND a.HealthCenterKey IS NULL
        )
    );

/*=============================================================================
SECTION D2 - CALCULATION PRECISION PROFILING

Purpose:
    Identify the frequency, magnitude and nature of
    calculation precision discrepancies.

Note:
    Diagnostic results only.
    Formal validation follows discrepancy assessment.
=============================================================================*/

SELECT
    ReportingGrain,

    COUNT_BIG(*) AS ComparedRecords,

    SUM(CAST(AverageHoursMismatch AS bigint))
        AS AverageHoursMismatchCount,

    MAX(AverageHoursDifference)
        AS MaximumAverageHoursDifference,

    SUM(CAST(CompletenessPctMismatch AS bigint))
        AS CompletenessPctMismatchCount,

    MAX(CompletenessPctDifference)
        AS MaximumCompletenessPctDifference

FROM #ReportingPrecisionComparison

GROUP BY ReportingGrain

ORDER BY ReportingGrain;

SELECT TOP (25)
    p.ReportingGrain,
    p.ReportingYearKey,
    p.HealthCenterKey,
    h.HealthCenterName,

    p.ExpectedAverageHours,
    p.ActualAverageHours,
    p.AverageHoursDifference,

    p.ExpectedCompletenessPct,
    p.ActualCompletenessPct,
    p.CompletenessPctDifference

FROM #ReportingPrecisionComparison AS p

LEFT JOIN dw.DimHealthCenter AS h
    ON p.HealthCenterKey = h.HealthCenterKey
    AND p.ReportingYearKey = h.ReportingYear

WHERE p.AverageHoursMismatch = 1
    OR p.CompletenessPctMismatch = 1

ORDER BY
    p.AverageHoursDifference DESC,
    p.CompletenessPctDifference DESC,
    p.HealthCenterKey;

/*=============================================================================
SECTION D3 - SQL SERVER DECIMAL PRECISION DIAGNOSTICS
=============================================================================*/

;WITH CalculationExpressions AS
(
    SELECT
        CAST(1512 AS decimal(28,8))
        / CAST(31 AS bigint)
            AS OriginalExpression,

        CAST(1512 AS decimal(28,8))
        / CAST(31 AS decimal(18,0))
            AS ReferenceExpression
)

SELECT
    OriginalExpression,

    SQL_VARIANT_PROPERTY(
        OriginalExpression, 'Precision'
    ) AS OriginalPrecision,

    SQL_VARIANT_PROPERTY(
        OriginalExpression, 'Scale'
    ) AS OriginalScale,

    ReferenceExpression,

    SQL_VARIANT_PROPERTY(
        ReferenceExpression, 'Precision'
    ) AS ReferencePrecision,

    SQL_VARIANT_PROPERTY(
        ReferenceExpression, 'Scale'
    ) AS ReferenceScale,

    CAST(OriginalExpression AS decimal(19,6))
        AS OriginalRoundedResult,

    CAST(ReferenceExpression AS decimal(19,6))
        AS ReferenceRoundedResult

FROM CalculationExpressions;

/*=============================================================================
SECTION D4 - CALCULATION ROOT CAUSE INVESTIGATION

Purpose:
    Identify the deployed calculation expression responsible
    for organization-level average hours discrepancies.

Scope:
    Diagnostic only.
    No permanent database objects are modified.
=============================================================================*/

-- Inspect deployed reporting view definitions

SELECT
    OBJECT_SCHEMA_NAME(v.object_id) AS SchemaName,
    v.name AS ViewName,
    m.definition AS ViewDefinition

FROM sys.views AS v

INNER JOIN sys.sql_modules AS m
    ON v.object_id = m.object_id

WHERE OBJECT_SCHEMA_NAME(v.object_id) = 'rpt'
    AND v.name IN
    (
        'vw_HealthCenterOperationsSummary',
        'vw_ReportingYearSummary'
    )

ORDER BY v.name;

/*=============================================================================
SECTION D4B - AVG PRECISION REPRODUCTION
=============================================================================*/

;WITH TestHours AS
(
    SELECT WeeklyOperatingHours

    FROM
    (
        VALUES
            (CAST(40 AS decimal(7,2))),
            (CAST(40 AS decimal(7,2))),
            (CAST(39 AS decimal(7,2)))
    ) AS v(WeeklyOperatingHours)
),
CalculationComparison AS
(
    SELECT
        AVG(WeeklyOperatingHours)
            AS DirectAverage,

        AVG(
            CAST(
                WeeklyOperatingHours AS decimal(19,12)
            )
        ) AS HigherPrecisionAverage,

        CAST(
            CAST(
                SUM(WeeklyOperatingHours)
                AS decimal(28,8)
            )
            / NULLIF(COUNT_BIG(WeeklyOperatingHours), 0)
            AS decimal(19,6)
        ) AS ReferenceAverage

    FROM TestHours
)

SELECT
    DirectAverage,

    SQL_VARIANT_PROPERTY(
        DirectAverage, 'Precision'
    ) AS DirectAveragePrecision,

    SQL_VARIANT_PROPERTY(
        DirectAverage, 'Scale'
    ) AS DirectAverageScale,

    HigherPrecisionAverage,

    CAST(
        HigherPrecisionAverage AS decimal(19,6)
    ) AS HigherPrecisionRoundedAverage,

    ReferenceAverage

FROM CalculationComparison;

/*=============================================================================
SECTION D4C - ROOT CAUSE RECONCILIATION

Purpose:
    Determine whether direct AVG behavior reproduces the
    deployed organization-level calculation discrepancies.
=============================================================================*/

;WITH AverageComparison AS
(
    SELECT
        HealthCenterKey,
        ReportingYearKey,

        AVG(WeeklyOperatingHours)
            AS DirectAverage,

        CAST(
            AVG(
                CAST(
                    WeeklyOperatingHours AS decimal(19,12)
                )
            )
            AS decimal(19,6)
        ) AS HigherPrecisionAverage

    FROM dw.FactSiteOperations

    GROUP BY
        HealthCenterKey,
        ReportingYearKey
)

SELECT
    COUNT_BIG(*) AS AffectedOrganizations,

    SUM(
        CASE
            WHEN a.DirectAverage = p.ActualAverageHours
                THEN 1
            ELSE 0
        END
    ) AS DirectAverageReproducesDiscrepancy,

    SUM(
        CASE
            WHEN a.HigherPrecisionAverage
                = p.ExpectedAverageHours
                THEN 1
            ELSE 0
        END
    ) AS HigherPrecisionAverageResolvesDiscrepancy

FROM #ReportingPrecisionComparison AS p

INNER JOIN AverageComparison AS a
    ON p.HealthCenterKey = a.HealthCenterKey
    AND p.ReportingYearKey = a.ReportingYearKey

WHERE p.ReportingGrain = 'Organization'
    AND p.AverageHoursMismatch = 1;

SELECT
    ReportingGrain,
    COUNT_BIG(*) AS ComparedRecords,

    SUM(CAST(AverageHoursMismatch AS bigint))
        AS AverageHoursMismatchCount,

    MAX(AverageHoursDifference)
        AS MaximumAverageHoursDifference,

    SUM(CAST(CompletenessPctMismatch AS bigint))
        AS CompletenessPctMismatchCount,

    MAX(CompletenessPctDifference)
        AS MaximumCompletenessPctDifference

FROM #ReportingPrecisionComparison

GROUP BY ReportingGrain

ORDER BY ReportingGrain;

/*=============================================================================
SECTION D5 - FORMAL CALCULATION PRECISION VALIDATION

Purpose:
    Validate calculated averages and reporting completeness
    percentages against independent warehouse-derived
    reference calculations.

Design Reference:
    AGR-012 - Calculation precision

Incident Reference:
    RPT-PREC-001

Prerequisite:
    Section D1 must be executed against the current
    reporting view deployment.

Expected Exceptions:
    Zero for each calculation at each reporting grain.
=============================================================================*/

INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    'RPT-QA-062',
    'Calculation Precision',
    'Organization average hours precision mismatches',
    0,
    COUNT_BIG(
        CASE WHEN AverageHoursMismatch = 1
        THEN 1 END
    )
FROM #ReportingPrecisionComparison
WHERE ReportingGrain = 'Organization'
HAVING COUNT_BIG(*) = 1356

UNION ALL

SELECT
    'RPT-QA-063',
    'Calculation Precision',
    'Organization completeness precision mismatches',
    0,
    COUNT_BIG(
        CASE WHEN CompletenessPctMismatch = 1
        THEN 1 END
    )
FROM #ReportingPrecisionComparison
WHERE ReportingGrain = 'Organization'
HAVING COUNT_BIG(*) = 1356

UNION ALL

SELECT
    'RPT-QA-064',
    'Calculation Precision',
    'Annual average hours precision mismatches',
    0,
    COUNT_BIG(
        CASE WHEN AverageHoursMismatch = 1
        THEN 1 END
    )
FROM #ReportingPrecisionComparison
WHERE ReportingGrain = 'Annual'
HAVING COUNT_BIG(*) = 1

UNION ALL

SELECT
    'RPT-QA-065',
    'Calculation Precision',
    'Annual completeness precision mismatches',
    0,
    COUNT_BIG(
        CASE WHEN CompletenessPctMismatch = 1
        THEN 1 END
    )
FROM #ReportingPrecisionComparison
WHERE ReportingGrain = 'Annual'
HAVING COUNT_BIG(*) = 1;

/*=============================================================================
SECTION D6 - CALCULATION PRECISION VALIDATION RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult

FROM #ReportingQAResults

WHERE CheckID BETWEEN 'RPT-QA-062' AND 'RPT-QA-065'

ORDER BY CheckID;


-- Cumulative validation results

SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;


-- Section D acceptance safeguard

SELECT
    CASE
        WHEN COUNT(*) = 4
            AND SUM(
                CASE WHEN ValidationResult = 'PASS'
                THEN 1 ELSE 0 END
            ) = 4
        THEN 'PASS'
        ELSE 'FAIL'
    END AS SectionDAcceptance

FROM #ReportingQAResults

WHERE CheckID BETWEEN 'RPT-QA-062' AND 'RPT-QA-065';

/*=============================================================================
SECTION E1 - REPORTING REPEAT DEPLOYMENT BASELINE

Purpose:
    Capture the complete reporting output before repeat
    deployment of the analytical reporting views.

Scope:
    All four foundational reporting contracts.

Execution:
    Capture baseline in the existing validation session.
    Redeploy Script 014 in a separate query session.
    Return to the original session for comparison.

Note:
    No source or warehouse data changes should occur
    between baseline capture and comparison.
=============================================================================*/

DROP TABLE IF EXISTS #BaselineHealthCenterAnnual;
DROP TABLE IF EXISTS #BaselineSiteOperations;
DROP TABLE IF EXISTS #BaselineHealthCenterOperationsSummary;
DROP TABLE IF EXISTS #BaselineReportingYearSummary;


-- RPT-001: Organization annual detail

SELECT *
INTO #BaselineHealthCenterAnnual
FROM rpt.vw_HealthCenterAnnual;


-- RPT-002: Site operations detail

SELECT *
INTO #BaselineSiteOperations
FROM rpt.vw_SiteOperations;


-- RPT-003: Organization operations summary

SELECT *
INTO #BaselineHealthCenterOperationsSummary
FROM rpt.vw_HealthCenterOperationsSummary;


-- RPT-004: Reporting year summary

SELECT *
INTO #BaselineReportingYearSummary
FROM rpt.vw_ReportingYearSummary;

/*=============================================================================
SECTION E1B - BASELINE CAPTURE VERIFICATION
=============================================================================*/

SELECT
    'RPT-001' AS ReportingViewID,
    'HealthCenterAnnual' AS ReportingView,
    COUNT_BIG(*) AS BaselineRecordCount
FROM #BaselineHealthCenterAnnual

UNION ALL

SELECT
    'RPT-002',
    'SiteOperations',
    COUNT_BIG(*)
FROM #BaselineSiteOperations

UNION ALL

SELECT
    'RPT-003',
    'HealthCenterOperationsSummary',
    COUNT_BIG(*)
FROM #BaselineHealthCenterOperationsSummary

UNION ALL

SELECT
    'RPT-004',
    'ReportingYearSummary',
    COUNT_BIG(*)
FROM #BaselineReportingYearSummary;


-- Combined baseline inventory

SELECT
    (
        SELECT COUNT_BIG(*)
        FROM #BaselineHealthCenterAnnual
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM #BaselineSiteOperations
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM #BaselineHealthCenterOperationsSummary
    )
    +
    (
        SELECT COUNT_BIG(*)
        FROM #BaselineReportingYearSummary
    ) AS TotalBaselineRecords;


-- Confirm active validation session

SELECT
    @@SPID AS ValidationSessionID,
    DB_NAME() AS DatabaseName,
    SYSUTCDATETIME() AS BaselineCapturedAtUTC;

/*=============================================================================
SECTION E3 - REPEAT DEPLOYMENT OUTPUT COMPARISON

Purpose:
    Verify that repeat deployment preserves the reporting
    output of all four foundational reporting views.

Prerequisites:
    Section E1 baseline captured.
    Script 014 redeployed in a separate session.
    Original validation session remains active.

Expected Results:
    Identical record counts.
    Zero baseline-to-current differences.
    Zero current-to-baseline differences.

Scope:
    Read-only validation against permanent database objects.
=============================================================================*/

DROP TABLE IF EXISTS #ReportingRepeatComparison;

CREATE TABLE #ReportingRepeatComparison
(
    ReportingViewID varchar(10) NOT NULL,
    BaselineRecordCount bigint NOT NULL,
    CurrentRecordCount bigint NOT NULL,
    BaselineToCurrentDifferences bigint NOT NULL,
    CurrentToBaselineDifferences bigint NOT NULL
);


/*-----------------------------------------------------------------------------
RPT-001 - Organization annual detail
-----------------------------------------------------------------------------*/

INSERT INTO #ReportingRepeatComparison

SELECT
    'RPT-001',

    (SELECT COUNT_BIG(*)
     FROM #BaselineHealthCenterAnnual),

    (SELECT COUNT_BIG(*)
     FROM rpt.vw_HealthCenterAnnual),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM #BaselineHealthCenterAnnual

         EXCEPT

         SELECT *
         FROM rpt.vw_HealthCenterAnnual
     ) AS d),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM rpt.vw_HealthCenterAnnual

         EXCEPT

         SELECT *
         FROM #BaselineHealthCenterAnnual
     ) AS d);


/*-----------------------------------------------------------------------------
RPT-002 - Site operations detail
-----------------------------------------------------------------------------*/

INSERT INTO #ReportingRepeatComparison

SELECT
    'RPT-002',

    (SELECT COUNT_BIG(*)
     FROM #BaselineSiteOperations),

    (SELECT COUNT_BIG(*)
     FROM rpt.vw_SiteOperations),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM #BaselineSiteOperations

         EXCEPT

         SELECT *
         FROM rpt.vw_SiteOperations
     ) AS d),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM rpt.vw_SiteOperations

         EXCEPT

         SELECT *
         FROM #BaselineSiteOperations
     ) AS d);


/*-----------------------------------------------------------------------------
RPT-003 - Organization operations summary
-----------------------------------------------------------------------------*/

INSERT INTO #ReportingRepeatComparison

SELECT
    'RPT-003',

    (SELECT COUNT_BIG(*)
     FROM #BaselineHealthCenterOperationsSummary),

    (SELECT COUNT_BIG(*)
     FROM rpt.vw_HealthCenterOperationsSummary),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM #BaselineHealthCenterOperationsSummary

         EXCEPT

         SELECT *
         FROM rpt.vw_HealthCenterOperationsSummary
     ) AS d),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM rpt.vw_HealthCenterOperationsSummary

         EXCEPT

         SELECT *
         FROM #BaselineHealthCenterOperationsSummary
     ) AS d);


/*-----------------------------------------------------------------------------
RPT-004 - Reporting year summary
-----------------------------------------------------------------------------*/

INSERT INTO #ReportingRepeatComparison

SELECT
    'RPT-004',

    (SELECT COUNT_BIG(*)
     FROM #BaselineReportingYearSummary),

    (SELECT COUNT_BIG(*)
     FROM rpt.vw_ReportingYearSummary),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM #BaselineReportingYearSummary

         EXCEPT

         SELECT *
         FROM rpt.vw_ReportingYearSummary
     ) AS d),

    (SELECT COUNT_BIG(*)
     FROM
     (
         SELECT *
         FROM rpt.vw_ReportingYearSummary

         EXCEPT

         SELECT *
         FROM #BaselineReportingYearSummary
     ) AS d);

/*=============================================================================
SECTION E3B - REPEAT DEPLOYMENT COMPARISON RESULTS
=============================================================================*/

SELECT
    ReportingViewID,
    BaselineRecordCount,
    CurrentRecordCount,
    BaselineToCurrentDifferences,
    CurrentToBaselineDifferences,

    CASE
        WHEN BaselineRecordCount = CurrentRecordCount
            AND BaselineToCurrentDifferences = 0
            AND CurrentToBaselineDifferences = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationResult

FROM #ReportingRepeatComparison

ORDER BY ReportingViewID;


-- Combined reporting output reconciliation

SELECT
    COUNT(*) AS ComparedViews,

    SUM(BaselineRecordCount)
        AS TotalBaselineRecords,

    SUM(CurrentRecordCount)
        AS TotalCurrentRecords,

    SUM(BaselineToCurrentDifferences)
        AS TotalBaselineToCurrentDifferences,

    SUM(CurrentToBaselineDifferences)
        AS TotalCurrentToBaselineDifferences,

    CASE
        WHEN COUNT(*) = 4
            AND SUM(
                CASE
                    WHEN BaselineRecordCount <> CurrentRecordCount
                        OR BaselineToCurrentDifferences <> 0
                        OR CurrentToBaselineDifferences <> 0
                    THEN 1
                    ELSE 0
                END
            ) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS RepeatDeploymentAcceptance

FROM #ReportingRepeatComparison;

/*=============================================================================
SECTION E4 - FORMAL REPEAT DEPLOYMENT VALIDATION

Purpose:
    Validate reporting output consistency following
    repeat deployment of Script 014.

Prerequisite:
    Section E3 completed against the preserved
    pre-deployment reporting baseline.

Expected Results:
    Zero reporting output discrepancies for each
    foundational reporting contract.
=============================================================================*/

DELETE FROM #ReportingQAResults
WHERE CheckID BETWEEN 'RPT-QA-066' AND 'RPT-QA-069';


INSERT INTO #ReportingQAResults
(
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue
)

SELECT
    e.CheckID,
    'Repeat Deployment',
    e.CheckDescription,
    0,

    CASE
        WHEN r.ReportingViewID IS NULL
            THEN 1

        ELSE
            ABS(
                r.BaselineRecordCount
                - r.CurrentRecordCount
            )
            + r.BaselineToCurrentDifferences
            + r.CurrentToBaselineDifferences
    END

FROM
(
    VALUES
    (
        'RPT-QA-066',
        'RPT-001',
        'Organization annual repeat deployment differences'
    ),
    (
        'RPT-QA-067',
        'RPT-002',
        'Site operations repeat deployment differences'
    ),
    (
        'RPT-QA-068',
        'RPT-003',
        'Organization summary repeat deployment differences'
    ),
    (
        'RPT-QA-069',
        'RPT-004',
        'Annual summary repeat deployment differences'
    )
) AS e(CheckID, ReportingViewID, CheckDescription)

LEFT JOIN #ReportingRepeatComparison AS r
    ON e.ReportingViewID = r.ReportingViewID;

/*=============================================================================
SECTION E4B - FORMAL REPEAT DEPLOYMENT RESULTS
=============================================================================*/

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult

FROM #ReportingQAResults

WHERE CheckID BETWEEN 'RPT-QA-066' AND 'RPT-QA-069'

ORDER BY CheckID;


-- Repeat deployment acceptance

SELECT
    CASE
        WHEN COUNT(*) = 4
            AND SUM(
                CASE
                    WHEN ValidationResult = 'PASS'
                    THEN 1 ELSE 0
                END
            ) = 4
        THEN 'PASS'
        ELSE 'FAIL'
    END AS SectionEAcceptance

FROM #ReportingQAResults

WHERE CheckID BETWEEN 'RPT-QA-066' AND 'RPT-QA-069';


-- Cumulative validation results

SELECT
    COUNT(*) AS TotalChecks,

    SUM(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 ELSE 0 END
    ) AS PassedChecks,

    SUM(
        CASE WHEN ValidationResult = 'FAIL'
        THEN 1 ELSE 0 END
    ) AS FailedChecks,

    CAST(
        100.0 *
        SUM(
            CASE WHEN ValidationResult = 'PASS'
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT(*), 0)
        AS decimal(6,2)
    ) AS PassRatePct

FROM #ReportingQAResults;

/*=============================================================================
SECTION F2 - FINAL TECHNICAL ACCEPTANCE

Project:
    Healthcare Intelligence Platform

Phase:
    05A - Foundational Analytical Reporting Layer

Purpose:
    Confirm completeness and successful execution of the
    approved reporting validation inventory.

Expected Results:
    69 required validation checks.
    69 unique validation checks.
    Zero missing checks.
    Zero unexpected checks.
    Zero duplicate checks.
    Zero unsuccessful checks.

Prerequisite:
    Complete regression execution against the final
    corrected reporting view deployment.

Scope:
    Temporary validation objects only.
=============================================================================*/

DROP TABLE IF EXISTS #ExpectedReportingQAChecks;

;WITH ExpectedCheckNumbers AS
(
    SELECT 1 AS CheckNumber

    UNION ALL

    SELECT CheckNumber + 1
    FROM ExpectedCheckNumbers
    WHERE CheckNumber < 69
)

SELECT
    CONCAT(
        'RPT-QA-',
        RIGHT(
            '000' + CAST(CheckNumber AS varchar(3)),
            3
        )
    ) AS CheckID

INTO #ExpectedReportingQAChecks

FROM ExpectedCheckNumbers

OPTION (MAXRECURSION 100);


/*-----------------------------------------------------------------------------
Validation inventory reconciliation
-----------------------------------------------------------------------------*/

DECLARE @ExpectedChecks bigint;
DECLARE @ExecutedChecks bigint;
DECLARE @UniqueChecks bigint;
DECLARE @PassedChecks bigint;
DECLARE @UnsuccessfulChecks bigint;
DECLARE @MissingChecks bigint;
DECLARE @UnexpectedChecks bigint;
DECLARE @DuplicateChecks bigint;


SELECT
    @ExpectedChecks = COUNT_BIG(*)
FROM #ExpectedReportingQAChecks;


SELECT
    @ExecutedChecks = COUNT_BIG(*),

    @UniqueChecks = COUNT_BIG(DISTINCT CheckID),

    @PassedChecks = COUNT_BIG(
        CASE WHEN ValidationResult = 'PASS'
        THEN 1 END
    ),

    @UnsuccessfulChecks = COUNT_BIG(
        CASE
            WHEN ValidationResult <> 'PASS'
                OR ValidationResult IS NULL
            THEN 1
        END
    )

FROM #ReportingQAResults;


SELECT
    @MissingChecks = COUNT_BIG(*)

FROM #ExpectedReportingQAChecks AS e

WHERE NOT EXISTS
(
    SELECT 1
    FROM #ReportingQAResults AS a
    WHERE a.CheckID = e.CheckID
);


SELECT
    @UnexpectedChecks = COUNT_BIG(*)

FROM #ReportingQAResults AS a

WHERE NOT EXISTS
(
    SELECT 1
    FROM #ExpectedReportingQAChecks AS e
    WHERE e.CheckID = a.CheckID
);


SET @DuplicateChecks =
    @ExecutedChecks - @UniqueChecks;


/*-----------------------------------------------------------------------------
Final acceptance results
-----------------------------------------------------------------------------*/

SELECT
    '05A' AS ProjectPhase,

    @ExpectedChecks AS ExpectedChecks,
    @ExecutedChecks AS ExecutedChecks,
    @UniqueChecks AS UniqueChecks,
    @PassedChecks AS PassedChecks,
    @UnsuccessfulChecks AS UnsuccessfulChecks,
    @MissingChecks AS MissingChecks,
    @UnexpectedChecks AS UnexpectedChecks,
    @DuplicateChecks AS DuplicateChecks,

    CAST(
        100.0 * @PassedChecks
        / NULLIF(@ExpectedChecks, 0)
        AS decimal(6,2)
    ) AS RequiredCheckPassRatePct,

    CASE
        WHEN @ExpectedChecks = 69
            AND @ExecutedChecks = 69
            AND @UniqueChecks = 69
            AND @PassedChecks = 69
            AND @UnsuccessfulChecks = 0
            AND @MissingChecks = 0
            AND @UnexpectedChecks = 0
            AND @DuplicateChecks = 0

        THEN 'PASS'
        ELSE 'FAIL'

    END AS FinalTechnicalAcceptance,

    SYSUTCDATETIME() AS ValidatedAtUTC;

/*=============================================================================
SECTION F3 - FINAL VALIDATION EXCEPTIONS
=============================================================================*/

-- Unsuccessful validation checks

SELECT *
FROM #ReportingQAResults
WHERE ValidationResult <> 'PASS'
    OR ValidationResult IS NULL
ORDER BY CheckID;


-- Missing required checks

SELECT e.CheckID
FROM #ExpectedReportingQAChecks AS e
WHERE NOT EXISTS
(
    SELECT 1
    FROM #ReportingQAResults AS a
    WHERE a.CheckID = e.CheckID
);


-- Unexpected validation checks

SELECT a.CheckID
FROM #ReportingQAResults AS a
WHERE NOT EXISTS
(
    SELECT 1
    FROM #ExpectedReportingQAChecks AS e
    WHERE e.CheckID = a.CheckID
);


-- Duplicate validation checks

SELECT
    CheckID,
    COUNT_BIG(*) AS OccurrenceCount
FROM #ReportingQAResults
GROUP BY CheckID
HAVING COUNT_BIG(*) > 1;


-- Complete final validation inventory

SELECT
    CheckID,
    CheckCategory,
    CheckDescription,
    ExpectedValue,
    ActualValue,
    ValidationResult
FROM #ReportingQAResults
ORDER BY CheckID;
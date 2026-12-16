/*
===============================================================================
Project: Healthcare Intelligence Platform
Script: 014_CreateAnalyticalReportingViews.sql
Phase: 05 - Analytical Reporting Layer
Author: Beline Vital
Created: 2026-12-12
Version: 1.0

Purpose:
    Establish the foundational analytical reporting views within
    the rpt schema.

Reporting Contracts:
    RPT-001 - Health Center Annual
    RPT-002 - Site Operations
    RPT-003 - Health Center Operations Summary
    RPT-004 - Reporting Year Summary

Dependencies:
    dw.DimHealthCenter
    dw.DimReportingYear
    dw.DimServiceSite
    dw.FactHealthCenterAnnual
    dw.FactSiteOperations

Design Reference:
    013_AnalyticalReportingLayerDesign.md

Implementation Standards:
    - Preserve approved analytical grains.
    - Use explicit column definitions.
    - Preserve validated warehouse relationships.
    - Prevent fact-to-fact fanout.
    - Preserve missing and not-applicable conditions.
    - Support repeatable view deployment.
    - Do not modify underlying warehouse records.

Execution:
    Execute sections sequentially during initial implementation.
    Following completion, the script supports repeated deployment.
===============================================================================
*/

USE HealthcareIntelligenceDB;
GO

/*=============================================================================
SECTION A - REPORTING SCHEMA VERIFICATION
=============================================================================*/

IF SCHEMA_ID(N'rpt') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA rpt AUTHORIZATION dbo;');

    PRINT 'Reporting schema created.';
END;
ELSE
BEGIN
    PRINT 'Reporting schema already exists.';
END;
GO

/*=============================================================================
SECTION B1 - RPT-001: HEALTH CENTER ANNUAL

Grain:
    One reporting organization per reporting year.

Purpose:
    Expose organizational identity, headquarters geography,
    funding classifications and organization count.

Expected 2025 Records:
    1,356

Expected Columns:
    17
=============================================================================*/

CREATE OR ALTER VIEW rpt.vw_HealthCenterAnnual
AS

SELECT
    f.HealthCenterKey,
    f.ReportingYearKey,
    y.ReportingYear,

    -- Organization identity
    h.BHCMISID,
    h.GrantNumber,
    h.HealthCenterName,

    -- Headquarters geography
    h.HealthCenterStreetAddress,
    h.HealthCenterOtherAddress,
    h.HealthCenterCity,
    h.HealthCenterState,
    h.HealthCenterZIPCode,

    -- Organization classification
    h.UrbanRuralFlag,

    -- Funding classifications
    f.FundingCHC,
    f.FundingMSAW,
    f.FundingHP,
    f.FundingRPH,

    -- Additive organization count
    f.HealthCenterCount

FROM dw.FactHealthCenterAnnual AS f

INNER JOIN dw.DimHealthCenter AS h
    ON f.HealthCenterKey = h.HealthCenterKey
    AND f.ReportingYearKey = h.ReportingYear

INNER JOIN dw.DimReportingYear AS y
    ON f.ReportingYearKey = y.ReportingYearKey;
GO

/*=============================================================================
SECTION B2 - RPT-002: SITE OPERATIONS

Grain:
    One retained site reporting record.

Purpose:
    Expose reported service site locations, organizational
    relationships, operational characteristics, operating hours
    and reporting completeness.

Expected 2025 Records:
    16,661

Expected Columns:
    25
=============================================================================*/

CREATE OR ALTER VIEW rpt.vw_SiteOperations
AS

SELECT
    -- Reporting and relationship keys
    f.SiteOperationsKey,
    f.ServiceSiteKey,
    f.HealthCenterKey,
    f.ReportingYearKey,
    y.ReportingYear,

    -- Parent organization
    h.BHCMISID,
    h.HealthCenterName,

    -- Site identity
    s.SiteName,

    -- Site classifications
    s.SiteType,
    s.SiteStatus,
    s.LocationType,
    s.LocationSetting,
    s.OperationalSchedule,
    s.CalendarSchedule,
    s.ServiceAreaPopulation,
    s.SiteOperatedBy,

    -- Site geography
    s.SiteStreetAddress,
    s.SiteCity,
    s.SiteState,
    s.SiteZIPCode,

    -- Operational measures
    f.WeeklyOperatingHours
        AS TotalWeeklyHoursOfOperation,

    f.SiteRecordCount,

    -- Reporting completeness indicators
    f.OperatingHoursReportedCount
        AS ReportedHoursCount,

    f.OperatingHoursMissingCount
        AS MissingHoursCount,

    -- Source reporting timestamp
    f.DataAsof

FROM dw.FactSiteOperations AS f

INNER JOIN dw.DimHealthCenter AS h
    ON f.HealthCenterKey = h.HealthCenterKey
    AND f.ReportingYearKey = h.ReportingYear

INNER JOIN dw.DimServiceSite AS s
    ON f.ServiceSiteKey = s.ServiceSiteKey
    AND f.ReportingYearKey = s.ReportingYear

INNER JOIN dw.DimReportingYear AS y
    ON f.ReportingYearKey = y.ReportingYearKey;
GO

/*=============================================================================
SECTION C - RPT-003: HEALTH CENTER OPERATIONS SUMMARY

Grain:
    One reporting organization per reporting year.

Purpose:
    Integrate organization-level reporting attributes with
    aggregated site operations measures.

Source Dependencies:
    rpt.vw_HealthCenterAnnual
    rpt.vw_SiteOperations

Business Rules:
    - Aggregate site records before joining organizations.
    - Preserve organizations without associated site records.
    - Distinguish missing operating hours from reported zeros.
    - Recalculate averages and completeness from components.
    - Preserve unknown and not-applicable classifications.
    - Include all reported state and jurisdiction codes.

Expected 2025 Records:
    1,356

Expected Columns:
    29
=============================================================================*/

CREATE OR ALTER VIEW rpt.vw_HealthCenterOperationsSummary
AS

WITH SiteAggregation AS
(
    SELECT
        HealthCenterKey,
        ReportingYearKey,

        -- Organizational footprint
        SUM(CAST(SiteRecordCount AS bigint))
            AS ReportedSiteCount,

        -- Geographic distribution
        COUNT(
            DISTINCT NULLIF(TRIM(SiteState), '')
        ) AS DistinctSiteStateCount,

        SUM(
            CAST(
                CASE
                    WHEN NULLIF(TRIM(SiteState), '') IS NULL
                    THEN 1
                    ELSE 0
                END AS bigint
            )
        ) AS MissingSiteStateCount,

        -- Operational availability
        SUM(TotalWeeklyHoursOfOperation)
            AS TotalReportedWeeklyHours,

        SUM(CAST(ReportedHoursCount AS bigint))
            AS ReportedHoursCount,

        SUM(CAST(MissingHoursCount AS bigint))
            AS MissingHoursCount

    FROM rpt.vw_SiteOperations

    GROUP BY
        HealthCenterKey,
        ReportingYearKey
)

SELECT
    -- Organization reporting attributes
    h.HealthCenterKey,
    h.ReportingYearKey,
    h.ReportingYear,
    h.BHCMISID,
    h.GrantNumber,
    h.HealthCenterName,
    h.HealthCenterStreetAddress,
    h.HealthCenterOtherAddress,
    h.HealthCenterCity,
    h.HealthCenterState,
    h.HealthCenterZIPCode,
    h.UrbanRuralFlag,

    -- Funding classifications
    h.FundingCHC,
    h.FundingMSAW,
    h.FundingHP,
    h.FundingRPH,

    -- Organization count
    h.HealthCenterCount,

    -- Organizational footprint
    COALESCE(a.ReportedSiteCount, 0)
        AS ReportedSiteCount,

    CAST(
        CASE
            WHEN COALESCE(a.ReportedSiteCount, 0) > 0
            THEN 1
            ELSE 0
        END AS bit
    ) AS HasAssociatedSites,

    CAST(
        CASE
            WHEN COALESCE(a.ReportedSiteCount, 0) = 0
            THEN 1
            ELSE 0
        END AS bit
    ) AS HasNoAssociatedSites,

    -- Geographic distribution
    COALESCE(a.DistinctSiteStateCount, 0)
        AS DistinctSiteStateCount,

    CAST(
        CASE
            WHEN COALESCE(a.ReportedSiteCount, 0) = 0
                THEN NULL

            WHEN a.DistinctSiteStateCount >= 2
                THEN 1

            WHEN a.MissingSiteStateCount > 0
                THEN NULL

            WHEN a.DistinctSiteStateCount = 1
                THEN 0

            ELSE NULL
        END AS bit
    ) AS IsMultiStateOrganization,

    COALESCE(a.MissingSiteStateCount, 0)
        AS MissingSiteStateCount,

    -- Operational availability
    a.TotalReportedWeeklyHours,

    CAST(
    CAST(a.TotalReportedWeeklyHours AS decimal(28,8))
    / NULLIF(
        CAST(a.ReportedHoursCount AS decimal(18,0)),
        0
    )
    AS decimal(19,6)
    ) AS AverageReportedWeeklyHours,

    -- Reporting completeness
    COALESCE(a.ReportedHoursCount, 0)
        AS ReportedHoursCount,

    COALESCE(a.MissingHoursCount, 0)
        AS MissingHoursCount,

    CAST(
        CAST(a.ReportedHoursCount AS decimal(19,6))
        * 100
        / NULLIF(a.ReportedSiteCount, 0)
        AS decimal(9,6)
    ) AS HoursReportingCompletenessPct,

    CAST(
        CASE
            WHEN COALESCE(a.MissingHoursCount, 0) > 0
            THEN 1
            ELSE 0
        END AS bit
    ) AS HasMissingOperatingHours

FROM rpt.vw_HealthCenterAnnual AS h

LEFT JOIN SiteAggregation AS a
    ON h.HealthCenterKey = a.HealthCenterKey
    AND h.ReportingYearKey = a.ReportingYearKey;
GO

/*=============================================================================
SECTION D - RPT-004: REPORTING YEAR SUMMARY

Grain:
    One record per reporting year.

Purpose:
    Provide a consolidated annual reporting baseline for
    executive reporting, reconciliation and quality assurance.

Source Dependency:
    rpt.vw_HealthCenterOperationsSummary

Business Rules:
    - Aggregate additive metric components.
    - Recalculate averages from totals and denominators.
    - Recalculate reporting completeness.
    - Preserve missing and not-applicable conditions.
    - Preserve overlapping funding classifications.
    - Do not average organization-level averages.

Expected 2025 Records:
    1

Expected Columns:
    15
=============================================================================*/

CREATE OR ALTER VIEW rpt.vw_ReportingYearSummary
AS

SELECT
    -- Reporting period
    ReportingYearKey,
    ReportingYear,

    -- Organizational footprint
    SUM(CAST(HealthCenterCount AS bigint))
        AS ReportingOrganizationCount,

    SUM(CAST(HasAssociatedSites AS bigint))
        AS OrganizationsWithSitesCount,

    SUM(CAST(HasNoAssociatedSites AS bigint))
        AS OrganizationsWithoutSitesCount,

    -- Funding classifications
    SUM(CAST(FundingCHC AS bigint))
        AS CHCFundedOrganizationCount,

    SUM(CAST(FundingMSAW AS bigint))
        AS MSAWFundedOrganizationCount,

    SUM(CAST(FundingHP AS bigint))
        AS HPFundedOrganizationCount,

    SUM(CAST(FundingRPH AS bigint))
        AS RPHFundedOrganizationCount,

    -- Reported site footprint
    SUM(ReportedSiteCount)
        AS ReportedSiteCount,

    -- Operational availability
    SUM(TotalReportedWeeklyHours)
        AS TotalReportedWeeklyHours,

    CAST(
        CAST(
            SUM(TotalReportedWeeklyHours)
            AS decimal(28,8)
        )
        / NULLIF(SUM(ReportedHoursCount), 0)
        AS decimal(19,6)
    ) AS AverageReportedWeeklyHours,

    -- Reporting completeness
    SUM(ReportedHoursCount)
        AS ReportedHoursCount,

    SUM(MissingHoursCount)
        AS MissingHoursCount,

    CAST(
        CAST(
            SUM(ReportedHoursCount)
            AS decimal(28,8)
        )
        * 100
        / NULLIF(SUM(ReportedSiteCount), 0)
        AS decimal(9,6)
    ) AS HoursReportingCompletenessPct

FROM rpt.vw_HealthCenterOperationsSummary

GROUP BY
    ReportingYearKey,
    ReportingYear;
GO

/*=============================================================================
SECTION E - REPORTING VIEW DEPLOYMENT VERIFICATION

Purpose:
    Confirm deployment of the four foundational reporting views
    and inspect their physical field counts.

Note:
    This section provides preliminary deployment verification.
    Formal reporting validation is performed separately.
=============================================================================*/

SELECT
    s.name AS SchemaName,
    v.name AS ViewName,
    COUNT(c.column_id) AS ColumnCount

FROM sys.views AS v

INNER JOIN sys.schemas AS s
    ON v.schema_id = s.schema_id

INNER JOIN sys.columns AS c
    ON v.object_id = c.object_id

WHERE s.name = 'rpt'

GROUP BY
    s.name,
    v.name

ORDER BY
    v.name;
GO

PRINT 'Foundational reporting view deployment completed.';
GO



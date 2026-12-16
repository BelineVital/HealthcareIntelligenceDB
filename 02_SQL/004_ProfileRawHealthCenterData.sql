/*
============================================================
Project: Healthcare Intelligence Platform
Database: HealthcareIntelligenceDB
Script: 004_ProfileRawHealthCenterData.sql

Purpose:
    Profile raw health center and site data before
    developing the standardized staging layer.

Source Tables:
    raw.HealthCenterInfo
    raw.HealthCenterSiteInfo

Validation Areas:
    A. Health center identifiers
    B. Parent-child relationships
    C. Categorical values
    D. Site identification and candidate business keys

Design Principles:
    - Preserve original source records.
    - Identify data quality exceptions.
    - Establish appropriate business keys.
    - Inform downstream transformation rules.

Note:
    This script is read-only. No source records
    are modified or deleted.
============================================================
*/

USE HealthcareIntelligenceDB;
GO

-- =========================================================
-- A. HEALTH CENTER IDENTIFIERS
-- =========================================================

-- A1. Health center identifier completeness

SELECT
    SourceReportingYear,
    COUNT_BIG(*) AS TotalRecords,
    COUNT(DISTINCT NULLIF(TRIM(BHCMISID), ''))
        AS DistinctHealthCenterIDs,
    SUM(
        CASE
            WHEN NULLIF(TRIM(BHCMISID), '') IS NULL
            THEN 1 ELSE 0
        END
    ) AS MissingHealthCenterIDs
FROM raw.HealthCenterInfo
GROUP BY SourceReportingYear;


-- A1.1 Missing health center identifiers or reporting year

SELECT
    SourceReportingYear,
    RawRecordID,
    BHCMISID,
    GrantNumber,
    HealthCenterName
FROM raw.HealthCenterInfo
WHERE NULLIF(TRIM(BHCMISID), '') IS NULL
    OR SourceReportingYear IS NULL;


-- A2. Duplicate health center identifiers
-- Within the same reporting year

SELECT
    SourceReportingYear,
    TRIM(BHCMISID) AS BHCMISID,
    COUNT_BIG(*) AS RecordCount
FROM raw.HealthCenterInfo
WHERE NULLIF(TRIM(BHCMISID), '') IS NOT NULL
GROUP BY
    SourceReportingYear,
    TRIM(BHCMISID)
HAVING COUNT_BIG(*) > 1;


-- =========================================================
-- B. PARENT-CHILD RELATIONSHIP VALIDATION
-- =========================================================

-- B1. Sites without a corresponding health center

SELECT
    s.SourceReportingYear,
    s.BHCMISID,
    s.GrantNumber,
    s.HealthCenterName,
    s.SiteName
FROM raw.HealthCenterSiteInfo AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM raw.HealthCenterInfo AS h
    WHERE TRIM(h.BHCMISID) = TRIM(s.BHCMISID)
        AND h.SourceReportingYear =
            s.SourceReportingYear
);


-- B2. Health centers without associated sites

SELECT
    h.SourceReportingYear,
    h.BHCMISID,
    h.GrantNumber,
    h.HealthCenterName
FROM raw.HealthCenterInfo AS h
WHERE NOT EXISTS (
    SELECT 1
    FROM raw.HealthCenterSiteInfo AS s
    WHERE TRIM(s.BHCMISID) = TRIM(h.BHCMISID)
        AND s.SourceReportingYear =
            h.SourceReportingYear
);


-- =========================================================
-- C. CATEGORICAL DATA PROFILING
-- =========================================================

-- C1. Health center categorical profiling

SELECT
    FieldName,
    FieldValue,
    COUNT_BIG(*) AS RecordCount
FROM raw.HealthCenterInfo
CROSS APPLY (
    VALUES
        ('FundingCHC', FundingCHC),
        ('FundingMSAW', FundingMSAW),
        ('FundingHP', FundingHP),
        ('FundingRPH', FundingRPH),
        ('UrbanRuralFlag', UrbanRuralFlag)
) AS Profile(FieldName, FieldValue)
GROUP BY
    FieldName,
    FieldValue
ORDER BY
    FieldName,
    RecordCount DESC;


-- C2. Health center site categorical profiling

SELECT
    FieldName,
    FieldValue,
    COUNT_BIG(*) AS RecordCount
FROM raw.HealthCenterSiteInfo
CROSS APPLY (
    VALUES
        ('SiteType', SiteType),
        ('SiteStatus', SiteStatus),
        ('LocationType', LocationType),
        ('LocationSetting', LocationSetting),
        ('OperationalSchedule', OperationalSchedule),
        ('CalendarSchedule', CalendarSchedule),
        ('SiteOperatedBy', SiteOperatedBy)
) AS Profile(FieldName, FieldValue)
GROUP BY
    FieldName,
    FieldValue
ORDER BY
    FieldName,
    RecordCount DESC;


-- =========================================================
-- D. SITE IDENTIFICATION AND BUSINESS KEY VALIDATION
-- =========================================================

-- D1. Missing site identification fields

SELECT
    SourceReportingYear,
    RawRecordID,
    BHCMISID,
    HealthCenterName,
    SiteName,
    SiteStreetAddress,
    SiteCity,
    SiteState,
    SiteZIPCode
FROM raw.HealthCenterSiteInfo
WHERE NULLIF(TRIM(BHCMISID), '') IS NULL
    OR NULLIF(TRIM(SiteName), '') IS NULL
    OR SourceReportingYear IS NULL;


-- D2. Duplicate candidate site business keys
--
-- Candidate key:
-- Reporting Year + BHCMISID + Site Name
--
-- Purpose:
-- Determine whether this combination uniquely
-- identifies a site within a reporting year.
--
-- Duplicate results require further investigation
-- before establishing a permanent business key.

SELECT
    SourceReportingYear,
    TRIM(BHCMISID) AS BHCMISID,
    TRIM(SiteName) AS SiteName,
    COUNT_BIG(*) AS RecordCount
FROM raw.HealthCenterSiteInfo
WHERE NULLIF(TRIM(BHCMISID), '') IS NOT NULL
    AND NULLIF(TRIM(SiteName), '') IS NOT NULL
    AND SourceReportingYear IS NOT NULL
GROUP BY
    SourceReportingYear,
    TRIM(BHCMISID),
    TRIM(SiteName)
HAVING COUNT_BIG(*) > 1
ORDER BY
    RecordCount DESC,
    BHCMISID,
    SiteName;

-- D3. Investigate repeated site names

SELECT
    RawRecordID,
    SourceReportingYear,
    BHCMISID,
    SiteName,
    SiteType,
    SiteStatus,
    LocationType,
    LocationSetting,
    SiteStreetAddress,
    SiteCity,
    SiteState,
    SiteZIPCode,
    MedicaidNumber,
    TotalWeeklyHoursOfOperation
FROM raw.HealthCenterSiteInfo
WHERE TRIM(BHCMISID) = '05E01058'
    AND TRIM(SiteName) = 'Meridian Health Services Corp'
ORDER BY
    SiteCity,
    SiteStreetAddress;

-- D4. Profile expanded site identifier

WITH SiteProfile AS (
    SELECT
        SourceReportingYear,
        CAST(TRIM(BHCMISID) AS NVARCHAR(50)) AS BHCMISID,
        CAST(TRIM(SiteName) AS NVARCHAR(255)) AS SiteName,
        CAST(TRIM(SiteStreetAddress) AS NVARCHAR(500)) AS SiteStreetAddress,
        CAST(TRIM(SiteCity) AS NVARCHAR(100)) AS SiteCity,
        CAST(TRIM(SiteState) AS NVARCHAR(50)) AS SiteState
    FROM raw.HealthCenterSiteInfo
)
SELECT
    SourceReportingYear,
    BHCMISID,
    SiteName,
    SiteStreetAddress,
    SiteCity,
    SiteState,
    COUNT_BIG(*) AS RecordCount
FROM SiteProfile
GROUP BY
    SourceReportingYear,
    BHCMISID,
    SiteName,
    SiteStreetAddress,
    SiteCity,
    SiteState
HAVING COUNT_BIG(*) > 1
ORDER BY RecordCount DESC;

-- D5. Investigate potential duplicate site records

SELECT *
FROM raw.HealthCenterSiteInfo
WHERE TRIM(BHCMISID) = '083930'
    AND SourceReportingYear = 2025
ORDER BY
    CAST(TRIM(SiteName) AS NVARCHAR(255)),
    CAST(TRIM(SiteStreetAddress) AS NVARCHAR(500)),
    RawRecordID;

-- D6. Investigate remaining potential duplicate sites

SELECT *
FROM raw.HealthCenterSiteInfo
WHERE SourceReportingYear = 2025
    AND (
        (TRIM(BHCMISID) = '09E01144'
            AND TRIM(SiteStreetAddress) = '4137 Verdugo Rd')

        OR (TRIM(BHCMISID) = '041440'
            AND TRIM(SiteStreetAddress) = '460 Industrial Ln')

        OR (TRIM(BHCMISID) = '04E01161'
            AND TRIM(SiteStreetAddress) = '4041 Knight Arnold Rd')

        OR (TRIM(BHCMISID) = '056620'
            AND TRIM(SiteStreetAddress) = '4255 W 63rd St')

        OR (TRIM(BHCMISID) = '056820'
            AND TRIM(SiteStreetAddress) = '7880 Lincole Pl')

        OR (TRIM(BHCMISID) = '076290'
            AND TRIM(SiteStreetAddress) = '5310 S 84th St')
    )
ORDER BY
    CAST(BHCMISID AS NVARCHAR(50)),
    SourceRowNumber;

-- D7. Exact source business record duplicate reconciliation
-- Excludes technical ingestion metadata from comparison.
-- Preserves reporting year as part of the record grain.

;WITH BusinessRecords AS (
    SELECT
        SourceReportingYear,
        BHCMISID,
        GrantNumber,
        HealthCenterName,
        SiteName,
        SiteType,
        SiteStatus,
        LocationType,
        LocationSetting,
        OperationalSchedule,
        CalendarSchedule,
        TotalWeeklyHoursOfOperation,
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
        MedicaidNumber,
        MedicaidPharmNumber,
        DataAsof
    FROM raw.HealthCenterSiteInfo
),
DistinctBusinessRecords AS (
    SELECT DISTINCT *
    FROM BusinessRecords
),
RawCounts AS (
    SELECT
        SourceReportingYear,
        COUNT_BIG(*) AS RawRecordCount
    FROM BusinessRecords
    GROUP BY SourceReportingYear
),
DistinctCounts AS (
    SELECT
        SourceReportingYear,
        COUNT_BIG(*) AS DistinctRecordCount
    FROM DistinctBusinessRecords
    GROUP BY SourceReportingYear
)
SELECT
    r.SourceReportingYear,
    r.RawRecordCount,
    d.DistinctRecordCount,
    r.RawRecordCount - d.DistinctRecordCount
        AS RedundantRecordCount
FROM RawCounts AS r
INNER JOIN DistinctCounts AS d
    ON r.SourceReportingYear = d.SourceReportingYear;

USE HealthcareIntelligenceDB;
GO

-- E1. Health center field length assessment

SELECT
    FieldName,
    MAX(LEN(FieldValue)) AS MaxObservedLength,
    SUM(
        CASE
            WHEN FieldValue IS NULL
                OR TRIM(FieldValue) IN ('', '-', 'N/A')
            THEN 1 ELSE 0
        END
    ) AS MissingOrPlaceholderCount
FROM raw.HealthCenterInfo
CROSS APPLY (
    VALUES
        ('BHCMISID', BHCMISID),
        ('GrantNumber', GrantNumber),
        ('ReportingYear', ReportingYear),
        ('HealthCenterName', HealthCenterName),
        ('HealthCenterStreetAddress', HealthCenterStreetAddress),
        ('HealthCenterOtherAddress', HealthCenterOtherAddress),
        ('HealthCenterCity', HealthCenterCity),
        ('HealthCenterState', HealthCenterState),
        ('HealthCenterZIPCode', HealthCenterZIPCode),
        ('ProjectDirector', ProjectDirector),
        ('ProjectDirectorPhone', ProjectDirectorPhone),
        ('ProjectDirectorPhoneExt', ProjectDirectorPhoneExt),
        ('ProjectDirectorFax', ProjectDirectorFax),
        ('ProjectDirectorEmail', ProjectDirectorEmail),
        ('FundingCHC', FundingCHC),
        ('FundingMSAW', FundingMSAW),
        ('FundingHP', FundingHP),
        ('FundingRPH', FundingRPH),
        ('UrbanRuralFlag', UrbanRuralFlag)
) AS Profile(FieldName, FieldValue)
GROUP BY FieldName
ORDER BY FieldName;

-- E1a. Health center address exceptions

SELECT
    RawRecordID,
    BHCMISID,
    HealthCenterName,
    HealthCenterStreetAddress,
    HealthCenterOtherAddress,
    HealthCenterCity,
    HealthCenterState,
    HealthCenterZIPCode
FROM raw.HealthCenterInfo
WHERE (
    HealthCenterOtherAddress IS NOT NULL
    AND TRIM(HealthCenterOtherAddress)
        NOT IN ('', '-', 'N/A')
)
OR HealthCenterZIPCode IS NULL
OR TRIM(HealthCenterZIPCode) IN ('', '-', 'N/A');

-- E2. Health center site field length assessment

SELECT
    FieldName,
    MAX(LEN(FieldValue)) AS MaxObservedLength,
    SUM(
        CASE
            WHEN FieldValue IS NULL
                OR TRIM(FieldValue) IN ('', '-', 'N/A')
            THEN 1 ELSE 0
        END
    ) AS MissingOrPlaceholderCount
FROM raw.HealthCenterSiteInfo
CROSS APPLY (
    VALUES
        ('BHCMISID', BHCMISID),
        ('GrantNumber', GrantNumber),
        ('HealthCenterName', HealthCenterName),
        ('SiteName', SiteName),
        ('SiteType', SiteType),
        ('SiteStatus', SiteStatus),
        ('LocationType', LocationType),
        ('LocationSetting', LocationSetting),
        ('OperationalSchedule', OperationalSchedule),
        ('CalendarSchedule', CalendarSchedule),
        ('TotalWeeklyHoursOfOperation', TotalWeeklyHoursOfOperation),
        ('ServiceAreaPopulation', ServiceAreaPopulation),
        ('SiteOperatedBy', SiteOperatedBy),
        ('SiteStreetAddress', SiteStreetAddress),
        ('SiteCity', SiteCity),
        ('SiteState', SiteState),
        ('SiteZIPCode', SiteZIPCode),
        ('MailingStreetAddress', MailingStreetAddress),
        ('MailingCity', MailingCity),
        ('MailingState', MailingState),
        ('MailingZIPCode', MailingZIPCode),
        ('MedicaidNumber', MedicaidNumber),
        ('MedicaidPharmNumber', MedicaidPharmNumber),
        ('DataAsof', DataAsof)
) AS Profile(FieldName, FieldValue)
GROUP BY FieldName
ORDER BY FieldName;

-- E3a. Reporting year conversion and consistency

SELECT
    RawRecordID,
    BHCMISID,
    HealthCenterName,
    SourceReportingYear,
    ReportingYear,
    TRY_CONVERT(
        SMALLINT,
        TRIM(ReportingYear)
    ) AS ConvertedReportingYear
FROM raw.HealthCenterInfo
WHERE TRY_CONVERT(
          SMALLINT,
          TRIM(ReportingYear)
      ) IS NULL
    OR SourceReportingYear IS NULL
    OR TRY_CONVERT(
           SMALLINT,
           TRIM(ReportingYear)
       ) <> SourceReportingYear;

-- E3b. Funding flag conversion validation

SELECT
    RawRecordID,
    BHCMISID,
    HealthCenterName,
    FieldName,
    FieldValue
FROM raw.HealthCenterInfo
CROSS APPLY (
    VALUES
        ('FundingCHC', FundingCHC),
        ('FundingMSAW', FundingMSAW),
        ('FundingHP', FundingHP),
        ('FundingRPH', FundingRPH)
) AS Funding(FieldName, FieldValue)
WHERE FieldValue IS NULL
    OR UPPER(TRIM(FieldValue))
        NOT IN ('TRUE', 'FALSE');

-- E4a. Weekly operating hours distribution

;WITH HoursProfile AS (
    SELECT
        SourceReportingYear,
        CASE
            WHEN TotalWeeklyHoursOfOperation IS NULL
                OR TRIM(TotalWeeklyHoursOfOperation)
                    IN ('', '-', 'N/A')
            THEN NULL
            ELSE TRY_CONVERT(
                DECIMAL(18,6),
                TRIM(TotalWeeklyHoursOfOperation)
            )
        END AS WeeklyHours
    FROM raw.HealthCenterSiteInfo
)

SELECT
    SourceReportingYear,
    COUNT_BIG(*) AS TotalRecords,
    COUNT_BIG(WeeklyHours) AS NumericRecords,
    MIN(WeeklyHours) AS MinimumHours,
    MAX(WeeklyHours) AS MaximumHours,
    AVG(WeeklyHours) AS AverageHours,
    SUM(CASE
        WHEN WeeklyHours IS NULL THEN 1
        ELSE 0
    END) AS MissingOrInvalidHours,
    SUM(CASE
        WHEN WeeklyHours = 0 THEN 1
        ELSE 0
    END) AS ZeroHours,
    SUM(CASE
        WHEN WeeklyHours < 0
            OR WeeklyHours > 168 THEN 1
        ELSE 0
    END) AS OutOfRangeHours
FROM HoursProfile
GROUP BY SourceReportingYear;

-- E4b. Weekly operating hours exception investigation
-- Review missing, unusually low and continuous
-- operating hours without modifying source records.

;WITH HoursProfile AS (
    SELECT
        RawRecordID,
        SourceReportingYear,
        BHCMISID,
        HealthCenterName,
        SiteName,
        SiteType,
        SiteStatus,
        LocationType,
        LocationSetting,
        OperationalSchedule,
        CalendarSchedule,
        TotalWeeklyHoursOfOperation,
        TRY_CONVERT(
            DECIMAL(18,6),
            NULLIF(TRIM(TotalWeeklyHoursOfOperation), '')
        ) AS WeeklyHours
    FROM raw.HealthCenterSiteInfo
)

SELECT
    *,
    CASE
        WHEN WeeklyHours IS NULL
            THEN 'Missing or Invalid'
        WHEN WeeklyHours < 0 OR WeeklyHours > 168
            THEN 'Out of Range'
        WHEN WeeklyHours = 0
            THEN 'Zero Hours'
        WHEN WeeklyHours < 1
            THEN 'Unusually Low Hours'
        WHEN WeeklyHours = 168
            THEN 'Continuous Operation'
    END AS ReviewReason
FROM HoursProfile
WHERE WeeklyHours IS NULL
    OR WeeklyHours < 1
    OR WeeklyHours >= 168
ORDER BY
    WeeklyHours,
    BHCMISID,
    SiteName;

-- E5a. Source timestamp distribution

SELECT
    SourceReportingYear,
    TRIM(DataAsof) AS DataAsof,
    COUNT_BIG(*) AS RecordCount
FROM raw.HealthCenterSiteInfo
GROUP BY
    SourceReportingYear,
    TRIM(DataAsof)
ORDER BY
    SourceReportingYear,
    RecordCount DESC;

-- E5b. Source timestamp conversion validation
-- Preserve the source timestamp and UTC offset.
-- Unsupported time zones require investigation.

;WITH TimestampProfile AS (
    SELECT
        RawRecordID,
        SourceReportingYear,
        DataAsof,
        TRIM(DataAsof) AS CleanTimestamp
    FROM raw.HealthCenterSiteInfo
),
ParsedTimestamp AS (
    SELECT
        *,
        RIGHT(CleanTimestamp, 3) AS SourceTimeZone,
        TRY_CONVERT(
            DATETIME2(0),
            LEFT(
                CleanTimestamp,
                CASE
                    WHEN LEN(CleanTimestamp) > 4
                    THEN LEN(CleanTimestamp) - 4
                    ELSE 0
                END
            ),
            101
        ) AS LocalTimestamp
    FROM TimestampProfile
),
ConvertedTimestamp AS (
    SELECT
        *,
        CASE UPPER(SourceTimeZone)
            WHEN 'EST' THEN
                TODATETIMEOFFSET(
                    LocalTimestamp, '-05:00'
                )
            WHEN 'EDT' THEN
                TODATETIMEOFFSET(
                    LocalTimestamp, '-04:00'
                )
            ELSE NULL
        END AS DataAsofConverted
    FROM ParsedTimestamp
)

SELECT
    SourceReportingYear,
    DataAsof,
    SourceTimeZone,
    LocalTimestamp,
    DataAsofConverted,
    SWITCHOFFSET(
        DataAsofConverted, '+00:00'
    ) AS DataAsofUTC,
    COUNT_BIG(*) AS RecordCount
FROM ConvertedTimestamp
GROUP BY
    SourceReportingYear,
    DataAsof,
    SourceTimeZone,
    LocalTimestamp,
    DataAsofConverted;

-- E6a. Weekly operating hours precision validation

;WITH HoursProfile AS (
    SELECT
        RawRecordID,
        SourceReportingYear,
        BHCMISID,
        SiteName,
        TotalWeeklyHoursOfOperation,
        TRY_CONVERT(
            DECIMAL(18,6),
            TRIM(TotalWeeklyHoursOfOperation)
        ) AS OriginalPrecision,
        TRY_CONVERT(
            DECIMAL(7,2),
            TRIM(TotalWeeklyHoursOfOperation)
        ) AS StagingPrecision
    FROM raw.HealthCenterSiteInfo
)

SELECT *
FROM HoursProfile
WHERE OriginalPrecision IS NOT NULL
    AND (
        StagingPrecision IS NULL
        OR OriginalPrecision <> StagingPrecision
    );
-- E6b.1. Health center staging text storage validation
-- Identify values exceeding proposed storage capacity.

SELECT
    FieldName,
    MAX(DATALENGTH(FieldValue) / 2) AS MaxObservedLength,
    ProposedLength,
    COUNT_BIG(*) AS ExceedingRecordCount
FROM raw.HealthCenterInfo
CROSS APPLY (
    VALUES
        ('BHCMISID', BHCMISID, 20),
        ('GrantNumber', GrantNumber, 20),
        ('HealthCenterName', HealthCenterName, 200),
        ('HealthCenterStreetAddress', HealthCenterStreetAddress, 200),
        ('HealthCenterOtherAddress', HealthCenterOtherAddress, 100),
        ('HealthCenterCity', HealthCenterCity, 100),
        ('HealthCenterState', HealthCenterState, 2),
        ('HealthCenterZIPCode', HealthCenterZIPCode, 15),
        ('ProjectDirector', ProjectDirector, 100),
        ('ProjectDirectorEmail', ProjectDirectorEmail, 254),
        ('ProjectDirectorPhone', ProjectDirectorPhone, 30),
        ('ProjectDirectorPhoneExt', ProjectDirectorPhoneExt, 20),
        ('ProjectDirectorFax', ProjectDirectorFax, 30),
        ('UrbanRuralFlag', UrbanRuralFlag, 100)
) AS Profile(FieldName, FieldValue, ProposedLength)
WHERE DATALENGTH(FieldValue) / 2 > ProposedLength
GROUP BY
    FieldName,
    ProposedLength;

-- E6b.2. Health center site staging text storage validation
-- Identify values exceeding proposed storage capacity.

SELECT
    FieldName,
    MAX(DATALENGTH(FieldValue) / 2) AS MaxObservedLength,
    ProposedLength,
    COUNT_BIG(*) AS ExceedingRecordCount
FROM raw.HealthCenterSiteInfo
CROSS APPLY (
    VALUES
        ('BHCMISID', BHCMISID, 20),
        ('GrantNumber', GrantNumber, 20),
        ('HealthCenterName', HealthCenterName, 200),
        ('SiteName', SiteName, 200),
        ('SiteType', SiteType, 100),
        ('SiteStatus', SiteStatus, 100),
        ('LocationType', LocationType, 100),
        ('LocationSetting', LocationSetting, 100),
        ('OperationalSchedule', OperationalSchedule, 100),
        ('CalendarSchedule', CalendarSchedule, 100),
        ('ServiceAreaPopulation', ServiceAreaPopulation, 100),
        ('SiteOperatedBy', SiteOperatedBy, 100),
        ('SiteStreetAddress', SiteStreetAddress, 200),
        ('SiteCity', SiteCity, 100),
        ('SiteState', SiteState, 2),
        ('SiteZIPCode', SiteZIPCode, 15),
        ('MailingStreetAddress', MailingStreetAddress, 200),
        ('MailingCity', MailingCity, 100),
        ('MailingState', MailingState, 2),
        ('MailingZIPCode', MailingZIPCode, 15),
        ('MedicaidNumber', MedicaidNumber, 100),
        ('MedicaidPharmNumber', MedicaidPharmNumber, 100)
) AS Profile(FieldName, FieldValue, ProposedLength)
WHERE DATALENGTH(FieldValue) / 2 > ProposedLength
GROUP BY
    FieldName,
    ProposedLength;
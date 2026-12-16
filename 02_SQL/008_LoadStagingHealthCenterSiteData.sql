USE HealthcareIntelligenceDB;
GO

-- =====================================================
-- 008: Load Staging Health Center Site Data
-- B1. Business record deduplication preview
-- Preserve all raw records.
-- Exclude redundant business records from staging.
-- =====================================================

;WITH RankedBusinessRecords AS
(
    SELECT
        r.*,

        ROW_NUMBER() OVER
        (
            PARTITION BY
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
            ORDER BY RawRecordID
        ) AS DuplicateRank

    FROM raw.HealthCenterSiteInfo r
)

SELECT
    SourceReportingYear,
    COUNT_BIG(*) AS RawRecordCount,

    SUM(
        CONVERT(BIGINT,
            CASE WHEN DuplicateRank = 1
                THEN 1 ELSE 0
            END
        )
    ) AS RetainedRecordCount,

    SUM(
        CONVERT(BIGINT,
            CASE WHEN DuplicateRank > 1
                THEN 1 ELSE 0
            END
        )
    ) AS ExcludedDuplicateCount

FROM RankedBusinessRecords
GROUP BY SourceReportingYear;

-- =====================================================
-- B2. Duplicate record lineage preview
-- Map excluded records to retained source records.
-- Read-only validation before audit persistence.
-- =====================================================

;WITH RankedBusinessRecords AS
(
    SELECT
        r.*,

        FIRST_VALUE(RawRecordID) OVER
        (
            PARTITION BY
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
            ORDER BY RawRecordID
        ) AS RetainedRawRecordID

    FROM raw.HealthCenterSiteInfo r
)

SELECT
    SourceReportingYear,
    LoadBatchID,
    BHCMISID,
    GrantNumber,
    HealthCenterName,
    SiteName,
    SiteStreetAddress,
    SiteCity,
    SiteState,
    LocationType,

    RetainedRawRecordID,
    RawRecordID AS ExcludedRawRecordID,
    SourceFileName,
    SourceWorksheet,
    SourceRowNumber AS ExcludedSourceRowNumber,

    'Redundant source business record'
        AS ExclusionReason

FROM RankedBusinessRecords

WHERE RawRecordID <> RetainedRawRecordID

ORDER BY
    BHCMISID,
    SiteName,
    RetainedRawRecordID,
    ExcludedRawRecordID;

-- =====================================================
-- B3a. Create duplicate exclusion audit table
-- Preserve retained and excluded source record lineage.
-- =====================================================

IF OBJECT_ID(
    'audit.HealthCenterSiteDuplicateExclusion',
    'U'
) IS NULL
BEGIN

    CREATE TABLE audit.HealthCenterSiteDuplicateExclusion
    (
        DuplicateExclusionID BIGINT IDENTITY(1,1) NOT NULL,
        SourceReportingYear SMALLINT NOT NULL,
        LoadBatchID UNIQUEIDENTIFIER NOT NULL,

        RetainedRawRecordID BIGINT NOT NULL,
        ExcludedRawRecordID BIGINT NOT NULL,

        ExclusionReason NVARCHAR(200) NOT NULL,
        RuleVersion NVARCHAR(20) NOT NULL,

        ExcludedAtUTC DATETIME2(3) NOT NULL
            CONSTRAINT DF_HCSDE_ExcludedAtUTC
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_HCSDE
            PRIMARY KEY (DuplicateExclusionID),

        CONSTRAINT UQ_HCSDE_ExcludedRawRecord
            UNIQUE (ExcludedRawRecordID),

        CONSTRAINT FK_HCSDE_RetainedRawRecord
            FOREIGN KEY (RetainedRawRecordID)
            REFERENCES raw.HealthCenterSiteInfo (RawRecordID),

        CONSTRAINT FK_HCSDE_ExcludedRawRecord
            FOREIGN KEY (ExcludedRawRecordID)
            REFERENCES raw.HealthCenterSiteInfo (RawRecordID),

        CONSTRAINT CK_HCSDE_DifferentRawRecords
            CHECK (
                RetainedRawRecordID <> ExcludedRawRecordID
            )
    );

END;
GO

-- B3b. Validate duplicate exclusion audit table

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'audit'
    AND TABLE_NAME = 'HealthCenterSiteDuplicateExclusion'
ORDER BY ORDINAL_POSITION;

-- =====================================================
-- B3c. Validate duplicate exclusion audit constraints
-- =====================================================

SELECT
    SCHEMA_NAME(t.schema_id) AS SchemaName,
    t.name AS TableName,
    o.name AS ConstraintName,
    o.type_desc AS ConstraintType
FROM sys.objects o
INNER JOIN sys.tables t
    ON o.parent_object_id = t.object_id
WHERE SCHEMA_NAME(t.schema_id) = 'audit'
    AND t.name = 'HealthCenterSiteDuplicateExclusion'
    AND o.type IN ('PK', 'UQ', 'F', 'C', 'D')
ORDER BY
    o.type_desc,
    o.name;

-- =====================================================
-- B4a. Health center site transformation preview
-- Retain distinct source business records.
-- Standardize missing values and convert data types.
-- Read-only validation before staging insertion.
-- =====================================================

;WITH RankedBusinessRecords AS
(
    SELECT
        r.*,

        ROW_NUMBER() OVER
        (
            PARTITION BY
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
            ORDER BY RawRecordID
        ) AS BusinessRecordRank

    FROM raw.HealthCenterSiteInfo r
),

CleanedRecords AS
(
    SELECT
        RawRecordID,
        SourceReportingYear,
        LoadBatchID,

        TRIM(BHCMISID) AS BHCMISID,
        TRIM(GrantNumber) AS GrantNumber,
        TRIM(HealthCenterName) AS HealthCenterName,
        TRIM(SiteName) AS SiteName,
        TRIM(SiteType) AS SiteType,
        TRIM(SiteStatus) AS SiteStatus,
        TRIM(LocationType) AS LocationType,
        TRIM(LocationSetting) AS LocationSetting,
        TRIM(OperationalSchedule) AS OperationalSchedule,
        TRIM(CalendarSchedule) AS CalendarSchedule,
        TRIM(TotalWeeklyHoursOfOperation)
            AS TotalWeeklyHoursOfOperation,
        TRIM(ServiceAreaPopulation) AS ServiceAreaPopulation,
        TRIM(SiteOperatedBy) AS SiteOperatedBy,
        TRIM(SiteStreetAddress) AS SiteStreetAddress,
        TRIM(SiteCity) AS SiteCity,
        TRIM(SiteState) AS SiteState,
        TRIM(SiteZIPCode) AS SiteZIPCode,
        TRIM(MailingStreetAddress) AS MailingStreetAddress,
        TRIM(MailingCity) AS MailingCity,
        TRIM(MailingState) AS MailingState,
        TRIM(MailingZIPCode) AS MailingZIPCode,
        TRIM(MedicaidNumber) AS MedicaidNumber,
        TRIM(MedicaidPharmNumber) AS MedicaidPharmNumber,
        TRIM(DataAsof) AS DataAsof

    FROM RankedBusinessRecords
    WHERE BusinessRecordRank = 1
)

, TransformedRecords AS
(
    SELECT

    -- Source lineage
    RawRecordID,
    SourceReportingYear,
    LoadBatchID,

    -- Business identifiers
    NULLIF(NULLIF(NULLIF(BHCMISID, ''), '-'), 'N/A')
        AS BHCMISID,

    NULLIF(NULLIF(NULLIF(GrantNumber, ''), '-'), 'N/A')
        AS GrantNumber,

    NULLIF(NULLIF(NULLIF(HealthCenterName, ''), '-'), 'N/A')
        AS HealthCenterName,

    NULLIF(NULLIF(NULLIF(SiteName, ''), '-'), 'N/A')
        AS SiteName,

    -- Site classification
    NULLIF(NULLIF(NULLIF(SiteType, ''), '-'), 'N/A')
        AS SiteType,

    NULLIF(NULLIF(NULLIF(SiteStatus, ''), '-'), 'N/A')
        AS SiteStatus,

    NULLIF(NULLIF(NULLIF(LocationType, ''), '-'), 'N/A')
        AS LocationType,

    NULLIF(NULLIF(NULLIF(LocationSetting, ''), '-'), 'N/A')
        AS LocationSetting,

    -- Operational characteristics
    NULLIF(NULLIF(NULLIF(OperationalSchedule, ''), '-'), 'N/A')
        AS OperationalSchedule,

    NULLIF(NULLIF(NULLIF(CalendarSchedule, ''), '-'), 'N/A')
        AS CalendarSchedule,

    TRY_CONVERT(
        DECIMAL(7,2),
        NULLIF(
            NULLIF(
                NULLIF(TotalWeeklyHoursOfOperation, ''),
                '-'
            ),
            'N/A'
        )
    ) AS TotalWeeklyHoursOfOperation,

    NULLIF(NULLIF(NULLIF(ServiceAreaPopulation, ''), '-'), 'N/A')
        AS ServiceAreaPopulation,

    NULLIF(NULLIF(NULLIF(SiteOperatedBy, ''), '-'), 'N/A')
        AS SiteOperatedBy,

    -- Physical site address
    NULLIF(NULLIF(NULLIF(SiteStreetAddress, ''), '-'), 'N/A')
        AS SiteStreetAddress,

    NULLIF(NULLIF(NULLIF(SiteCity, ''), '-'), 'N/A')
        AS SiteCity,

    NULLIF(NULLIF(NULLIF(SiteState, ''), '-'), 'N/A')
        AS SiteState,

    NULLIF(NULLIF(NULLIF(SiteZIPCode, ''), '-'), 'N/A')
        AS SiteZIPCode,

    -- Mailing address
    NULLIF(NULLIF(NULLIF(MailingStreetAddress, ''), '-'), 'N/A')
        AS MailingStreetAddress,

    NULLIF(NULLIF(NULLIF(MailingCity, ''), '-'), 'N/A')
        AS MailingCity,

    NULLIF(NULLIF(NULLIF(MailingState, ''), '-'), 'N/A')
        AS MailingState,

    NULLIF(NULLIF(NULLIF(MailingZIPCode, ''), '-'), 'N/A')
        AS MailingZIPCode,

    -- Medicaid identifiers
    NULLIF(NULLIF(NULLIF(MedicaidNumber, ''), '-'), 'N/A')
        AS MedicaidNumber,

    NULLIF(NULLIF(NULLIF(MedicaidPharmNumber, ''), '-'), 'N/A')
        AS MedicaidPharmNumber,

    -- Source reporting timestamp
    CASE
        WHEN RIGHT(DataAsof, 4) = ' EST'
        THEN TODATETIMEOFFSET(
            TRY_CONVERT(
                DATETIME2(0),
                LEFT(DataAsof, LEN(DataAsof) - 4),
                101
            ),
            '-05:00'
        )

        WHEN RIGHT(DataAsof, 4) = ' EDT'
        THEN TODATETIMEOFFSET(
            TRY_CONVERT(
                DATETIME2(0),
                LEFT(DataAsof, LEN(DataAsof) - 4),
                101
            ),
            '-04:00'
        )

        ELSE NULL
    END AS DataAsof

    FROM CleanedRecords
)

SELECT
    COUNT_BIG(*) AS RetainedRecordCount,

    COUNT_BIG(CASE
        WHEN BHCMISID IS NULL THEN 1
    END) AS MissingBHCMISID,

    COUNT_BIG(CASE
        WHEN HealthCenterName IS NULL THEN 1
    END) AS MissingHealthCenterName,

    COUNT_BIG(CASE
        WHEN SiteName IS NULL THEN 1
    END) AS MissingSiteName,

    COUNT_BIG(CASE
        WHEN TotalWeeklyHoursOfOperation IS NULL THEN 1
    END) AS NullWeeklyHours,

    COUNT_BIG(CASE
        WHEN TotalWeeklyHoursOfOperation < 0
          OR TotalWeeklyHoursOfOperation > 168
        THEN 1
    END) AS InvalidWeeklyHours,

    COUNT_BIG(CASE
        WHEN DataAsof IS NULL THEN 1
    END) AS NullDataAsof

FROM TransformedRecords
OPTION (MAXDOP 1);

-- =====================================================
-- B5. Persist duplicate exclusion audit
-- Preserve lineage between retained and excluded
-- source business records.
--
-- Rule version: 1.0
-- Retention rule: Lowest RawRecordID
-- =====================================================

;WITH RankedBusinessRecords AS
(
    SELECT
        r.*,

        FIRST_VALUE(RawRecordID) OVER
        (
            PARTITION BY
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
            ORDER BY RawRecordID
        ) AS RetainedRawRecordID

    FROM raw.HealthCenterSiteInfo r
)

INSERT INTO audit.HealthCenterSiteDuplicateExclusion
(
    SourceReportingYear,
    LoadBatchID,
    RetainedRawRecordID,
    ExcludedRawRecordID,
    ExclusionReason,
    RuleVersion
)

SELECT
    r.SourceReportingYear,
    r.LoadBatchID,
    r.RetainedRawRecordID,
    r.RawRecordID,
    'Redundant source business record',
    '1.0'

FROM RankedBusinessRecords r

WHERE r.RawRecordID <> r.RetainedRawRecordID

    AND NOT EXISTS
    (
        SELECT 1
        FROM audit.HealthCenterSiteDuplicateExclusion a
        WHERE a.ExcludedRawRecordID = r.RawRecordID
    )

OPTION (MAXDOP 1);

GO

-- =====================================================
-- B5a. Validate persisted duplicate exclusions
-- =====================================================

SELECT
    SourceReportingYear,
    RuleVersion,
    COUNT_BIG(*) AS ExcludedRecordCount,
    COUNT_BIG(DISTINCT RetainedRawRecordID)
        AS AffectedRetainedRecords,
    COUNT_BIG(DISTINCT ExcludedRawRecordID)
        AS DistinctExcludedRecords
FROM audit.HealthCenterSiteDuplicateExclusion
GROUP BY
    SourceReportingYear,
    RuleVersion;

-- Review individual exclusion records

SELECT *
FROM audit.HealthCenterSiteDuplicateExclusion
ORDER BY
    RetainedRawRecordID,
    ExcludedRawRecordID;

-- =====================================================
-- B6b. Load health center site staging records
-- Apply validated transformation rules.
-- Exclude audited redundant source records.
-- Prevent repeated insertion of existing raw records.
--
-- Deduplication rule version: 1.0
-- =====================================================

;WITH EligibleRecords AS
(
    SELECT r.*
    FROM raw.HealthCenterSiteInfo r

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM audit.HealthCenterSiteDuplicateExclusion a
        WHERE a.ExcludedRawRecordID = r.RawRecordID
            AND a.SourceReportingYear = r.SourceReportingYear
            AND a.RuleVersion = '1.0'
    )

    AND NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterSiteInfo s
        WHERE s.RawRecordID = r.RawRecordID
    )
),

CleanedRecords AS
(
    SELECT
        RawRecordID,
        SourceReportingYear,
        LoadBatchID,

        TRIM(BHCMISID) AS BHCMISID,
        TRIM(GrantNumber) AS GrantNumber,
        TRIM(HealthCenterName) AS HealthCenterName,
        TRIM(SiteName) AS SiteName,
        TRIM(SiteType) AS SiteType,
        TRIM(SiteStatus) AS SiteStatus,
        TRIM(LocationType) AS LocationType,
        TRIM(LocationSetting) AS LocationSetting,
        TRIM(OperationalSchedule) AS OperationalSchedule,
        TRIM(CalendarSchedule) AS CalendarSchedule,
        TRIM(TotalWeeklyHoursOfOperation)
            AS TotalWeeklyHoursOfOperation,
        TRIM(ServiceAreaPopulation) AS ServiceAreaPopulation,
        TRIM(SiteOperatedBy) AS SiteOperatedBy,
        TRIM(SiteStreetAddress) AS SiteStreetAddress,
        TRIM(SiteCity) AS SiteCity,
        TRIM(SiteState) AS SiteState,
        TRIM(SiteZIPCode) AS SiteZIPCode,
        TRIM(MailingStreetAddress) AS MailingStreetAddress,
        TRIM(MailingCity) AS MailingCity,
        TRIM(MailingState) AS MailingState,
        TRIM(MailingZIPCode) AS MailingZIPCode,
        TRIM(MedicaidNumber) AS MedicaidNumber,
        TRIM(MedicaidPharmNumber) AS MedicaidPharmNumber,
        TRIM(DataAsof) AS DataAsof

    FROM EligibleRecords
)

INSERT INTO stg.HealthCenterSiteInfo
(
    RawRecordID,
    SourceReportingYear,
    LoadBatchID,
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
)

SELECT

    -- Source lineage

    RawRecordID,
    SourceReportingYear,
    LoadBatchID,

    -- Business identifiers

    NULLIF(NULLIF(NULLIF(BHCMISID, ''), '-'), 'N/A')
        AS BHCMISID,

    NULLIF(NULLIF(NULLIF(GrantNumber, ''), '-'), 'N/A')
        AS GrantNumber,

    NULLIF(NULLIF(NULLIF(HealthCenterName, ''), '-'), 'N/A')
        AS HealthCenterName,

    NULLIF(NULLIF(NULLIF(SiteName, ''), '-'), 'N/A')
        AS SiteName,

    -- Site classifications

    NULLIF(NULLIF(NULLIF(SiteType, ''), '-'), 'N/A')
        AS SiteType,

    NULLIF(NULLIF(NULLIF(SiteStatus, ''), '-'), 'N/A')
        AS SiteStatus,

    NULLIF(NULLIF(NULLIF(LocationType, ''), '-'), 'N/A')
        AS LocationType,

    NULLIF(NULLIF(NULLIF(LocationSetting, ''), '-'), 'N/A')
        AS LocationSetting,

    -- Operational characteristics

    NULLIF(NULLIF(NULLIF(OperationalSchedule, ''), '-'), 'N/A')
        AS OperationalSchedule,

    NULLIF(NULLIF(NULLIF(CalendarSchedule, ''), '-'), 'N/A')
        AS CalendarSchedule,

    TRY_CONVERT(
        DECIMAL(7,2),
        NULLIF(
            NULLIF(
                NULLIF(TotalWeeklyHoursOfOperation, ''),
                '-'
            ),
            'N/A'
        )
    ) AS TotalWeeklyHoursOfOperation,

    NULLIF(NULLIF(NULLIF(ServiceAreaPopulation, ''), '-'), 'N/A')
        AS ServiceAreaPopulation,

    NULLIF(NULLIF(NULLIF(SiteOperatedBy, ''), '-'), 'N/A')
        AS SiteOperatedBy,

    -- Physical site address

    NULLIF(NULLIF(NULLIF(SiteStreetAddress, ''), '-'), 'N/A')
        AS SiteStreetAddress,

    NULLIF(NULLIF(NULLIF(SiteCity, ''), '-'), 'N/A')
        AS SiteCity,

    NULLIF(NULLIF(NULLIF(SiteState, ''), '-'), 'N/A')
        AS SiteState,

    NULLIF(NULLIF(NULLIF(SiteZIPCode, ''), '-'), 'N/A')
        AS SiteZIPCode,

    -- Mailing address

    NULLIF(NULLIF(NULLIF(MailingStreetAddress, ''), '-'), 'N/A')
        AS MailingStreetAddress,

    NULLIF(NULLIF(NULLIF(MailingCity, ''), '-'), 'N/A')
        AS MailingCity,

    NULLIF(NULLIF(NULLIF(MailingState, ''), '-'), 'N/A')
        AS MailingState,

    NULLIF(NULLIF(NULLIF(MailingZIPCode, ''), '-'), 'N/A')
        AS MailingZIPCode,

    -- Medicaid identifiers

    NULLIF(NULLIF(NULLIF(MedicaidNumber, ''), '-'), 'N/A')
        AS MedicaidNumber,

    NULLIF(NULLIF(NULLIF(MedicaidPharmNumber, ''), '-'), 'N/A')
        AS MedicaidPharmNumber,

    -- Source reporting timestamp

    CASE
        WHEN RIGHT(DataAsof, 4) = ' EST'
        THEN TODATETIMEOFFSET(
            TRY_CONVERT(
                DATETIME2(0),
                LEFT(DataAsof, LEN(DataAsof) - 4),
                101
            ),
            '-05:00'
        )

        WHEN RIGHT(DataAsof, 4) = ' EDT'
        THEN TODATETIMEOFFSET(
            TRY_CONVERT(
                DATETIME2(0),
                LEFT(DataAsof, LEN(DataAsof) - 4),
                101
            ),
            '-04:00'
        )

        ELSE NULL
    END AS DataAsof

FROM CleanedRecords

OPTION (MAXDOP 1);

SELECT @@ROWCOUNT AS InsertedRecordCount;

GO

-- =====================================================
-- B7a. Post-load record reconciliation
-- Validate raw, staging and audit population counts.
-- =====================================================

;WITH RawCounts AS
(
    SELECT
        SourceReportingYear,
        COUNT_BIG(*) AS RawRecordCount
    FROM raw.HealthCenterSiteInfo
    GROUP BY SourceReportingYear
),

StagingCounts AS
(
    SELECT
        SourceReportingYear,
        COUNT_BIG(*) AS StagingRecordCount
    FROM stg.HealthCenterSiteInfo
    GROUP BY SourceReportingYear
),

AuditCounts AS
(
    SELECT
        SourceReportingYear,
        COUNT_BIG(*) AS ExcludedRecordCount
    FROM audit.HealthCenterSiteDuplicateExclusion
    WHERE RuleVersion = '1.0'
    GROUP BY SourceReportingYear
)

SELECT
    r.SourceReportingYear,
    r.RawRecordCount,

    COALESCE(a.ExcludedRecordCount, 0)
        AS ExcludedRecordCount,

    r.RawRecordCount
        - COALESCE(a.ExcludedRecordCount, 0)
        AS ExpectedStagingCount,

    COALESCE(s.StagingRecordCount, 0)
        AS ActualStagingCount,

    r.RawRecordCount
        - COALESCE(a.ExcludedRecordCount, 0)
        - COALESCE(s.StagingRecordCount, 0)
        AS RecordVariance,

    CASE
        WHEN r.RawRecordCount
            - COALESCE(a.ExcludedRecordCount, 0)
            = COALESCE(s.StagingRecordCount, 0)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ReconciliationStatus

FROM RawCounts r

LEFT JOIN StagingCounts s
    ON r.SourceReportingYear = s.SourceReportingYear

LEFT JOIN AuditCounts a
    ON r.SourceReportingYear = a.SourceReportingYear;

GO

-- =====================================================
-- B7b. Record-level lineage validation
-- Validate individual record disposition and lineage.
-- =====================================================

SELECT
    r.SourceReportingYear,

    COUNT_BIG(*) AS RawRecordCount,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NOT NULL
         AND a.ExcludedRawRecordID IS NULL
        THEN 1
    END) AS StagedOnly,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NULL
         AND a.ExcludedRawRecordID IS NOT NULL
        THEN 1
    END) AS ExcludedOnly,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NOT NULL
         AND a.ExcludedRawRecordID IS NOT NULL
        THEN 1
    END) AS StagedAndExcluded,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NULL
         AND a.ExcludedRawRecordID IS NULL
        THEN 1
    END) AS UnaccountedRecords,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NOT NULL
         AND (
                s.LoadBatchID <> r.LoadBatchID
             OR s.SourceReportingYear <> r.SourceReportingYear
         )
        THEN 1
    END) AS StagingLineageMismatches

FROM raw.HealthCenterSiteInfo r

LEFT JOIN stg.HealthCenterSiteInfo s
    ON r.RawRecordID = s.RawRecordID

LEFT JOIN audit.HealthCenterSiteDuplicateExclusion a
    ON r.RawRecordID = a.ExcludedRawRecordID
    AND a.RuleVersion = '1.0'

GROUP BY r.SourceReportingYear;

-- Validate retained records referenced by the audit

SELECT
    COUNT_BIG(*) AS AuditedExclusions,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NOT NULL
        THEN 1
    END) AS MatchedRetainedRecords,

    COUNT_BIG(CASE
        WHEN s.RawRecordID IS NULL
        THEN 1
    END) AS MissingRetainedRecords

FROM audit.HealthCenterSiteDuplicateExclusion a

LEFT JOIN stg.HealthCenterSiteInfo s
    ON a.RetainedRawRecordID = s.RawRecordID
    AND a.SourceReportingYear = s.SourceReportingYear

WHERE a.RuleVersion = '1.0';

GO

-- =====================================================
-- B7c. Post-load data quality validation
-- Validate persisted staging records against
-- established data quality and business rules.
-- =====================================================

SELECT
    s.SourceReportingYear,

    COUNT_BIG(*) AS StagingRecordCount,

    COUNT_BIG(DISTINCT s.RawRecordID)
        AS DistinctRawRecords,

    COUNT_BIG(CASE
        WHEN NULLIF(TRIM(s.BHCMISID), '') IS NULL
        THEN 1
    END) AS MissingBHCMISID,

    COUNT_BIG(CASE
        WHEN NULLIF(TRIM(s.HealthCenterName), '') IS NULL
        THEN 1
    END) AS MissingHealthCenterName,

    COUNT_BIG(CASE
        WHEN NULLIF(TRIM(s.SiteName), '') IS NULL
        THEN 1
    END) AS MissingSiteName,

    COUNT_BIG(CASE
        WHEN s.TotalWeeklyHoursOfOperation IS NULL
        THEN 1
    END) AS NullWeeklyHours,

    COUNT_BIG(CASE
        WHEN s.TotalWeeklyHoursOfOperation < 0
          OR s.TotalWeeklyHoursOfOperation > 168
        THEN 1
    END) AS InvalidWeeklyHours,

    COUNT_BIG(CASE
        WHEN s.DataAsof IS NULL
        THEN 1
    END) AS NullDataAsof,

    COUNT_BIG(CASE
        WHEN h.StagingRecordID IS NULL
        THEN 1
    END) AS UnmatchedParentRecords

FROM stg.HealthCenterSiteInfo s

LEFT JOIN stg.HealthCenterInfo h
    ON s.SourceReportingYear = h.SourceReportingYear
    AND s.BHCMISID = h.BHCMISID

GROUP BY s.SourceReportingYear;

GO

-- =====================================================
-- B7d. Post-rerun population verification
-- Execute after rerunning B5 and B6b.
-- Confirm population counts remain unchanged.
-- =====================================================

SELECT
    'Raw site records' AS Population,
    COUNT_BIG(*) AS ActualCount,
    16675 AS ExpectedCount,
    CASE
        WHEN COUNT_BIG(*) = 16675 THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus
FROM raw.HealthCenterSiteInfo
WHERE SourceReportingYear = 2025

UNION ALL

SELECT
    'Audited duplicate exclusions',
    COUNT_BIG(*),
    14,
    CASE
        WHEN COUNT_BIG(*) = 14 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM audit.HealthCenterSiteDuplicateExclusion
WHERE SourceReportingYear = 2025
    AND RuleVersion = '1.0'

UNION ALL

SELECT
    'Staged site records',
    COUNT_BIG(*),
    16661,
    CASE
        WHEN COUNT_BIG(*) = 16661 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM stg.HealthCenterSiteInfo
WHERE SourceReportingYear = 2025;

GO
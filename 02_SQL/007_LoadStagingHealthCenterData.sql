USE HealthcareIntelligenceDB;
GO

-- =====================================================
-- 007: Load Staging Health Center Data
-- A1. Health center transformation preview
-- Read-only validation before staging insertion
-- =====================================================

SELECT TOP (100)
    RawRecordID,
    SourceReportingYear,
    LoadBatchID,

    -- Business identifiers
    TRIM(BHCMISID) AS BHCMISID,
    TRIM(GrantNumber) AS GrantNumber,
    TRY_CONVERT(SMALLINT, TRIM(ReportingYear))
        AS ReportingYear,

    -- Organization information
    TRIM(HealthCenterName) AS HealthCenterName,

    -- Address information
    TRIM(HealthCenterStreetAddress)
        AS HealthCenterStreetAddress,

    CASE
        WHEN TRIM(HealthCenterOtherAddress)
            IN ('', '-', 'N/A') THEN NULL
        ELSE TRIM(HealthCenterOtherAddress)
    END AS HealthCenterOtherAddress,

    TRIM(HealthCenterCity) AS HealthCenterCity,
    UPPER(TRIM(HealthCenterState))
        AS HealthCenterState,

    CASE
        WHEN TRIM(HealthCenterZIPCode)
            IN ('', '-', 'N/A') THEN NULL
        ELSE TRIM(HealthCenterZIPCode)
    END AS HealthCenterZIPCode,

    -- Project director information
    TRIM(ProjectDirector) AS ProjectDirector,
    TRIM(ProjectDirectorEmail) AS ProjectDirectorEmail,
    TRIM(ProjectDirectorPhone) AS ProjectDirectorPhone,

    CASE
        WHEN TRIM(ProjectDirectorPhoneExt)
            IN ('', '-', 'N/A') THEN NULL
        ELSE TRIM(ProjectDirectorPhoneExt)
    END AS ProjectDirectorPhoneExt,

    CASE
        WHEN TRIM(ProjectDirectorFax)
            IN ('', '-', 'N/A') THEN NULL
        ELSE TRIM(ProjectDirectorFax)
    END AS ProjectDirectorFax,

    -- Funding indicators
    TRY_CONVERT(BIT, TRIM(FundingCHC)) AS FundingCHC,
    TRY_CONVERT(BIT, TRIM(FundingMSAW)) AS FundingMSAW,
    TRY_CONVERT(BIT, TRIM(FundingHP)) AS FundingHP,
    TRY_CONVERT(BIT, TRIM(FundingRPH)) AS FundingRPH,

    -- Geographic classification
    TRIM(UrbanRuralFlag) AS UrbanRuralFlag

FROM raw.HealthCenterInfo
ORDER BY RawRecordID;

-- =====================================================
-- A2. Health center staging load
-- Transactional, repeat-load-safe insertion
-- =====================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @InsertedRecords INT;

BEGIN TRY

    BEGIN TRANSACTION;

    INSERT INTO stg.HealthCenterInfo
    (
        RawRecordID,
        SourceReportingYear,
        LoadBatchID,
        BHCMISID,
        GrantNumber,
        ReportingYear,
        HealthCenterName,
        HealthCenterStreetAddress,
        HealthCenterOtherAddress,
        HealthCenterCity,
        HealthCenterState,
        HealthCenterZIPCode,
        ProjectDirector,
        ProjectDirectorEmail,
        ProjectDirectorPhone,
        ProjectDirectorPhoneExt,
        ProjectDirectorFax,
        FundingCHC,
        FundingMSAW,
        FundingHP,
        FundingRPH,
        UrbanRuralFlag
    )
    SELECT
        r.RawRecordID,
        r.SourceReportingYear,
        r.LoadBatchID,

        TRIM(r.BHCMISID),
        TRIM(r.GrantNumber),

        TRY_CONVERT(
            SMALLINT,
            TRIM(r.ReportingYear)
        ),

        TRIM(r.HealthCenterName),
        TRIM(r.HealthCenterStreetAddress),

        CASE
            WHEN TRIM(r.HealthCenterOtherAddress)
                IN ('', '-', 'N/A') THEN NULL
            ELSE TRIM(r.HealthCenterOtherAddress)
        END,

        TRIM(r.HealthCenterCity),
        UPPER(TRIM(r.HealthCenterState)),

        CASE
            WHEN TRIM(r.HealthCenterZIPCode)
                IN ('', '-', 'N/A') THEN NULL
            ELSE TRIM(r.HealthCenterZIPCode)
        END,

        TRIM(r.ProjectDirector),
        TRIM(r.ProjectDirectorEmail),
        TRIM(r.ProjectDirectorPhone),

        CASE
            WHEN TRIM(r.ProjectDirectorPhoneExt)
                IN ('', '-', 'N/A') THEN NULL
            ELSE TRIM(r.ProjectDirectorPhoneExt)
        END,

        CASE
            WHEN TRIM(r.ProjectDirectorFax)
                IN ('', '-', 'N/A') THEN NULL
            ELSE TRIM(r.ProjectDirectorFax)
        END,

        TRY_CONVERT(BIT, TRIM(r.FundingCHC)),
        TRY_CONVERT(BIT, TRIM(r.FundingMSAW)),
        TRY_CONVERT(BIT, TRIM(r.FundingHP)),
        TRY_CONVERT(BIT, TRIM(r.FundingRPH)),

        TRIM(r.UrbanRuralFlag)

    FROM raw.HealthCenterInfo r

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM stg.HealthCenterInfo s
            WITH (UPDLOCK, HOLDLOCK)
        WHERE s.RawRecordID = r.RawRecordID
    );

    SET @InsertedRecords = @@ROWCOUNT;

    COMMIT TRANSACTION;

    SELECT
        'HealthCenterInfo' AS TableName,
        'Success' AS LoadStatus,
        @InsertedRecords AS InsertedRecords,
        SYSUTCDATETIME() AS CompletedAtUTC;

END TRY

BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;

USE HealthcareIntelligenceDB;
GO

-- =====================================================
-- A4. Post-load data integrity validation
-- Validate lineage, business identifiers, conversions
-- and required field population.
-- =====================================================

SELECT
    'Raw records missing from staging' AS ValidationCheck,
    COUNT_BIG(*) AS ExceptionCount
FROM raw.HealthCenterInfo r
WHERE NOT EXISTS
(
    SELECT 1
    FROM stg.HealthCenterInfo s
    WHERE s.RawRecordID = r.RawRecordID
)

UNION ALL

SELECT
    'Staging records missing from raw',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo s
WHERE NOT EXISTS
(
    SELECT 1
    FROM raw.HealthCenterInfo r
    WHERE r.RawRecordID = s.RawRecordID
)

UNION ALL

SELECT
    'Business identifier mismatches',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo s
INNER JOIN raw.HealthCenterInfo r
    ON s.RawRecordID = r.RawRecordID
WHERE s.BHCMISID <> TRIM(r.BHCMISID)
    OR EXISTS
    (
        SELECT s.GrantNumber
        EXCEPT
        SELECT TRIM(r.GrantNumber)
    )

UNION ALL

SELECT
    'Reporting year mismatches',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo
WHERE ReportingYear <> SourceReportingYear

UNION ALL

SELECT
    'Load batch lineage mismatches',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo s
INNER JOIN raw.HealthCenterInfo r
    ON s.RawRecordID = r.RawRecordID
WHERE s.LoadBatchID <> r.LoadBatchID
    OR s.SourceReportingYear <> r.SourceReportingYear

UNION ALL

SELECT
    'Missing required business fields',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo
WHERE NULLIF(TRIM(BHCMISID), '') IS NULL
    OR NULLIF(TRIM(HealthCenterName), '') IS NULL

UNION ALL

SELECT
    'Missing converted funding flags',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo
WHERE FundingCHC IS NULL
    OR FundingMSAW IS NULL
    OR FundingHP IS NULL
    OR FundingRPH IS NULL

UNION ALL

SELECT
    'Funding flag value mismatches',
    COUNT_BIG(*)
FROM stg.HealthCenterInfo s
INNER JOIN raw.HealthCenterInfo r
    ON s.RawRecordID = r.RawRecordID
WHERE EXISTS
(
    SELECT
        s.FundingCHC,
        s.FundingMSAW,
        s.FundingHP,
        s.FundingRPH
    EXCEPT
    SELECT
        TRY_CONVERT(BIT, TRIM(r.FundingCHC)),
        TRY_CONVERT(BIT, TRIM(r.FundingMSAW)),
        TRY_CONVERT(BIT, TRIM(r.FundingHP)),
        TRY_CONVERT(BIT, TRIM(r.FundingRPH))
);
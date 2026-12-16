USE HealthcareIntelligenceDB;
GO

SELECT
    'HealthCenterInfo' AS TableName,
    COUNT_BIG(*) AS RecordCount,
    COUNT(DISTINCT LoadBatchID) AS BatchCount
FROM raw.HealthCenterInfo

UNION ALL

SELECT
    'HealthCenterSiteInfo',
    COUNT_BIG(*),
    COUNT(DISTINCT LoadBatchID)
FROM raw.HealthCenterSiteInfo;

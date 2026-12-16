-- 025_ValidatePatientWarehouseRepeatExecution.sql | Phase 05B.1 | v1.0
-- MANUAL TWO-PART EXECUTION. Do not execute the entire file at once.
-- Run Part A, keep this session open, run 022 then 023 in separate windows.
-- Confirm both report IDENTICAL REPEAT and zero inserts. Then run Part B here.
-- No permanent writes. No concurrent warehouse loads or source changes.

-- ===== PART A START =====
USE HealthcareIntelligenceDB;
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0 THROW 51000, 'Close open transactions before validation.', 1;
DROP TABLE IF EXISTS #PATRepeatBaseline, #PATRepeatExpected, #PATRepeatRun;
CREATE TABLE #PATRepeatExpected(TableName sysname COLLATE DATABASE_DEFAULT PRIMARY KEY, ExpectedCount bigint NOT NULL);
INSERT #PATRepeatExpected VALUES
(N'DimReportingYear',1),
(N'DimHealthCenter',1356),
(N'DimServiceSite',16661),
(N'DimPatientMeasure',291),
(N'FactHealthCenterAnnual',1356),
(N'FactSiteOperations',16661),
(N'FactPatientPopulation',1356),
(N'FactPatientObservation',394596);
CREATE TABLE #PATRepeatBaseline(TableName sysname COLLATE DATABASE_DEFAULT NOT NULL, SourceIdentity bigint NOT NULL, WarehouseKey bigint NOT NULL, PRIMARY KEY(TableName,SourceIdentity), UNIQUE(TableName,WarehouseKey));
INSERT #PATRepeatBaseline(TableName,SourceIdentity,WarehouseKey)
SELECT N'DimReportingYear', CONVERT(bigint,ReportingYear), CONVERT(bigint,ReportingYearKey) FROM dw.DimReportingYear
UNION ALL
SELECT N'DimHealthCenter', CONVERT(bigint,RawRecordID), CONVERT(bigint,HealthCenterKey) FROM dw.DimHealthCenter
UNION ALL
SELECT N'DimServiceSite', CONVERT(bigint,RawRecordID), CONVERT(bigint,ServiceSiteKey) FROM dw.DimServiceSite
UNION ALL
SELECT N'DimPatientMeasure', CONVERT(bigint,StagingMeasureDefinitionID), CONVERT(bigint,PatientMeasureKey) FROM dw.DimPatientMeasure
UNION ALL
SELECT N'FactHealthCenterAnnual', CONVERT(bigint,RawRecordID), CONVERT(bigint,HealthCenterAnnualKey) FROM dw.FactHealthCenterAnnual
UNION ALL
SELECT N'FactSiteOperations', CONVERT(bigint,RawRecordID), CONVERT(bigint,SiteOperationsKey) FROM dw.FactSiteOperations
UNION ALL
SELECT N'FactPatientPopulation', CONVERT(bigint,RawRecordID), CONVERT(bigint,PatientPopulationKey) FROM dw.FactPatientPopulation
UNION ALL
SELECT N'FactPatientObservation', CONVERT(bigint,StagingObservationID), CONVERT(bigint,PatientObservationKey) FROM dw.FactPatientObservation;
IF EXISTS(SELECT 1 FROM #PATRepeatExpected e LEFT JOIN (SELECT TableName,COUNT_BIG(*) AS N FROM #PATRepeatBaseline GROUP BY TableName) b ON b.TableName=e.TableName WHERE ISNULL(b.N,0)<>e.ExpectedCount)
 THROW 51001, 'Baseline counts differ from accepted inventory. Do not proceed.', 1;
CREATE TABLE #PATRepeatRun(SessionID int NOT NULL, CapturedAtUTC datetime2(7) NOT NULL);
INSERT #PATRepeatRun VALUES(@@SPID,SYSUTCDATETIME());
SELECT e.TableName,e.ExpectedCount,COUNT_BIG(b.SourceIdentity) AS BaselineCount FROM #PATRepeatExpected e LEFT JOIN #PATRepeatBaseline b ON b.TableName=e.TableName GROUP BY e.TableName,e.ExpectedCount ORDER BY e.TableName;
SELECT SessionID,CapturedAtUTC,(SELECT COUNT_BIG(*) FROM #PATRepeatBaseline) AS BaselineKeys FROM #PATRepeatRun;
-- ===== PART A END =====

-- STOP. Run 022 and 023 in separate windows and retain their outputs.
-- Return to this same session. Highlight Part B only.

-- ===== PART B START =====
USE HealthcareIntelligenceDB;
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0 THROW 51002, 'Close open transactions before validation.', 1;
IF OBJECT_ID('tempdb..#PATRepeatBaseline') IS NULL OR OBJECT_ID('tempdb..#PATRepeatExpected') IS NULL OR OBJECT_ID('tempdb..#PATRepeatRun') IS NULL
 THROW 51003, 'Baseline unavailable. Restart Part A and repeat both loads.', 1;
IF NOT EXISTS(SELECT 1 FROM #PATRepeatRun WHERE SessionID=@@SPID) THROW 51004, 'Wrong baseline session.', 1;
DROP TABLE IF EXISTS #PATRepeatCurrent, #PATRepeatComparison, #PATRepeatSummary;
CREATE TABLE #PATRepeatCurrent(TableName sysname COLLATE DATABASE_DEFAULT NOT NULL, SourceIdentity bigint NOT NULL, WarehouseKey bigint NOT NULL, PRIMARY KEY(TableName,SourceIdentity), UNIQUE(TableName,WarehouseKey));
INSERT #PATRepeatCurrent(TableName,SourceIdentity,WarehouseKey)
SELECT N'DimReportingYear', CONVERT(bigint,ReportingYear), CONVERT(bigint,ReportingYearKey) FROM dw.DimReportingYear
UNION ALL
SELECT N'DimHealthCenter', CONVERT(bigint,RawRecordID), CONVERT(bigint,HealthCenterKey) FROM dw.DimHealthCenter
UNION ALL
SELECT N'DimServiceSite', CONVERT(bigint,RawRecordID), CONVERT(bigint,ServiceSiteKey) FROM dw.DimServiceSite
UNION ALL
SELECT N'DimPatientMeasure', CONVERT(bigint,StagingMeasureDefinitionID), CONVERT(bigint,PatientMeasureKey) FROM dw.DimPatientMeasure
UNION ALL
SELECT N'FactHealthCenterAnnual', CONVERT(bigint,RawRecordID), CONVERT(bigint,HealthCenterAnnualKey) FROM dw.FactHealthCenterAnnual
UNION ALL
SELECT N'FactSiteOperations', CONVERT(bigint,RawRecordID), CONVERT(bigint,SiteOperationsKey) FROM dw.FactSiteOperations
UNION ALL
SELECT N'FactPatientPopulation', CONVERT(bigint,RawRecordID), CONVERT(bigint,PatientPopulationKey) FROM dw.FactPatientPopulation
UNION ALL
SELECT N'FactPatientObservation', CONVERT(bigint,StagingObservationID), CONVERT(bigint,PatientObservationKey) FROM dw.FactPatientObservation;
SELECT COALESCE(b.TableName,c.TableName) AS TableName,COALESCE(b.SourceIdentity,c.SourceIdentity) AS SourceIdentity,b.WarehouseKey AS BaselineKey,c.WarehouseKey AS CurrentKey,
 CASE WHEN b.SourceIdentity IS NULL THEN 'ADDED' WHEN c.SourceIdentity IS NULL THEN 'MISSING' WHEN b.WarehouseKey<>c.WarehouseKey THEN 'KEY_CHANGED' ELSE 'UNCHANGED' END AS ComparisonResult
INTO #PATRepeatComparison FROM #PATRepeatBaseline b FULL OUTER JOIN #PATRepeatCurrent c ON c.TableName=b.TableName AND c.SourceIdentity=b.SourceIdentity;
SELECT e.TableName,e.ExpectedCount,COUNT_BIG(c.BaselineKey) AS BaselineCount,COUNT_BIG(c.CurrentKey) AS CurrentCount,
 SUM(CONVERT(bigint,CASE WHEN c.ComparisonResult='UNCHANGED' THEN 1 ELSE 0 END)) AS UnchangedCount,
 SUM(CONVERT(bigint,CASE WHEN c.ComparisonResult='ADDED' THEN 1 ELSE 0 END)) AS AddedCount,
 SUM(CONVERT(bigint,CASE WHEN c.ComparisonResult='MISSING' THEN 1 ELSE 0 END)) AS MissingCount,
 SUM(CONVERT(bigint,CASE WHEN c.ComparisonResult='KEY_CHANGED' THEN 1 ELSE 0 END)) AS ChangedKeyCount
INTO #PATRepeatSummary FROM #PATRepeatExpected e LEFT JOIN #PATRepeatComparison c ON c.TableName=e.TableName GROUP BY e.TableName,e.ExpectedCount;
SELECT *,CASE WHEN BaselineCount=ExpectedCount AND CurrentCount=ExpectedCount AND UnchangedCount=ExpectedCount AND AddedCount=0 AND MissingCount=0 AND ChangedKeyCount=0 THEN 'PASS' ELSE 'FAIL' END AS ValidationResult FROM #PATRepeatSummary ORDER BY TableName;
SELECT TOP (100) * FROM #PATRepeatComparison WHERE ComparisonResult<>'UNCHANGED' ORDER BY TableName,SourceIdentity;
SELECT 'PAT-DW-QA-071' AS CheckID, 432278 AS ExpectedKeys,SUM(BaselineCount) AS BaselineKeys,SUM(CurrentCount) AS CurrentKeys,SUM(UnchangedCount) AS UnchangedKeys,SUM(AddedCount) AS AddedKeys,SUM(MissingCount) AS MissingKeys,SUM(ChangedKeyCount) AS ChangedKeys,
 CASE WHEN COUNT(*)=8 AND SUM(ExpectedCount)=432278 AND SUM(CASE WHEN BaselineCount=ExpectedCount AND CurrentCount=ExpectedCount AND UnchangedCount=ExpectedCount AND AddedCount=0 AND MissingCount=0 AND ChangedKeyCount=0 THEN 1 ELSE 0 END)=8 THEN 'PASS' ELSE 'FAIL' END AS KeyStabilityAcceptance,
 @@SPID AS SessionID,(SELECT CapturedAtUTC FROM #PATRepeatRun) AS CapturedAtUTC,SYSUTCDATETIME() AS ValidatedAtUTC
FROM #PATRepeatSummary;
-- ===== PART B END =====
-- Final repeat-execution acceptance also requires observed zero inserts from both load scripts.
-- This test compares source identity to warehouse key, not all non-key attributes.

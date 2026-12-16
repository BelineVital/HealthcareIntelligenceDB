-- 017_ValidateRawPatientLoad.sql | Phase 05B.1 | v1.0
-- Read-only permanent tables; run entire script in one SSMS session.
-- Baselines: Script 016, suppression-aware PAT_Profile_Headers and FieldProfile,
-- PAT_Profile_Summary, and observed Script 005 batch. No suppressed values inferred.
USE HealthcareIntelligenceDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Resolve the accepted patient ingestion batch dynamically.
-- Preserve the 2025 source population and ingestion controls.

-- Resolve the accepted patient ingestion batch dynamically.
-- Preserve the 2025 source population and ingestion controls.

DECLARE @Batch uniqueidentifier;
DECLARE @CandidateBatchCount int;

DECLARE @CandidateBatches TABLE
(
    LoadBatchID uniqueidentifier PRIMARY KEY
);

INSERT INTO @CandidateBatches (LoadBatchID)
SELECT LoadBatchID
FROM audit.IngestionLog
WHERE SourceFileName = N'H80-2025.xlsx'
    AND SourceReportingYear = 2025
    AND TargetSchema = N'raw'
    AND TargetTable IN
    (
        N'PatientTable3A',
        N'PatientTable3B',
        N'PatientTable4'
    )
GROUP BY LoadBatchID
HAVING COUNT(*) = 3
    AND COUNT(DISTINCT TargetTable) = 3
    AND SUM
    (
        CASE
            WHEN LoadStatus = 'Completed'
                AND LoadCompletedAtUTC IS NOT NULL
                AND SourceRowCount = 1356
                AND LoadedRowCount = 1356
                AND
                (
                    (SourceWorksheet = N'Table3A'
                        AND TargetTable = N'PatientTable3A')
                    OR
                    (SourceWorksheet = N'Table3B'
                        AND TargetTable = N'PatientTable3B')
                    OR
                    (SourceWorksheet = N'Table4'
                        AND TargetTable = N'PatientTable4')
                )
            THEN 1
            ELSE 0
        END
    ) = 3;

SELECT @CandidateBatchCount = COUNT(*)
FROM @CandidateBatches;

IF @CandidateBatchCount <> 1
BEGIN
    THROW 51901,
        'Expected exactly one completed patient ingestion batch.',
        1;
END;

SELECT @Batch = LoadBatchID
FROM @CandidateBatches;

PRINT CONCAT(
    'Resolved patient ingestion batch: ',
    CONVERT(varchar(36), @Batch)
);




DROP TABLE IF EXISTS #PatientQA, #ExpectedColumns, #ExpectedProfile, #ActualProfile, #Observations, #Identity, #CrossTotals;
CREATE TABLE #PatientQA(CheckID varchar(20) PRIMARY KEY, CheckCategory varchar(50), CheckDescription nvarchar(200), ExpectedValue bigint, ActualValue bigint);
CREATE TABLE #ExpectedColumns(TableName sysname, Ordinal int, ColumnName sysname, TypeName sysname, MaxBytes int, Nullable bit, IdentityFlag bit, ScaleValue int);
INSERT #ExpectedColumns VALUES

(N'PatientTable3A',1,N'RawRecordID',N'bigint',8,0,1,0),
(N'PatientTable3A',2,N'SourceFileName',N'nvarchar',520,0,0,0),
(N'PatientTable3A',3,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientTable3A',4,N'SourceRowNumber',N'int',4,0,0,0),
(N'PatientTable3A',5,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientTable3A',6,N'LoadBatchID',N'uniqueidentifier',16,0,0,0),
(N'PatientTable3A',7,N'LoadedAtUTC',N'datetime2',7,0,0,3),
(N'PatientTable3A',8,N'BHCMISID',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',9,N'GrantNumber',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',10,N'T3a_L1_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',11,N'T3a_L1_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',12,N'T3a_L2_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',13,N'T3a_L2_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',14,N'T3a_L3_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',15,N'T3a_L3_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',16,N'T3a_L4_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',17,N'T3a_L4_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',18,N'T3a_L5_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',19,N'T3a_L5_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',20,N'T3a_L6_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',21,N'T3a_L6_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',22,N'T3a_L7_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',23,N'T3a_L7_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',24,N'T3a_L8_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',25,N'T3a_L8_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',26,N'T3a_L9_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',27,N'T3a_L9_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',28,N'T3a_L10_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',29,N'T3a_L10_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',30,N'T3a_L11_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',31,N'T3a_L11_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',32,N'T3a_L12_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',33,N'T3a_L12_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',34,N'T3a_L13_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',35,N'T3a_L13_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',36,N'T3a_L14_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',37,N'T3a_L14_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',38,N'T3a_L15_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',39,N'T3a_L15_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',40,N'T3a_L16_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',41,N'T3a_L16_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',42,N'T3a_L17_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',43,N'T3a_L17_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',44,N'T3a_L18_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',45,N'T3a_L18_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',46,N'T3a_L19_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',47,N'T3a_L19_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',48,N'T3a_L20_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',49,N'T3a_L20_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',50,N'T3a_L21_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',51,N'T3a_L21_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',52,N'T3a_L22_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',53,N'T3a_L22_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',54,N'T3a_L23_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',55,N'T3a_L23_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',56,N'T3a_L24_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',57,N'T3a_L24_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',58,N'T3a_L25_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',59,N'T3a_L25_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',60,N'T3a_L26_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',61,N'T3a_L26_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',62,N'T3a_L27_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',63,N'T3a_L27_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',64,N'T3a_L28_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',65,N'T3a_L28_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',66,N'T3a_L29_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',67,N'T3a_L29_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',68,N'T3a_L30_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',69,N'T3a_L30_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',70,N'T3a_L31_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',71,N'T3a_L31_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',72,N'T3a_L32_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',73,N'T3a_L32_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',74,N'T3a_L33_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',75,N'T3a_L33_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',76,N'T3a_L34_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',77,N'T3a_L34_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',78,N'T3a_L35_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',79,N'T3a_L35_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',80,N'T3a_L36_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',81,N'T3a_L36_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',82,N'T3a_L37_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',83,N'T3a_L37_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',84,N'T3a_L38_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',85,N'T3a_L38_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',86,N'T3a_L39_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3A',87,N'T3a_L39_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',1,N'RawRecordID',N'bigint',8,0,1,0),
(N'PatientTable3B',2,N'SourceFileName',N'nvarchar',520,0,0,0),
(N'PatientTable3B',3,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientTable3B',4,N'SourceRowNumber',N'int',4,0,0,0),
(N'PatientTable3B',5,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientTable3B',6,N'LoadBatchID',N'uniqueidentifier',16,0,0,0),
(N'PatientTable3B',7,N'LoadedAtUTC',N'datetime2',7,0,0,3),
(N'PatientTable3B',8,N'BHCMISID',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',9,N'GrantNumber',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',10,N'T3b_L1a_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',11,N'T3b_L1a_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',12,N'T3b_L1a_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',13,N'T3b_L1a_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',14,N'T3b_L1a_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',15,N'T3b_L1a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',16,N'T3b_L1a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',17,N'T3b_L1a_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',18,N'T3b_L1b_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',19,N'T3b_L1b_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',20,N'T3b_L1b_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',21,N'T3b_L1b_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',22,N'T3b_L1b_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',23,N'T3b_L1b_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',24,N'T3b_L1b_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',25,N'T3b_L1b_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',26,N'T3b_L1c_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',27,N'T3b_L1c_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',28,N'T3b_L1c_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',29,N'T3b_L1c_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',30,N'T3b_L1c_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',31,N'T3b_L1c_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',32,N'T3b_L1c_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',33,N'T3b_L1c_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',34,N'T3b_L1d_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',35,N'T3b_L1d_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',36,N'T3b_L1d_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',37,N'T3b_L1d_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',38,N'T3b_L1d_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',39,N'T3b_L1d_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',40,N'T3b_L1d_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',41,N'T3b_L1d_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',42,N'T3b_L1e_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',43,N'T3b_L1e_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',44,N'T3b_L1e_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',45,N'T3b_L1e_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',46,N'T3b_L1e_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',47,N'T3b_L1e_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',48,N'T3b_L1e_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',49,N'T3b_L1e_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',50,N'T3b_L1f_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',51,N'T3b_L1f_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',52,N'T3b_L1f_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',53,N'T3b_L1f_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',54,N'T3b_L1f_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',55,N'T3b_L1f_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',56,N'T3b_L1f_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',57,N'T3b_L1f_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',58,N'T3b_L1g_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',59,N'T3b_L1g_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',60,N'T3b_L1g_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',61,N'T3b_L1g_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',62,N'T3b_L1g_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',63,N'T3b_L1g_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',64,N'T3b_L1g_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',65,N'T3b_L1g_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',66,N'T3b_L1_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',67,N'T3b_L1_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',68,N'T3b_L1_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',69,N'T3b_L1_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',70,N'T3b_L1_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',71,N'T3b_L1_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',72,N'T3b_L1_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',73,N'T3b_L1_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',74,N'T3b_L2a_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',75,N'T3b_L2a_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',76,N'T3b_L2a_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',77,N'T3b_L2a_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',78,N'T3b_L2a_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',79,N'T3b_L2a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',80,N'T3b_L2a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',81,N'T3b_L2a_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',82,N'T3b_L2b_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',83,N'T3b_L2b_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',84,N'T3b_L2b_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',85,N'T3b_L2b_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',86,N'T3b_L2b_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',87,N'T3b_L2b_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',88,N'T3b_L2b_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',89,N'T3b_L2b_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',90,N'T3b_L2c_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',91,N'T3b_L2c_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',92,N'T3b_L2c_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',93,N'T3b_L2c_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',94,N'T3b_L2c_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',95,N'T3b_L2c_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',96,N'T3b_L2c_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',97,N'T3b_L2c_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',98,N'T3b_L2d_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',99,N'T3b_L2d_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',100,N'T3b_L2d_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',101,N'T3b_L2d_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',102,N'T3b_L2d_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',103,N'T3b_L2d_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',104,N'T3b_L2d_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',105,N'T3b_L2d_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',106,N'T3b_L2_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',107,N'T3b_L2_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',108,N'T3b_L2_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',109,N'T3b_L2_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',110,N'T3b_L2_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',111,N'T3b_L2_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',112,N'T3b_L2_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',113,N'T3b_L2_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',114,N'T3b_L3_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',115,N'T3b_L3_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',116,N'T3b_L3_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',117,N'T3b_L3_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',118,N'T3b_L3_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',119,N'T3b_L3_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',120,N'T3b_L3_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',121,N'T3b_L3_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',122,N'T3b_L4_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',123,N'T3b_L4_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',124,N'T3b_L4_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',125,N'T3b_L4_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',126,N'T3b_L4_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',127,N'T3b_L4_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',128,N'T3b_L4_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',129,N'T3b_L4_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',130,N'T3b_L5_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',131,N'T3b_L5_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',132,N'T3b_L5_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',133,N'T3b_L5_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',134,N'T3b_L5_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',135,N'T3b_L5_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',136,N'T3b_L5_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',137,N'T3b_L5_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',138,N'T3b_L6_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',139,N'T3b_L6_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',140,N'T3b_L6_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',141,N'T3b_L6_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',142,N'T3b_L6_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',143,N'T3b_L6_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',144,N'T3b_L6_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',145,N'T3b_L6_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',146,N'T3b_L7_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',147,N'T3b_L7_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',148,N'T3b_L7_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',149,N'T3b_L7_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',150,N'T3b_L7_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',151,N'T3b_L7_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',152,N'T3b_L7_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',153,N'T3b_L7_Cc',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',154,N'T3b_L7_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',155,N'T3b_L8_Ca1',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',156,N'T3b_L8_Ca2',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',157,N'T3b_L8_Ca3',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',158,N'T3b_L8_Ca4',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',159,N'T3b_L8_Ca5',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',160,N'T3b_L8_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',161,N'T3b_L8_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',162,N'T3b_L8_Cc',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',163,N'T3b_L8_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable3B',164,N'T3b_L12_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',1,N'RawRecordID',N'bigint',8,0,1,0),
(N'PatientTable4',2,N'SourceFileName',N'nvarchar',520,0,0,0),
(N'PatientTable4',3,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientTable4',4,N'SourceRowNumber',N'int',4,0,0,0),
(N'PatientTable4',5,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientTable4',6,N'LoadBatchID',N'uniqueidentifier',16,0,0,0),
(N'PatientTable4',7,N'LoadedAtUTC',N'datetime2',7,0,0,3),
(N'PatientTable4',8,N'BHCMISID',N'nvarchar',-1,1,0,0),
(N'PatientTable4',9,N'GrantNumber',N'nvarchar',-1,1,0,0),
(N'PatientTable4',10,N'T4_L1_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',11,N'T4_L2_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',12,N'T4_L3_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',13,N'T4_L4_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',14,N'T4_L5_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',15,N'T4_L6_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',16,N'T4_L7_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',17,N'T4_L7_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',18,N'T4_L8a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',19,N'T4_L8a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',20,N'T4_L8b_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',21,N'T4_L8b_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',22,N'T4_L8_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',23,N'T4_L8_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',24,N'T4_L9a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',25,N'T4_L9a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',26,N'T4_L9_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',27,N'T4_L9_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',28,N'T4_L10a_other',N'nvarchar',-1,1,0,0),
(N'PatientTable4',29,N'T4_L10a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',30,N'T4_L10a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',31,N'T4_L10b_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',32,N'T4_L10b_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',33,N'T4_L10_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',34,N'T4_L10_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',35,N'T4_L11_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',36,N'T4_L11_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',37,N'T4_L12_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',38,N'T4_L12_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',39,N'T4_L13a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',40,N'T4_L13a_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',41,N'T4_L13a_Cc',N'nvarchar',-1,1,0,0),
(N'PatientTable4',42,N'T4_L13a_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable4',43,N'T4_L13a_Ce',N'nvarchar',-1,1,0,0),
(N'PatientTable4',44,N'T4_L13b_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',45,N'T4_L13b_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',46,N'T4_L13b_Cc',N'nvarchar',-1,1,0,0),
(N'PatientTable4',47,N'T4_L13b_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable4',48,N'T4_L13b_Ce',N'nvarchar',-1,1,0,0),
(N'PatientTable4',49,N'T4_L13c_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',50,N'T4_L13c_Cb',N'nvarchar',-1,1,0,0),
(N'PatientTable4',51,N'T4_L13c_Cc',N'nvarchar',-1,1,0,0),
(N'PatientTable4',52,N'T4_L13c_Cd',N'nvarchar',-1,1,0,0),
(N'PatientTable4',53,N'T4_L13c_Ce',N'nvarchar',-1,1,0,0),
(N'PatientTable4',54,N'T4_L14_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',55,N'T4_L15_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',56,N'T4_L16_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',57,N'T4_L17_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',58,N'T4_L18_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',59,N'T4_L19_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',60,N'T4_L20_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',61,N'T4_L21a_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',62,N'T4_L21_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',63,N'T4_L22_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',64,N'T4_L23_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',65,N'T4_L24_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',66,N'T4_L25_Ca',N'nvarchar',-1,1,0,0),
(N'PatientTable4',67,N'T4_L26_Ca',N'nvarchar',-1,1,0,0);

INSERT #PatientQA SELECT 'PAT-RAW-001', N'A - Physical', N'Raw patient tables present', 3, (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('raw') AND name IN ('PatientTable3A','PatientTable3B','PatientTable4'));

IF EXISTS (SELECT 1 FROM #PatientQA WHERE ActualValue<>ExpectedValue) THROW 51001, 'Missing raw patient table; validation cannot continue.', 1;
;WITH Actual AS (SELECT t.name TableName,c.column_id Ordinal,c.name ColumnName,ty.name TypeName,c.max_length MaxBytes,c.is_nullable Nullable,c.is_identity IdentityFlag,c.scale ScaleValue FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id JOIN sys.types ty ON ty.user_type_id=c.user_type_id WHERE t.schema_id=SCHEMA_ID('raw') AND t.name IN ('PatientTable3A','PatientTable3B','PatientTable4'))
INSERT #PatientQA SELECT 'PAT-RAW-002','A - Physical','Column metadata discrepancies',0,COUNT(*) FROM #ExpectedColumns e FULL JOIN Actual a ON e.TableName=a.TableName AND e.Ordinal=a.Ordinal WHERE e.TableName IS NULL OR a.TableName IS NULL OR e.ColumnName COLLATE Latin1_General_100_BIN2<>a.ColumnName COLLATE Latin1_General_100_BIN2 OR e.TypeName<>a.TypeName OR e.MaxBytes<>a.MaxBytes OR e.Nullable<>a.Nullable OR e.IdentityFlag<>a.IdentityFlag OR e.ScaleValue<>a.ScaleValue;
IF EXISTS (SELECT 1 FROM #PatientQA WHERE ActualValue<>ExpectedValue) BEGIN SELECT * FROM #PatientQA; THROW 51002,'Schema mismatch; validation cannot continue.',1; END;

INSERT #PatientQA SELECT 'PAT-RAW-003', N'A - Physical', N'PatientTable3A enabled named PK and unique constraints', 2, (SELECT COUNT(*) FROM sys.key_constraints k JOIN sys.indexes i ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id WHERE k.parent_object_id=OBJECT_ID('raw.PatientTable3A') AND i.is_disabled=0 AND k.name IN ('PK_PatientTable3A','UQ_PatientTable3A_BatchRow'));

INSERT #PatientQA SELECT 'PAT-RAW-004', N'A - Physical', N'PatientTable3A enabled trusted named check constraints', 2, (SELECT COUNT(*) FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable3A') AND is_disabled=0 AND is_not_trusted=0 AND name IN ('CK_PatientTable3A_Worksheet','CK_PatientTable3A_Row'));

INSERT #PatientQA SELECT 'PAT-RAW-005', N'A - Physical', N'PatientTable3A UTC default present', 1, (SELECT COUNT(*) FROM sys.default_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable3A') AND name='DF_PatientTable3A_LoadedAtUTC' AND definition LIKE '%sysutcdatetime%' );

INSERT #PatientQA SELECT 'PAT-RAW-006', N'A - Physical', N'PatientTable3B enabled named PK and unique constraints', 2, (SELECT COUNT(*) FROM sys.key_constraints k JOIN sys.indexes i ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id WHERE k.parent_object_id=OBJECT_ID('raw.PatientTable3B') AND i.is_disabled=0 AND k.name IN ('PK_PatientTable3B','UQ_PatientTable3B_BatchRow'));

INSERT #PatientQA SELECT 'PAT-RAW-007', N'A - Physical', N'PatientTable3B enabled trusted named check constraints', 2, (SELECT COUNT(*) FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable3B') AND is_disabled=0 AND is_not_trusted=0 AND name IN ('CK_PatientTable3B_Worksheet','CK_PatientTable3B_Row'));

INSERT #PatientQA SELECT 'PAT-RAW-008', N'A - Physical', N'PatientTable3B UTC default present', 1, (SELECT COUNT(*) FROM sys.default_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable3B') AND name='DF_PatientTable3B_LoadedAtUTC' AND definition LIKE '%sysutcdatetime%' );

INSERT #PatientQA SELECT 'PAT-RAW-009', N'A - Physical', N'PatientTable4 enabled named PK and unique constraints', 2, (SELECT COUNT(*) FROM sys.key_constraints k JOIN sys.indexes i ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id WHERE k.parent_object_id=OBJECT_ID('raw.PatientTable4') AND i.is_disabled=0 AND k.name IN ('PK_PatientTable4','UQ_PatientTable4_BatchRow'));

INSERT #PatientQA SELECT 'PAT-RAW-010', N'A - Physical', N'PatientTable4 enabled trusted named check constraints', 2, (SELECT COUNT(*) FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable4') AND is_disabled=0 AND is_not_trusted=0 AND name IN ('CK_PatientTable4_Worksheet','CK_PatientTable4_Row'));

INSERT #PatientQA SELECT 'PAT-RAW-011', N'A - Physical', N'PatientTable4 UTC default present', 1, (SELECT COUNT(*) FROM sys.default_constraints WHERE parent_object_id=OBJECT_ID('raw.PatientTable4') AND name='DF_PatientTable4_LoadedAtUTC' AND definition LIKE '%sysutcdatetime%' );

INSERT #PatientQA SELECT 'PAT-RAW-012', N'B - Lineage', N'Table3A row count', 1356, (SELECT COUNT_BIG(*) FROM raw.PatientTable3A);

INSERT #PatientQA SELECT 'PAT-RAW-013', N'B - Lineage', N'Table3A invalid lineage', 0, (SELECT COUNT_BIG(*) FROM raw.PatientTable3A WHERE SourceFileName COLLATE Latin1_General_100_BIN2<>N'H80-2025.xlsx' OR SourceWorksheet COLLATE Latin1_General_100_BIN2<>N'Table3A' OR SourceReportingYear<>2025 OR LoadBatchID<>@Batch OR SourceRowNumber NOT BETWEEN 3 AND 1358 OR LoadedAtUTC IS NULL);

INSERT #PatientQA SELECT 'PAT-RAW-014', N'B - Lineage', N'Table3A distinct source rows', 1356, (SELECT COUNT(DISTINCT SourceRowNumber) FROM raw.PatientTable3A);

INSERT #PatientQA SELECT 'PAT-RAW-015', N'B - Lineage', N'Table3B row count', 1356, (SELECT COUNT_BIG(*) FROM raw.PatientTable3B);

INSERT #PatientQA SELECT 'PAT-RAW-016', N'B - Lineage', N'Table3B invalid lineage', 0, (SELECT COUNT_BIG(*) FROM raw.PatientTable3B WHERE SourceFileName COLLATE Latin1_General_100_BIN2<>N'H80-2025.xlsx' OR SourceWorksheet COLLATE Latin1_General_100_BIN2<>N'Table3B' OR SourceReportingYear<>2025 OR LoadBatchID<>@Batch OR SourceRowNumber NOT BETWEEN 3 AND 1358 OR LoadedAtUTC IS NULL);

INSERT #PatientQA SELECT 'PAT-RAW-017', N'B - Lineage', N'Table3B distinct source rows', 1356, (SELECT COUNT(DISTINCT SourceRowNumber) FROM raw.PatientTable3B);

INSERT #PatientQA SELECT 'PAT-RAW-018', N'B - Lineage', N'Table4 row count', 1356, (SELECT COUNT_BIG(*) FROM raw.PatientTable4);

INSERT #PatientQA SELECT 'PAT-RAW-019', N'B - Lineage', N'Table4 invalid lineage', 0, (SELECT COUNT_BIG(*) FROM raw.PatientTable4 WHERE SourceFileName COLLATE Latin1_General_100_BIN2<>N'H80-2025.xlsx' OR SourceWorksheet COLLATE Latin1_General_100_BIN2<>N'Table4' OR SourceReportingYear<>2025 OR LoadBatchID<>@Batch OR SourceRowNumber NOT BETWEEN 3 AND 1358 OR LoadedAtUTC IS NULL);

INSERT #PatientQA SELECT 'PAT-RAW-020', N'B - Lineage', N'Table4 distinct source rows', 1356, (SELECT COUNT(DISTINCT SourceRowNumber) FROM raw.PatientTable4);

CREATE TABLE #Identity(Worksheet sysname, BHCMISID nvarchar(100), GrantNumber nvarchar(100));

INSERT #PatientQA SELECT 'PAT-RAW-021', N'C - Identity', N'Table3A missing or oversized identifiers', 0, (SELECT COUNT(*) FROM raw.PatientTable3A WHERE NULLIF(TRIM(BHCMISID),'') IS NULL OR NULLIF(TRIM(GrantNumber),'') IS NULL OR LEN(BHCMISID)>100 OR LEN(GrantNumber)>100);

INSERT #Identity SELECT N'Table3A',TRIM(BHCMISID),TRIM(GrantNumber) FROM raw.PatientTable3A WHERE LEN(BHCMISID)<=100 AND LEN(GrantNumber)<=100;

INSERT #PatientQA SELECT 'PAT-RAW-022', N'C - Identity', N'Table3A duplicate organization groups', 0, (SELECT COUNT(*) FROM (SELECT BHCMISID FROM #Identity WHERE Worksheet=N'Table3A' GROUP BY BHCMISID HAVING COUNT(*)>1) d);

INSERT #PatientQA SELECT 'PAT-RAW-023', N'C - Identity', N'Table3A unmatched foundational organizations or grant', 0, (SELECT COUNT(*) FROM #Identity i WHERE i.Worksheet=N'Table3A' AND NOT EXISTS (SELECT 1 FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND TRIM(c.BHCMISID)=i.BHCMISID AND TRIM(c.GrantNumber)=i.GrantNumber));

INSERT #PatientQA SELECT 'PAT-RAW-024', N'C - Identity', N'Table3A foundational organizations absent', 0, (SELECT COUNT(*) FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND NOT EXISTS (SELECT 1 FROM #Identity i WHERE i.Worksheet=N'Table3A' AND i.BHCMISID=TRIM(c.BHCMISID)));

INSERT #PatientQA SELECT 'PAT-RAW-025', N'C - Identity', N'Table3B missing or oversized identifiers', 0, (SELECT COUNT(*) FROM raw.PatientTable3B WHERE NULLIF(TRIM(BHCMISID),'') IS NULL OR NULLIF(TRIM(GrantNumber),'') IS NULL OR LEN(BHCMISID)>100 OR LEN(GrantNumber)>100);

INSERT #Identity SELECT N'Table3B',TRIM(BHCMISID),TRIM(GrantNumber) FROM raw.PatientTable3B WHERE LEN(BHCMISID)<=100 AND LEN(GrantNumber)<=100;

INSERT #PatientQA SELECT 'PAT-RAW-026', N'C - Identity', N'Table3B duplicate organization groups', 0, (SELECT COUNT(*) FROM (SELECT BHCMISID FROM #Identity WHERE Worksheet=N'Table3B' GROUP BY BHCMISID HAVING COUNT(*)>1) d);

INSERT #PatientQA SELECT 'PAT-RAW-027', N'C - Identity', N'Table3B unmatched foundational organizations or grant', 0, (SELECT COUNT(*) FROM #Identity i WHERE i.Worksheet=N'Table3B' AND NOT EXISTS (SELECT 1 FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND TRIM(c.BHCMISID)=i.BHCMISID AND TRIM(c.GrantNumber)=i.GrantNumber));

INSERT #PatientQA SELECT 'PAT-RAW-028', N'C - Identity', N'Table3B foundational organizations absent', 0, (SELECT COUNT(*) FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND NOT EXISTS (SELECT 1 FROM #Identity i WHERE i.Worksheet=N'Table3B' AND i.BHCMISID=TRIM(c.BHCMISID)));

INSERT #PatientQA SELECT 'PAT-RAW-029', N'C - Identity', N'Table4 missing or oversized identifiers', 0, (SELECT COUNT(*) FROM raw.PatientTable4 WHERE NULLIF(TRIM(BHCMISID),'') IS NULL OR NULLIF(TRIM(GrantNumber),'') IS NULL OR LEN(BHCMISID)>100 OR LEN(GrantNumber)>100);

INSERT #Identity SELECT N'Table4',TRIM(BHCMISID),TRIM(GrantNumber) FROM raw.PatientTable4 WHERE LEN(BHCMISID)<=100 AND LEN(GrantNumber)<=100;

INSERT #PatientQA SELECT 'PAT-RAW-030', N'C - Identity', N'Table4 duplicate organization groups', 0, (SELECT COUNT(*) FROM (SELECT BHCMISID FROM #Identity WHERE Worksheet=N'Table4' GROUP BY BHCMISID HAVING COUNT(*)>1) d);

INSERT #PatientQA SELECT 'PAT-RAW-031', N'C - Identity', N'Table4 unmatched foundational organizations or grant', 0, (SELECT COUNT(*) FROM #Identity i WHERE i.Worksheet=N'Table4' AND NOT EXISTS (SELECT 1 FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND TRIM(c.BHCMISID)=i.BHCMISID AND TRIM(c.GrantNumber)=i.GrantNumber));

INSERT #PatientQA SELECT 'PAT-RAW-032', N'C - Identity', N'Table4 foundational organizations absent', 0, (SELECT COUNT(*) FROM raw.HealthCenterInfo c WHERE c.SourceReportingYear=2025 AND NOT EXISTS (SELECT 1 FROM #Identity i WHERE i.Worksheet=N'Table4' AND i.BHCMISID=TRIM(c.BHCMISID)));

CREATE TABLE #ExpectedProfile(Worksheet sysname, FieldCode sysname, Reported int, NotEntered int, PatientSuppressed int, ConfidentialSuppressed int, Blank int, Invalid int, Descriptive int, Zeros int, Negatives int, Fractional int, MinValue decimal(38,6) NULL, MaxValue decimal(38,6) NULL, PRIMARY KEY(Worksheet,FieldCode));
INSERT #ExpectedProfile VALUES

(N'Table3A',N'T3a_L1_Ca',1036,10,310,0,0,0,0,76,0,0,0,3899),
(N'Table3A',N'T3a_L1_Cb',1032,9,315,0,0,0,0,82,0,0,0,3822),
(N'Table3A',N'T3a_L2_Ca',1101,8,247,0,0,0,0,41,0,0,0,3462),
(N'Table3A',N'T3a_L2_Cb',1101,8,247,0,0,0,0,54,0,0,0,3358),
(N'Table3A',N'T3a_L3_Ca',1120,5,231,0,0,0,0,33,0,0,0,2922),
(N'Table3A',N'T3a_L3_Cb',1108,6,242,0,0,0,0,39,0,0,0,2738),
(N'Table3A',N'T3a_L4_Ca',1147,6,203,0,0,0,0,29,0,0,0,3055),
(N'Table3A',N'T3a_L4_Cb',1132,6,218,0,0,0,0,29,0,0,0,2978),
(N'Table3A',N'T3a_L5_Ca',1177,5,174,0,0,0,0,27,0,0,0,3424),
(N'Table3A',N'T3a_L5_Cb',1166,4,186,0,0,0,0,25,0,0,0,3230),
(N'Table3A',N'T3a_L6_Ca',1197,5,154,0,0,0,0,24,0,0,0,3542),
(N'Table3A',N'T3a_L6_Cb',1183,5,168,0,0,0,0,23,0,0,0,3441),
(N'Table3A',N'T3a_L7_Ca',1191,5,160,0,0,0,0,25,0,0,0,3359),
(N'Table3A',N'T3a_L7_Cb',1181,6,169,0,0,0,0,22,0,0,0,3094),
(N'Table3A',N'T3a_L8_Ca',1202,5,149,0,0,0,0,21,0,0,0,3152),
(N'Table3A',N'T3a_L8_Cb',1187,5,164,0,0,0,0,17,0,0,0,3037),
(N'Table3A',N'T3a_L9_Ca',1207,4,145,0,0,0,0,22,0,0,0,3176),
(N'Table3A',N'T3a_L9_Cb',1201,5,150,0,0,0,0,19,0,0,0,2995),
(N'Table3A',N'T3a_L10_Ca',1209,5,142,0,0,0,0,21,0,0,0,3203),
(N'Table3A',N'T3a_L10_Cb',1208,5,143,0,0,0,0,23,0,0,0,3093),
(N'Table3A',N'T3a_L11_Ca',1214,5,137,0,0,0,0,18,0,0,0,3315),
(N'Table3A',N'T3a_L11_Cb',1211,5,140,0,0,0,0,16,0,0,0,3007),
(N'Table3A',N'T3a_L12_Ca',1216,5,135,0,0,0,0,19,0,0,0,3181),
(N'Table3A',N'T3a_L12_Cb',1221,5,130,0,0,0,0,21,0,0,0,2933),
(N'Table3A',N'T3a_L13_Ca',1233,4,119,0,0,0,0,20,0,0,0,3302),
(N'Table3A',N'T3a_L13_Cb',1223,3,130,0,0,0,0,19,0,0,0,3141),
(N'Table3A',N'T3a_L14_Ca',1228,4,124,0,0,0,0,16,0,0,0,3119),
(N'Table3A',N'T3a_L14_Cb',1225,4,127,0,0,0,0,14,0,0,0,2901),
(N'Table3A',N'T3a_L15_Ca',1242,3,111,0,0,0,0,20,0,0,0,2997),
(N'Table3A',N'T3a_L15_Cb',1237,3,116,0,0,0,0,17,0,0,0,2885),
(N'Table3A',N'T3a_L16_Ca',1233,3,120,0,0,0,0,21,0,0,0,3035),
(N'Table3A',N'T3a_L16_Cb',1238,3,115,0,0,0,0,16,0,0,0,2915),
(N'Table3A',N'T3a_L17_Ca',1242,3,111,0,0,0,0,20,0,0,0,3014),
(N'Table3A',N'T3a_L17_Cb',1254,3,99,0,0,0,0,14,0,0,0,2998),
(N'Table3A',N'T3a_L18_Ca',1249,3,104,0,0,0,0,17,0,0,0,3013),
(N'Table3A',N'T3a_L18_Cb',1262,3,91,0,0,0,0,14,0,0,0,2985),
(N'Table3A',N'T3a_L19_Ca',1229,0,127,0,0,0,0,4,0,0,0,2650),
(N'Table3A',N'T3a_L19_Cb',1259,0,97,0,0,0,0,5,0,0,0,2930),
(N'Table3A',N'T3a_L20_Ca',1215,0,141,0,0,0,0,7,0,0,0,2045),
(N'Table3A',N'T3a_L20_Cb',1259,0,97,0,0,0,0,3,0,0,0,2653),
(N'Table3A',N'T3a_L21_Ca',1188,0,168,0,0,0,0,0,0,0,16,1712),
(N'Table3A',N'T3a_L21_Cb',1262,0,94,0,0,0,0,2,0,0,0,2459),
(N'Table3A',N'T3a_L22_Ca',1187,0,169,0,0,0,0,4,0,0,0,1556),
(N'Table3A',N'T3a_L22_Cb',1256,0,100,0,0,0,0,2,0,0,0,2466),
(N'Table3A',N'T3a_L23_Ca',1195,0,161,0,0,0,0,1,0,0,0,1420),
(N'Table3A',N'T3a_L23_Cb',1261,0,95,0,0,0,0,1,0,0,0,2361),
(N'Table3A',N'T3a_L24_Ca',1181,0,175,0,0,0,0,3,0,0,0,1419),
(N'Table3A',N'T3a_L24_Cb',1262,0,94,0,0,0,0,0,0,0,16,2450),
(N'Table3A',N'T3a_L25_Ca',1184,0,172,0,0,0,0,1,0,0,0,1417),
(N'Table3A',N'T3a_L25_Cb',1268,0,88,0,0,0,0,3,0,0,0,2581),
(N'Table3A',N'T3a_L26_Ca',1347,0,9,0,0,0,0,1,0,0,0,6714),
(N'Table3A',N'T3a_L26_Cb',1350,0,6,0,0,0,0,0,0,0,16,12872),
(N'Table3A',N'T3a_L27_Ca',1350,0,6,0,0,0,0,1,0,0,0,7229),
(N'Table3A',N'T3a_L27_Cb',1352,0,4,0,0,0,0,1,0,0,0,13120),
(N'Table3A',N'T3a_L28_Ca',1352,0,4,0,0,0,0,1,0,0,0,7611),
(N'Table3A',N'T3a_L28_Cb',1353,0,3,0,0,0,0,1,0,0,0,13143),
(N'Table3A',N'T3a_L29_Ca',1354,0,2,0,0,0,0,1,0,0,0,7730),
(N'Table3A',N'T3a_L29_Cb',1352,0,4,0,0,0,0,1,0,0,0,12771),
(N'Table3A',N'T3a_L30_Ca',1354,0,2,0,0,0,0,1,0,0,0,7669),
(N'Table3A',N'T3a_L30_Cb',1353,0,3,0,0,0,0,1,0,0,0,11523),
(N'Table3A',N'T3a_L31_Ca',1352,0,4,0,0,0,0,1,0,0,0,6812),
(N'Table3A',N'T3a_L31_Cb',1352,0,4,0,0,0,0,1,0,0,0,10463),
(N'Table3A',N'T3a_L32_Ca',1353,0,3,0,0,0,0,1,0,0,0,7347),
(N'Table3A',N'T3a_L32_Cb',1353,0,3,0,0,0,0,1,0,0,0,10456),
(N'Table3A',N'T3a_L33_Ca',1354,0,2,0,0,0,0,1,0,0,0,7317),
(N'Table3A',N'T3a_L33_Cb',1350,0,6,0,0,0,0,1,0,0,0,9890),
(N'Table3A',N'T3a_L34_Ca',1351,0,5,0,0,0,0,1,0,0,0,6080),
(N'Table3A',N'T3a_L34_Cb',1347,0,9,0,0,0,0,2,0,0,0,7868),
(N'Table3A',N'T3a_L35_Ca',1333,0,23,0,0,0,0,1,0,0,0,3811),
(N'Table3A',N'T3a_L35_Cb',1329,0,27,0,0,0,0,1,0,0,0,5076),
(N'Table3A',N'T3a_L36_Ca',1292,0,64,0,0,0,0,3,0,0,0,2660),
(N'Table3A',N'T3a_L36_Cb',1305,0,51,0,0,0,0,4,0,0,0,3415),
(N'Table3A',N'T3a_L37_Ca',1165,0,191,0,0,0,0,9,0,0,0,1962),
(N'Table3A',N'T3a_L37_Cb',1235,0,121,0,0,0,0,8,0,0,0,3285),
(N'Table3A',N'T3a_L38_Ca',1054,1,301,0,0,0,0,22,0,0,0,2500),
(N'Table3A',N'T3a_L38_Cb',1191,0,165,0,0,0,0,19,0,0,0,5842),
(N'Table3A',N'T3a_L39_Ca',1356,0,0,0,0,0,0,0,0,0,70,133637),
(N'Table3A',N'T3a_L39_Cb',1356,0,0,0,0,0,0,0,0,0,65,179102),
(N'Table3B',N'T3b_L1a_Ca1',810,355,191,0,0,0,0,805,0,0,0,25),
(N'Table3B',N'T3b_L1a_Ca2',910,381,65,0,0,0,0,909,0,0,0,16),
(N'Table3B',N'T3b_L1a_Ca3',936,388,32,0,0,0,0,933,0,0,0,22),
(N'Table3B',N'T3b_L1a_Ca4',774,341,241,0,0,0,0,753,0,0,0,150),
(N'Table3B',N'T3b_L1a_Ca5',741,316,299,0,0,0,0,721,0,0,0,87),
(N'Table3B',N'T3b_L1a_Ca',634,264,458,0,0,0,0,574,0,0,0,179),
(N'Table3B',N'T3b_L1a_Cb',699,114,543,0,0,0,0,214,0,0,0,5407),
(N'Table3B',N'T3b_L1a_Cd',703,104,549,0,0,0,0,203,0,0,0,5495),
(N'Table3B',N'T3b_L1b_Ca1',835,373,148,0,0,0,0,831,0,0,0,27),
(N'Table3B',N'T3b_L1b_Ca2',911,394,51,0,0,0,0,910,0,0,0,17),
(N'Table3B',N'T3b_L1b_Ca3',924,400,32,0,0,0,0,924,0,0,0,0),
(N'Table3B',N'T3b_L1b_Ca4',831,370,155,0,0,0,0,825,0,0,0,98),
(N'Table3B',N'T3b_L1b_Ca5',831,354,171,0,0,0,0,820,0,0,0,694),
(N'Table3B',N'T3b_L1b_Ca',719,307,330,0,0,0,0,694,0,0,0,694),
(N'Table3B',N'T3b_L1b_Cb',592,170,594,0,0,0,0,304,0,0,0,52363),
(N'Table3B',N'T3b_L1b_Cd',607,163,586,0,0,0,0,303,0,0,0,52568),
(N'Table3B',N'T3b_L1c_Ca1',759,359,238,0,0,0,0,727,0,0,0,173),
(N'Table3B',N'T3b_L1c_Ca2',846,375,135,0,0,0,0,842,0,0,0,38),
(N'Table3B',N'T3b_L1c_Ca3',920,401,35,0,0,0,0,920,0,0,0,0),
(N'Table3B',N'T3b_L1c_Ca4',750,345,261,0,0,0,0,724,0,0,0,824),
(N'Table3B',N'T3b_L1c_Ca5',714,326,316,0,0,0,0,687,0,0,0,346),
(N'Table3B',N'T3b_L1c_Ca',606,265,485,0,0,0,0,506,0,0,0,824),
(N'Table3B',N'T3b_L1c_Cb',600,167,589,0,0,0,0,269,0,0,0,3496),
(N'Table3B',N'T3b_L1c_Cd',625,158,573,0,0,0,0,256,0,0,0,3917),
(N'Table3B',N'T3b_L1d_Ca1',847,376,133,0,0,0,0,845,0,0,0,24),
(N'Table3B',N'T3b_L1d_Ca2',918,398,40,0,0,0,0,918,0,0,0,0),
(N'Table3B',N'T3b_L1d_Ca3',940,404,12,0,0,0,0,940,0,0,0,0),
(N'Table3B',N'T3b_L1d_Ca4',864,389,103,0,0,0,0,864,0,0,0,0),
(N'Table3B',N'T3b_L1d_Ca5',854,377,125,0,0,0,0,850,0,0,0,55),
(N'Table3B',N'T3b_L1d_Ca',760,342,254,0,0,0,0,747,0,0,0,55),
(N'Table3B',N'T3b_L1d_Cb',597,254,505,0,0,0,0,512,0,0,0,644),
(N'Table3B',N'T3b_L1d_Cd',600,244,512,0,0,0,0,499,0,0,0,654),
(N'Table3B',N'T3b_L1e_Ca1',872,385,99,0,0,0,0,872,0,0,0,0),
(N'Table3B',N'T3b_L1e_Ca2',911,399,46,0,0,0,0,911,0,0,0,0),
(N'Table3B',N'T3b_L1e_Ca3',935,406,15,0,0,0,0,935,0,0,0,0),
(N'Table3B',N'T3b_L1e_Ca4',877,396,83,0,0,0,0,877,0,0,0,0),
(N'Table3B',N'T3b_L1e_Ca5',865,383,108,0,0,0,0,865,0,0,0,0),
(N'Table3B',N'T3b_L1e_Ca',769,354,233,0,0,0,0,766,0,0,0,17),
(N'Table3B',N'T3b_L1e_Cb',556,225,575,0,0,0,0,408,0,0,0,6569),
(N'Table3B',N'T3b_L1e_Cd',557,219,580,0,0,0,0,399,0,0,0,6586),
(N'Table3B',N'T3b_L1f_Ca1',847,371,138,0,0,0,0,844,0,0,0,17),
(N'Table3B',N'T3b_L1f_Ca2',922,397,37,0,0,0,0,922,0,0,0,0),
(N'Table3B',N'T3b_L1f_Ca3',942,401,13,0,0,0,0,942,0,0,0,0),
(N'Table3B',N'T3b_L1f_Ca4',848,386,122,0,0,0,0,843,0,0,0,81),
(N'Table3B',N'T3b_L1f_Ca5',840,359,157,0,0,0,0,834,0,0,0,37),
(N'Table3B',N'T3b_L1f_Ca',735,324,297,0,0,0,0,718,0,0,0,86),
(N'Table3B',N'T3b_L1f_Cb',601,202,553,0,0,0,0,347,0,0,0,7756),
(N'Table3B',N'T3b_L1f_Cd',609,194,553,0,0,0,0,344,0,0,0,7766),
(N'Table3B',N'T3b_L1g_Ca1',679,303,374,0,0,0,0,632,0,0,0,308),
(N'Table3B',N'T3b_L1g_Ca2',821,353,182,0,0,0,0,816,0,0,0,373),
(N'Table3B',N'T3b_L1g_Ca3',882,376,98,0,0,0,0,879,0,0,0,28),
(N'Table3B',N'T3b_L1g_Ca4',664,250,442,0,0,0,0,547,0,0,0,549),
(N'Table3B',N'T3b_L1g_Ca5',519,159,678,0,0,0,0,320,0,0,0,779),
(N'Table3B',N'T3b_L1g_Ca',508,96,752,0,0,0,0,146,0,0,0,954),
(N'Table3B',N'T3b_L1g_Cb',1164,31,161,0,0,0,0,20,0,0,0,16237),
(N'Table3B',N'T3b_L1g_Cd',1171,29,156,0,0,0,0,15,0,0,0,16266),
(N'Table3B',N'T3b_L1_Ca1',648,266,442,0,0,0,0,545,0,0,0,408),
(N'Table3B',N'T3b_L1_Ca2',723,311,322,0,0,0,0,712,0,0,0,410),
(N'Table3B',N'T3b_L1_Ca3',845,347,164,0,0,0,0,840,0,0,0,50),
(N'Table3B',N'T3b_L1_Ca4',652,219,485,0,0,0,0,479,0,0,0,827),
(N'Table3B',N'T3b_L1_Ca5',545,131,680,0,0,0,0,271,0,0,0,1076),
(N'Table3B',N'T3b_L1_Ca',576,73,707,0,0,0,0,95,0,0,0,1568),
(N'Table3B',N'T3b_L1_Cb',1223,12,121,0,0,0,0,10,0,0,0,70907),
(N'Table3B',N'T3b_L1_Cd',1227,11,118,0,0,0,0,6,0,0,0,71391),
(N'Table3B',N'T3b_L2a_Ca1',784,348,224,0,0,0,0,776,0,0,0,89),
(N'Table3B',N'T3b_L2a_Ca2',851,360,145,0,0,0,0,845,0,0,0,462),
(N'Table3B',N'T3b_L2a_Ca3',945,384,27,0,0,0,0,945,0,0,0,0),
(N'Table3B',N'T3b_L2a_Ca4',734,313,309,0,0,0,0,700,0,0,0,256),
(N'Table3B',N'T3b_L2a_Ca5',681,255,420,0,0,0,0,602,0,0,0,2776),
(N'Table3B',N'T3b_L2a_Ca',715,0,641,0,0,0,0,590,0,0,0,3473),
(N'Table3B',N'T3b_L2a_Cb',501,135,720,0,0,0,0,278,0,0,0,14081),
(N'Table3B',N'T3b_L2a_Cd',665,0,691,0,0,0,0,337,0,0,0,17554),
(N'Table3B',N'T3b_L2b_Ca1',701,291,364,0,0,0,0,636,0,0,0,277),
(N'Table3B',N'T3b_L2b_Ca2',756,324,276,0,0,0,0,729,0,0,0,294),
(N'Table3B',N'T3b_L2b_Ca3',865,361,130,0,0,0,0,861,0,0,0,40),
(N'Table3B',N'T3b_L2b_Ca4',716,265,375,0,0,0,0,589,0,0,0,853),
(N'Table3B',N'T3b_L2b_Ca5',650,181,525,0,0,0,0,384,0,0,0,867),
(N'Table3B',N'T3b_L2b_Ca',780,0,576,0,0,0,0,361,0,0,0,1077),
(N'Table3B',N'T3b_L2b_Cb',682,97,577,0,0,0,0,168,0,0,0,10419),
(N'Table3B',N'T3b_L2b_Cd',883,0,473,0,0,0,0,210,0,0,0,10419),
(N'Table3B',N'T3b_L2c_Ca1',827,374,155,0,0,0,0,818,0,0,0,196),
(N'Table3B',N'T3b_L2c_Ca2',928,400,28,0,0,0,0,928,0,0,0,0),
(N'Table3B',N'T3b_L2c_Ca3',940,403,13,0,0,0,0,940,0,0,0,0),
(N'Table3B',N'T3b_L2c_Ca4',792,354,210,0,0,0,0,777,0,0,0,174),
(N'Table3B',N'T3b_L2c_Ca5',776,332,248,0,0,0,0,760,0,0,0,63),
(N'Table3B',N'T3b_L2c_Ca',681,291,384,0,0,0,0,633,0,0,0,209),
(N'Table3B',N'T3b_L2c_Cb',712,295,349,0,0,0,0,684,0,0,0,3099),
(N'Table3B',N'T3b_L2c_Cd',630,251,475,0,0,0,0,547,0,0,0,3131),
(N'Table3B',N'T3b_L2d_Ca1',844,385,127,0,0,0,0,843,0,0,0,19),
(N'Table3B',N'T3b_L2d_Ca2',916,410,30,0,0,0,0,916,0,0,0,0),
(N'Table3B',N'T3b_L2d_Ca3',924,413,19,0,0,0,0,924,0,0,0,0),
(N'Table3B',N'T3b_L2d_Ca4',870,391,95,0,0,0,0,870,0,0,0,0),
(N'Table3B',N'T3b_L2d_Ca5',850,380,126,0,0,0,0,847,0,0,0,91),
(N'Table3B',N'T3b_L2d_Ca',744,340,272,0,0,0,0,740,0,0,0,111),
(N'Table3B',N'T3b_L2d_Cb',693,318,345,0,0,0,0,637,0,0,0,23442),
(N'Table3B',N'T3b_L2d_Cd',656,285,415,0,0,0,0,589,0,0,0,23442),
(N'Table3B',N'T3b_L2_Ca1',922,0,434,0,0,0,0,829,0,0,0,319),
(N'Table3B',N'T3b_L2_Ca2',1019,0,337,0,0,0,0,987,0,0,0,493),
(N'Table3B',N'T3b_L2_Ca3',1196,0,160,0,0,0,0,1191,0,0,0,41),
(N'Table3B',N'T3b_L2_Ca4',921,0,435,0,0,0,0,745,0,0,0,897),
(N'Table3B',N'T3b_L2_Ca5',776,0,580,0,0,0,0,428,0,0,0,2992),
(N'Table3B',N'T3b_L2_Ca',744,0,612,0,0,0,0,202,0,0,0,3750),
(N'Table3B',N'T3b_L2_Cb',737,44,575,0,0,0,0,71,0,0,0,24643),
(N'Table3B',N'T3b_L2_Cd',928,0,428,0,0,0,0,78,0,0,0,24643),
(N'Table3B',N'T3b_L3_Ca1',582,184,590,0,0,0,0,358,0,0,0,9986),
(N'Table3B',N'T3b_L3_Ca2',611,195,550,0,0,0,0,365,0,0,0,11008),
(N'Table3B',N'T3b_L3_Ca3',614,251,491,0,0,0,0,549,0,0,0,228),
(N'Table3B',N'T3b_L3_Ca4',770,165,421,0,0,0,0,323,0,0,0,10635),
(N'Table3B',N'T3b_L3_Ca5',875,76,405,0,0,0,0,143,0,0,0,7113),
(N'Table3B',N'T3b_L3_Ca',1055,0,301,0,0,0,0,43,0,0,0,11934),
(N'Table3B',N'T3b_L3_Cb',1288,5,63,0,0,0,0,7,0,0,0,48209),
(N'Table3B',N'T3b_L3_Cd',1308,0,48,0,0,0,0,8,0,0,0,50142),
(N'Table3B',N'T3b_L4_Ca1',631,159,566,0,0,0,0,309,0,0,0,3593),
(N'Table3B',N'T3b_L4_Ca2',659,262,435,0,0,0,0,626,0,0,0,389),
(N'Table3B',N'T3b_L4_Ca3',827,316,213,0,0,0,0,818,0,0,0,1401),
(N'Table3B',N'T3b_L4_Ca4',679,161,516,0,0,0,0,364,0,0,0,3777),
(N'Table3B',N'T3b_L4_Ca5',774,88,494,0,0,0,0,195,0,0,0,8847),
(N'Table3B',N'T3b_L4_Ca',958,0,398,0,0,0,0,80,0,0,0,13052),
(N'Table3B',N'T3b_L4_Cb',1040,22,294,0,0,0,0,26,0,0,0,10473),
(N'Table3B',N'T3b_L4_Cd',1193,0,163,0,0,0,0,27,0,0,0,14002),
(N'Table3B',N'T3b_L5_Ca1',917,96,343,0,0,0,0,141,0,0,0,77872),
(N'Table3B',N'T3b_L5_Ca2',662,139,555,0,0,0,0,231,0,0,0,75760),
(N'Table3B',N'T3b_L5_Ca3',560,179,617,0,0,0,0,335,0,0,0,6321),
(N'Table3B',N'T3b_L5_Ca4',974,106,276,0,0,0,0,206,0,0,0,80826),
(N'Table3B',N'T3b_L5_Ca5',1208,47,101,0,0,0,0,86,0,0,0,174802),
(N'Table3B',N'T3b_L5_Ca',1324,0,32,0,0,0,0,9,0,0,0,188226),
(N'Table3B',N'T3b_L5_Cb',1344,0,12,0,0,0,0,2,0,0,0,129561),
(N'Table3B',N'T3b_L5_Cd',1350,0,6,0,0,0,0,1,0,0,0,229147),
(N'Table3B',N'T3b_L6_Ca1',663,192,501,0,0,0,0,374,0,0,0,3092),
(N'Table3B',N'T3b_L6_Ca2',616,215,525,0,0,0,0,499,0,0,0,11032),
(N'Table3B',N'T3b_L6_Ca3',730,283,343,0,0,0,0,708,0,0,0,424),
(N'Table3B',N'T3b_L6_Ca4',691,183,482,0,0,0,0,397,0,0,0,5953),
(N'Table3B',N'T3b_L6_Ca5',824,81,451,0,0,0,0,202,0,0,0,28679),
(N'Table3B',N'T3b_L6_Ca',989,0,367,0,0,0,0,99,0,0,0,43703),
(N'Table3B',N'T3b_L6_Cb',1165,24,167,0,0,0,0,45,0,0,0,6992),
(N'Table3B',N'T3b_L6_Cd',1238,0,118,0,0,0,0,53,0,0,0,49835),
(N'Table3B',N'T3b_L7_Ca1',860,125,371,0,0,0,0,160,0,0,0,27279),
(N'Table3B',N'T3b_L7_Ca2',626,168,562,0,0,0,0,332,0,0,0,4854),
(N'Table3B',N'T3b_L7_Ca3',627,226,503,0,0,0,0,494,0,0,0,1159),
(N'Table3B',N'T3b_L7_Ca4',930,131,295,0,0,0,0,274,0,0,0,32774),
(N'Table3B',N'T3b_L7_Ca5',1136,47,173,0,0,0,0,121,0,0,0,160486),
(N'Table3B',N'T3b_L7_Ca',1261,0,95,0,0,0,0,33,0,0,0,169634),
(N'Table3B',N'T3b_L7_Cb',1235,12,109,0,0,0,0,23,0,0,0,25542),
(N'Table3B',N'T3b_L7_Cc',1250,31,75,0,0,0,0,17,0,0,0,41476),
(N'Table3B',N'T3b_L7_Cd',1333,0,23,0,0,0,0,12,0,0,0,208451),
(N'Table3B',N'T3b_L8_Ca1',1037,70,249,0,0,0,0,97,0,0,0,81968),
(N'Table3B',N'T3b_L8_Ca2',798,105,453,0,0,0,0,187,0,0,0,77245),
(N'Table3B',N'T3b_L8_Ca3',622,147,587,0,0,0,0,257,0,0,0,6827),
(N'Table3B',N'T3b_L8_Ca4',1072,75,209,0,0,0,0,176,0,0,0,93770),
(N'Table3B',N'T3b_L8_Ca5',1277,24,55,0,0,0,0,72,0,0,0,232288),
(N'Table3B',N'T3b_L8_Ca',1347,0,9,0,0,0,0,6,0,0,0,246662),
(N'Table3B',N'T3b_L8_Cb',1354,0,2,0,0,0,0,1,0,0,0,141396),
(N'Table3B',N'T3b_L8_Cc',1250,31,75,0,0,0,0,17,0,0,0,41476),
(N'Table3B',N'T3b_L8_Cd',1356,0,0,0,0,0,0,0,0,0,135,312739),
(N'Table3B',N'T3b_L12_Ca',1233,65,58,0,0,0,0,5,0,0,0,150207),
(N'Table4',N'T4_L1_Ca',1353,0,3,0,0,0,0,0,0,0,19,208355),
(N'Table4',N'T4_L2_Ca',1342,3,11,0,0,0,0,3,0,0,0,43537),
(N'Table4',N'T4_L3_Ca',1328,3,25,0,0,0,0,3,0,0,0,26618),
(N'Table4',N'T4_L4_Ca',1315,4,37,0,0,0,0,13,0,0,0,29462),
(N'Table4',N'T4_L5_Ca',1337,2,17,0,0,0,0,17,0,0,0,184023),
(N'Table4',N'T4_L6_Ca',1356,0,0,0,0,0,0,0,0,0,135,312739),
(N'Table4',N'T4_L7_Ca',1293,6,57,0,0,0,0,12,0,0,0,19571),
(N'Table4',N'T4_L7_Cb',1351,1,4,0,0,0,0,0,0,0,25,64529),
(N'Table4',N'T4_L8a_Ca',1329,14,13,0,0,0,0,19,0,0,0,99554),
(N'Table4',N'T4_L8a_Cb',1351,5,0,0,0,0,0,3,0,0,0,135470),
(N'Table4',N'T4_L8b_Ca',1093,211,52,0,0,0,0,889,0,0,0,11813),
(N'Table4',N'T4_L8b_Cb',1044,223,89,0,0,0,0,918,0,0,0,7044),
(N'Table4',N'T4_L8_Ca',1336,10,10,0,0,0,0,15,0,0,0,99554),
(N'Table4',N'T4_L8_Cb',1351,5,0,0,0,0,0,3,0,0,0,135470),
(N'Table4',N'T4_L9a_Ca',788,125,443,0,0,0,0,721,0,0,0,818),
(N'Table4',N'T4_L9a_Cb',1324,12,20,0,0,0,0,14,0,0,0,19037),
(N'Table4',N'T4_L9_Ca',631,97,628,0,0,0,0,495,0,0,0,1457),
(N'Table4',N'T4_L9_Cb',1344,6,6,0,0,0,0,5,0,0,0,32567),
(N'Table4',N'T4_L10a_other',0,1250,1,0,0,0,105,0,0,0,NULL,NULL),
(N'Table4',N'T4_L10a_Ca',967,363,26,0,0,0,0,921,0,0,0,2678),
(N'Table4',N'T4_L10a_Cb',968,357,31,0,0,0,0,894,0,0,0,7296),
(N'Table4',N'T4_L10b_Ca',1012,319,25,0,0,0,0,837,0,0,0,6836),
(N'Table4',N'T4_L10b_Cb',966,315,75,0,0,0,0,838,0,0,0,3955),
(N'Table4',N'T4_L10_Ca',1043,266,47,0,0,0,0,824,0,0,0,6836),
(N'Table4',N'T4_L10_Cb',993,263,100,0,0,0,0,796,0,0,0,7578),
(N'Table4',N'T4_L11_Ca',1292,12,52,0,0,0,0,20,0,0,0,24740),
(N'Table4',N'T4_L11_Cb',1346,6,4,0,0,0,0,4,0,0,0,64929),
(N'Table4',N'T4_L12_Ca',1346,4,6,0,0,0,0,7,0,0,0,109624),
(N'Table4',N'T4_L12_Cb',1356,0,0,0,0,0,0,0,0,0,101,203115),
(N'Table4',N'T4_L13a_Ca',921,435,0,0,0,0,0,537,0,0,0,3276783),
(N'Table4',N'T4_L13a_Cb',871,484,1,0,0,0,0,639,0,0,0,224182),
(N'Table4',N'T4_L13a_Cc',804,552,0,0,0,0,0,776,0,0,0,40147),
(N'Table4',N'T4_L13a_Cd',864,488,4,0,0,0,0,667,0,0,0,283912),
(N'Table4',N'T4_L13a_Ce',939,416,1,0,0,0,0,474,0,0,0,3784877),
(N'Table4',N'T4_L13b_Ca',1027,323,6,0,0,0,0,342,0,0,0,1503923),
(N'Table4',N'T4_L13b_Cb',976,375,5,0,0,0,0,435,0,0,0,140092),
(N'Table4',N'T4_L13b_Cc',873,480,3,0,0,0,0,752,0,0,0,116182),
(N'Table4',N'T4_L13b_Cd',931,422,3,0,0,0,0,610,0,0,0,362016),
(N'Table4',N'T4_L13b_Ce',1065,289,2,0,0,0,0,283,0,0,0,1631723),
(N'Table4',N'T4_L13c_Ca',1124,226,6,0,0,0,0,254,0,0,0,3276783),
(N'Table4',N'T4_L13c_Cb',1047,304,5,0,0,0,0,399,0,0,0,224182),
(N'Table4',N'T4_L13c_Cc',915,438,3,0,0,0,0,786,0,0,0,116182),
(N'Table4',N'T4_L13c_Cd',1001,352,3,0,0,0,0,581,0,0,0,362016),
(N'Table4',N'T4_L13c_Ce',1134,220,2,0,0,0,0,226,0,0,0,3794135),
(N'Table4',N'T4_L14_Ca',170,1182,4,0,0,0,0,2,0,0,0,30978),
(N'Table4',N'T4_L15_Ca',165,1182,9,0,0,0,0,0,0,0,19,64641),
(N'Table4',N'T4_L16_Ca',1092,38,226,0,0,0,0,189,0,0,0,95619),
(N'Table4',N'T4_L17_Ca',278,1058,20,0,0,0,0,7,0,0,0,14541),
(N'Table4',N'T4_L18_Ca',270,1061,25,0,0,0,0,8,0,0,0,4512),
(N'Table4',N'T4_L19_Ca',265,1060,31,0,0,0,0,6,0,0,0,21748),
(N'Table4',N'T4_L20_Ca',246,1060,50,0,0,0,0,10,0,0,0,5303),
(N'Table4',N'T4_L21a_Ca',231,1071,54,0,0,0,0,70,0,0,0,10152),
(N'Table4',N'T4_L21_Ca',261,1062,33,0,0,0,0,21,0,0,0,8185),
(N'Table4',N'T4_L22_Ca',251,1061,44,0,0,0,0,19,0,0,0,9316),
(N'Table4',N'T4_L23_Ca',1224,13,119,0,0,0,0,41,0,0,0,32686),
(N'Table4',N'T4_L24_Ca',1251,85,20,0,0,0,0,625,0,0,0,53811),
(N'Table4',N'T4_L25_Ca',1248,9,99,0,0,0,0,23,0,0,0,5701),
(N'Table4',N'T4_L26_Ca',1258,96,2,0,0,0,0,757,0,0,0,206294);

CREATE TABLE #Observations(Worksheet sysname, FieldCode sysname, RawValue nvarchar(max));

INSERT #Observations SELECT N'Table3A',v.FieldCode,v.RawValue FROM raw.PatientTable3A CROSS APPLY (VALUES
(N'T3a_L1_Ca',[T3a_L1_Ca]),
(N'T3a_L1_Cb',[T3a_L1_Cb]),
(N'T3a_L2_Ca',[T3a_L2_Ca]),
(N'T3a_L2_Cb',[T3a_L2_Cb]),
(N'T3a_L3_Ca',[T3a_L3_Ca]),
(N'T3a_L3_Cb',[T3a_L3_Cb]),
(N'T3a_L4_Ca',[T3a_L4_Ca]),
(N'T3a_L4_Cb',[T3a_L4_Cb]),
(N'T3a_L5_Ca',[T3a_L5_Ca]),
(N'T3a_L5_Cb',[T3a_L5_Cb]),
(N'T3a_L6_Ca',[T3a_L6_Ca]),
(N'T3a_L6_Cb',[T3a_L6_Cb]),
(N'T3a_L7_Ca',[T3a_L7_Ca]),
(N'T3a_L7_Cb',[T3a_L7_Cb]),
(N'T3a_L8_Ca',[T3a_L8_Ca]),
(N'T3a_L8_Cb',[T3a_L8_Cb]),
(N'T3a_L9_Ca',[T3a_L9_Ca]),
(N'T3a_L9_Cb',[T3a_L9_Cb]),
(N'T3a_L10_Ca',[T3a_L10_Ca]),
(N'T3a_L10_Cb',[T3a_L10_Cb]),
(N'T3a_L11_Ca',[T3a_L11_Ca]),
(N'T3a_L11_Cb',[T3a_L11_Cb]),
(N'T3a_L12_Ca',[T3a_L12_Ca]),
(N'T3a_L12_Cb',[T3a_L12_Cb]),
(N'T3a_L13_Ca',[T3a_L13_Ca]),
(N'T3a_L13_Cb',[T3a_L13_Cb]),
(N'T3a_L14_Ca',[T3a_L14_Ca]),
(N'T3a_L14_Cb',[T3a_L14_Cb]),
(N'T3a_L15_Ca',[T3a_L15_Ca]),
(N'T3a_L15_Cb',[T3a_L15_Cb]),
(N'T3a_L16_Ca',[T3a_L16_Ca]),
(N'T3a_L16_Cb',[T3a_L16_Cb]),
(N'T3a_L17_Ca',[T3a_L17_Ca]),
(N'T3a_L17_Cb',[T3a_L17_Cb]),
(N'T3a_L18_Ca',[T3a_L18_Ca]),
(N'T3a_L18_Cb',[T3a_L18_Cb]),
(N'T3a_L19_Ca',[T3a_L19_Ca]),
(N'T3a_L19_Cb',[T3a_L19_Cb]),
(N'T3a_L20_Ca',[T3a_L20_Ca]),
(N'T3a_L20_Cb',[T3a_L20_Cb]),
(N'T3a_L21_Ca',[T3a_L21_Ca]),
(N'T3a_L21_Cb',[T3a_L21_Cb]),
(N'T3a_L22_Ca',[T3a_L22_Ca]),
(N'T3a_L22_Cb',[T3a_L22_Cb]),
(N'T3a_L23_Ca',[T3a_L23_Ca]),
(N'T3a_L23_Cb',[T3a_L23_Cb]),
(N'T3a_L24_Ca',[T3a_L24_Ca]),
(N'T3a_L24_Cb',[T3a_L24_Cb]),
(N'T3a_L25_Ca',[T3a_L25_Ca]),
(N'T3a_L25_Cb',[T3a_L25_Cb]),
(N'T3a_L26_Ca',[T3a_L26_Ca]),
(N'T3a_L26_Cb',[T3a_L26_Cb]),
(N'T3a_L27_Ca',[T3a_L27_Ca]),
(N'T3a_L27_Cb',[T3a_L27_Cb]),
(N'T3a_L28_Ca',[T3a_L28_Ca]),
(N'T3a_L28_Cb',[T3a_L28_Cb]),
(N'T3a_L29_Ca',[T3a_L29_Ca]),
(N'T3a_L29_Cb',[T3a_L29_Cb]),
(N'T3a_L30_Ca',[T3a_L30_Ca]),
(N'T3a_L30_Cb',[T3a_L30_Cb]),
(N'T3a_L31_Ca',[T3a_L31_Ca]),
(N'T3a_L31_Cb',[T3a_L31_Cb]),
(N'T3a_L32_Ca',[T3a_L32_Ca]),
(N'T3a_L32_Cb',[T3a_L32_Cb]),
(N'T3a_L33_Ca',[T3a_L33_Ca]),
(N'T3a_L33_Cb',[T3a_L33_Cb]),
(N'T3a_L34_Ca',[T3a_L34_Ca]),
(N'T3a_L34_Cb',[T3a_L34_Cb]),
(N'T3a_L35_Ca',[T3a_L35_Ca]),
(N'T3a_L35_Cb',[T3a_L35_Cb]),
(N'T3a_L36_Ca',[T3a_L36_Ca]),
(N'T3a_L36_Cb',[T3a_L36_Cb]),
(N'T3a_L37_Ca',[T3a_L37_Ca]),
(N'T3a_L37_Cb',[T3a_L37_Cb]),
(N'T3a_L38_Ca',[T3a_L38_Ca]),
(N'T3a_L38_Cb',[T3a_L38_Cb]),
(N'T3a_L39_Ca',[T3a_L39_Ca]),
(N'T3a_L39_Cb',[T3a_L39_Cb])) v(FieldCode,RawValue);

INSERT #Observations SELECT N'Table3B',v.FieldCode,v.RawValue FROM raw.PatientTable3B CROSS APPLY (VALUES
(N'T3b_L1a_Ca1',[T3b_L1a_Ca1]),
(N'T3b_L1a_Ca2',[T3b_L1a_Ca2]),
(N'T3b_L1a_Ca3',[T3b_L1a_Ca3]),
(N'T3b_L1a_Ca4',[T3b_L1a_Ca4]),
(N'T3b_L1a_Ca5',[T3b_L1a_Ca5]),
(N'T3b_L1a_Ca',[T3b_L1a_Ca]),
(N'T3b_L1a_Cb',[T3b_L1a_Cb]),
(N'T3b_L1a_Cd',[T3b_L1a_Cd]),
(N'T3b_L1b_Ca1',[T3b_L1b_Ca1]),
(N'T3b_L1b_Ca2',[T3b_L1b_Ca2]),
(N'T3b_L1b_Ca3',[T3b_L1b_Ca3]),
(N'T3b_L1b_Ca4',[T3b_L1b_Ca4]),
(N'T3b_L1b_Ca5',[T3b_L1b_Ca5]),
(N'T3b_L1b_Ca',[T3b_L1b_Ca]),
(N'T3b_L1b_Cb',[T3b_L1b_Cb]),
(N'T3b_L1b_Cd',[T3b_L1b_Cd]),
(N'T3b_L1c_Ca1',[T3b_L1c_Ca1]),
(N'T3b_L1c_Ca2',[T3b_L1c_Ca2]),
(N'T3b_L1c_Ca3',[T3b_L1c_Ca3]),
(N'T3b_L1c_Ca4',[T3b_L1c_Ca4]),
(N'T3b_L1c_Ca5',[T3b_L1c_Ca5]),
(N'T3b_L1c_Ca',[T3b_L1c_Ca]),
(N'T3b_L1c_Cb',[T3b_L1c_Cb]),
(N'T3b_L1c_Cd',[T3b_L1c_Cd]),
(N'T3b_L1d_Ca1',[T3b_L1d_Ca1]),
(N'T3b_L1d_Ca2',[T3b_L1d_Ca2]),
(N'T3b_L1d_Ca3',[T3b_L1d_Ca3]),
(N'T3b_L1d_Ca4',[T3b_L1d_Ca4]),
(N'T3b_L1d_Ca5',[T3b_L1d_Ca5]),
(N'T3b_L1d_Ca',[T3b_L1d_Ca]),
(N'T3b_L1d_Cb',[T3b_L1d_Cb]),
(N'T3b_L1d_Cd',[T3b_L1d_Cd]),
(N'T3b_L1e_Ca1',[T3b_L1e_Ca1]),
(N'T3b_L1e_Ca2',[T3b_L1e_Ca2]),
(N'T3b_L1e_Ca3',[T3b_L1e_Ca3]),
(N'T3b_L1e_Ca4',[T3b_L1e_Ca4]),
(N'T3b_L1e_Ca5',[T3b_L1e_Ca5]),
(N'T3b_L1e_Ca',[T3b_L1e_Ca]),
(N'T3b_L1e_Cb',[T3b_L1e_Cb]),
(N'T3b_L1e_Cd',[T3b_L1e_Cd]),
(N'T3b_L1f_Ca1',[T3b_L1f_Ca1]),
(N'T3b_L1f_Ca2',[T3b_L1f_Ca2]),
(N'T3b_L1f_Ca3',[T3b_L1f_Ca3]),
(N'T3b_L1f_Ca4',[T3b_L1f_Ca4]),
(N'T3b_L1f_Ca5',[T3b_L1f_Ca5]),
(N'T3b_L1f_Ca',[T3b_L1f_Ca]),
(N'T3b_L1f_Cb',[T3b_L1f_Cb]),
(N'T3b_L1f_Cd',[T3b_L1f_Cd]),
(N'T3b_L1g_Ca1',[T3b_L1g_Ca1]),
(N'T3b_L1g_Ca2',[T3b_L1g_Ca2]),
(N'T3b_L1g_Ca3',[T3b_L1g_Ca3]),
(N'T3b_L1g_Ca4',[T3b_L1g_Ca4]),
(N'T3b_L1g_Ca5',[T3b_L1g_Ca5]),
(N'T3b_L1g_Ca',[T3b_L1g_Ca]),
(N'T3b_L1g_Cb',[T3b_L1g_Cb]),
(N'T3b_L1g_Cd',[T3b_L1g_Cd]),
(N'T3b_L1_Ca1',[T3b_L1_Ca1]),
(N'T3b_L1_Ca2',[T3b_L1_Ca2]),
(N'T3b_L1_Ca3',[T3b_L1_Ca3]),
(N'T3b_L1_Ca4',[T3b_L1_Ca4]),
(N'T3b_L1_Ca5',[T3b_L1_Ca5]),
(N'T3b_L1_Ca',[T3b_L1_Ca]),
(N'T3b_L1_Cb',[T3b_L1_Cb]),
(N'T3b_L1_Cd',[T3b_L1_Cd]),
(N'T3b_L2a_Ca1',[T3b_L2a_Ca1]),
(N'T3b_L2a_Ca2',[T3b_L2a_Ca2]),
(N'T3b_L2a_Ca3',[T3b_L2a_Ca3]),
(N'T3b_L2a_Ca4',[T3b_L2a_Ca4]),
(N'T3b_L2a_Ca5',[T3b_L2a_Ca5]),
(N'T3b_L2a_Ca',[T3b_L2a_Ca]),
(N'T3b_L2a_Cb',[T3b_L2a_Cb]),
(N'T3b_L2a_Cd',[T3b_L2a_Cd]),
(N'T3b_L2b_Ca1',[T3b_L2b_Ca1]),
(N'T3b_L2b_Ca2',[T3b_L2b_Ca2]),
(N'T3b_L2b_Ca3',[T3b_L2b_Ca3]),
(N'T3b_L2b_Ca4',[T3b_L2b_Ca4]),
(N'T3b_L2b_Ca5',[T3b_L2b_Ca5]),
(N'T3b_L2b_Ca',[T3b_L2b_Ca]),
(N'T3b_L2b_Cb',[T3b_L2b_Cb]),
(N'T3b_L2b_Cd',[T3b_L2b_Cd]),
(N'T3b_L2c_Ca1',[T3b_L2c_Ca1]),
(N'T3b_L2c_Ca2',[T3b_L2c_Ca2]),
(N'T3b_L2c_Ca3',[T3b_L2c_Ca3]),
(N'T3b_L2c_Ca4',[T3b_L2c_Ca4]),
(N'T3b_L2c_Ca5',[T3b_L2c_Ca5]),
(N'T3b_L2c_Ca',[T3b_L2c_Ca]),
(N'T3b_L2c_Cb',[T3b_L2c_Cb]),
(N'T3b_L2c_Cd',[T3b_L2c_Cd]),
(N'T3b_L2d_Ca1',[T3b_L2d_Ca1]),
(N'T3b_L2d_Ca2',[T3b_L2d_Ca2]),
(N'T3b_L2d_Ca3',[T3b_L2d_Ca3]),
(N'T3b_L2d_Ca4',[T3b_L2d_Ca4]),
(N'T3b_L2d_Ca5',[T3b_L2d_Ca5]),
(N'T3b_L2d_Ca',[T3b_L2d_Ca]),
(N'T3b_L2d_Cb',[T3b_L2d_Cb]),
(N'T3b_L2d_Cd',[T3b_L2d_Cd]),
(N'T3b_L2_Ca1',[T3b_L2_Ca1]),
(N'T3b_L2_Ca2',[T3b_L2_Ca2]),
(N'T3b_L2_Ca3',[T3b_L2_Ca3]),
(N'T3b_L2_Ca4',[T3b_L2_Ca4]),
(N'T3b_L2_Ca5',[T3b_L2_Ca5]),
(N'T3b_L2_Ca',[T3b_L2_Ca]),
(N'T3b_L2_Cb',[T3b_L2_Cb]),
(N'T3b_L2_Cd',[T3b_L2_Cd]),
(N'T3b_L3_Ca1',[T3b_L3_Ca1]),
(N'T3b_L3_Ca2',[T3b_L3_Ca2]),
(N'T3b_L3_Ca3',[T3b_L3_Ca3]),
(N'T3b_L3_Ca4',[T3b_L3_Ca4]),
(N'T3b_L3_Ca5',[T3b_L3_Ca5]),
(N'T3b_L3_Ca',[T3b_L3_Ca]),
(N'T3b_L3_Cb',[T3b_L3_Cb]),
(N'T3b_L3_Cd',[T3b_L3_Cd]),
(N'T3b_L4_Ca1',[T3b_L4_Ca1]),
(N'T3b_L4_Ca2',[T3b_L4_Ca2]),
(N'T3b_L4_Ca3',[T3b_L4_Ca3]),
(N'T3b_L4_Ca4',[T3b_L4_Ca4]),
(N'T3b_L4_Ca5',[T3b_L4_Ca5]),
(N'T3b_L4_Ca',[T3b_L4_Ca]),
(N'T3b_L4_Cb',[T3b_L4_Cb]),
(N'T3b_L4_Cd',[T3b_L4_Cd]),
(N'T3b_L5_Ca1',[T3b_L5_Ca1]),
(N'T3b_L5_Ca2',[T3b_L5_Ca2]),
(N'T3b_L5_Ca3',[T3b_L5_Ca3]),
(N'T3b_L5_Ca4',[T3b_L5_Ca4]),
(N'T3b_L5_Ca5',[T3b_L5_Ca5]),
(N'T3b_L5_Ca',[T3b_L5_Ca]),
(N'T3b_L5_Cb',[T3b_L5_Cb]),
(N'T3b_L5_Cd',[T3b_L5_Cd]),
(N'T3b_L6_Ca1',[T3b_L6_Ca1]),
(N'T3b_L6_Ca2',[T3b_L6_Ca2]),
(N'T3b_L6_Ca3',[T3b_L6_Ca3]),
(N'T3b_L6_Ca4',[T3b_L6_Ca4]),
(N'T3b_L6_Ca5',[T3b_L6_Ca5]),
(N'T3b_L6_Ca',[T3b_L6_Ca]),
(N'T3b_L6_Cb',[T3b_L6_Cb]),
(N'T3b_L6_Cd',[T3b_L6_Cd]),
(N'T3b_L7_Ca1',[T3b_L7_Ca1]),
(N'T3b_L7_Ca2',[T3b_L7_Ca2]),
(N'T3b_L7_Ca3',[T3b_L7_Ca3]),
(N'T3b_L7_Ca4',[T3b_L7_Ca4]),
(N'T3b_L7_Ca5',[T3b_L7_Ca5]),
(N'T3b_L7_Ca',[T3b_L7_Ca]),
(N'T3b_L7_Cb',[T3b_L7_Cb]),
(N'T3b_L7_Cc',[T3b_L7_Cc]),
(N'T3b_L7_Cd',[T3b_L7_Cd]),
(N'T3b_L8_Ca1',[T3b_L8_Ca1]),
(N'T3b_L8_Ca2',[T3b_L8_Ca2]),
(N'T3b_L8_Ca3',[T3b_L8_Ca3]),
(N'T3b_L8_Ca4',[T3b_L8_Ca4]),
(N'T3b_L8_Ca5',[T3b_L8_Ca5]),
(N'T3b_L8_Ca',[T3b_L8_Ca]),
(N'T3b_L8_Cb',[T3b_L8_Cb]),
(N'T3b_L8_Cc',[T3b_L8_Cc]),
(N'T3b_L8_Cd',[T3b_L8_Cd]),
(N'T3b_L12_Ca',[T3b_L12_Ca])) v(FieldCode,RawValue);

INSERT #Observations SELECT N'Table4',v.FieldCode,v.RawValue FROM raw.PatientTable4 CROSS APPLY (VALUES
(N'T4_L1_Ca',[T4_L1_Ca]),
(N'T4_L2_Ca',[T4_L2_Ca]),
(N'T4_L3_Ca',[T4_L3_Ca]),
(N'T4_L4_Ca',[T4_L4_Ca]),
(N'T4_L5_Ca',[T4_L5_Ca]),
(N'T4_L6_Ca',[T4_L6_Ca]),
(N'T4_L7_Ca',[T4_L7_Ca]),
(N'T4_L7_Cb',[T4_L7_Cb]),
(N'T4_L8a_Ca',[T4_L8a_Ca]),
(N'T4_L8a_Cb',[T4_L8a_Cb]),
(N'T4_L8b_Ca',[T4_L8b_Ca]),
(N'T4_L8b_Cb',[T4_L8b_Cb]),
(N'T4_L8_Ca',[T4_L8_Ca]),
(N'T4_L8_Cb',[T4_L8_Cb]),
(N'T4_L9a_Ca',[T4_L9a_Ca]),
(N'T4_L9a_Cb',[T4_L9a_Cb]),
(N'T4_L9_Ca',[T4_L9_Ca]),
(N'T4_L9_Cb',[T4_L9_Cb]),
(N'T4_L10a_other',[T4_L10a_other]),
(N'T4_L10a_Ca',[T4_L10a_Ca]),
(N'T4_L10a_Cb',[T4_L10a_Cb]),
(N'T4_L10b_Ca',[T4_L10b_Ca]),
(N'T4_L10b_Cb',[T4_L10b_Cb]),
(N'T4_L10_Ca',[T4_L10_Ca]),
(N'T4_L10_Cb',[T4_L10_Cb]),
(N'T4_L11_Ca',[T4_L11_Ca]),
(N'T4_L11_Cb',[T4_L11_Cb]),
(N'T4_L12_Ca',[T4_L12_Ca]),
(N'T4_L12_Cb',[T4_L12_Cb]),
(N'T4_L13a_Ca',[T4_L13a_Ca]),
(N'T4_L13a_Cb',[T4_L13a_Cb]),
(N'T4_L13a_Cc',[T4_L13a_Cc]),
(N'T4_L13a_Cd',[T4_L13a_Cd]),
(N'T4_L13a_Ce',[T4_L13a_Ce]),
(N'T4_L13b_Ca',[T4_L13b_Ca]),
(N'T4_L13b_Cb',[T4_L13b_Cb]),
(N'T4_L13b_Cc',[T4_L13b_Cc]),
(N'T4_L13b_Cd',[T4_L13b_Cd]),
(N'T4_L13b_Ce',[T4_L13b_Ce]),
(N'T4_L13c_Ca',[T4_L13c_Ca]),
(N'T4_L13c_Cb',[T4_L13c_Cb]),
(N'T4_L13c_Cc',[T4_L13c_Cc]),
(N'T4_L13c_Cd',[T4_L13c_Cd]),
(N'T4_L13c_Ce',[T4_L13c_Ce]),
(N'T4_L14_Ca',[T4_L14_Ca]),
(N'T4_L15_Ca',[T4_L15_Ca]),
(N'T4_L16_Ca',[T4_L16_Ca]),
(N'T4_L17_Ca',[T4_L17_Ca]),
(N'T4_L18_Ca',[T4_L18_Ca]),
(N'T4_L19_Ca',[T4_L19_Ca]),
(N'T4_L20_Ca',[T4_L20_Ca]),
(N'T4_L21a_Ca',[T4_L21a_Ca]),
(N'T4_L21_Ca',[T4_L21_Ca]),
(N'T4_L22_Ca',[T4_L22_Ca]),
(N'T4_L23_Ca',[T4_L23_Ca]),
(N'T4_L24_Ca',[T4_L24_Ca]),
(N'T4_L25_Ca',[T4_L25_Ca]),
(N'T4_L26_Ca',[T4_L26_Ca])) v(FieldCode,RawValue);

;WITH Typed AS (SELECT Worksheet,FieldCode,TRIM(RawValue) Token,TRY_CONVERT(decimal(38,6),NULLIF(TRIM(RawValue),N'')) Num FROM #Observations),
Classified AS (SELECT *,CASE WHEN Token IS NULL OR Token=N'' THEN 'BLANK' WHEN Token=N'-' THEN 'NOT_ENTERED' WHEN Token=N'--' THEN 'PATIENT_SUPPRESSED' WHEN Token=N'---' THEN 'CONFIDENTIAL_SUPPRESSED' WHEN FieldCode=N'T4_L10a_other' THEN 'DESCRIPTIVE' WHEN Num IS NOT NULL THEN 'REPORTED' ELSE 'INVALID' END Status FROM Typed)
SELECT Worksheet,FieldCode,SUM(CASE WHEN Status='REPORTED' THEN 1 ELSE 0 END) Reported,SUM(CASE WHEN Status='NOT_ENTERED' THEN 1 ELSE 0 END) NotEntered,SUM(CASE WHEN Status='PATIENT_SUPPRESSED' THEN 1 ELSE 0 END) PatientSuppressed,SUM(CASE WHEN Status='CONFIDENTIAL_SUPPRESSED' THEN 1 ELSE 0 END) ConfidentialSuppressed,SUM(CASE WHEN Status='BLANK' THEN 1 ELSE 0 END) Blank,SUM(CASE WHEN Status='INVALID' THEN 1 ELSE 0 END) Invalid,SUM(CASE WHEN Status='DESCRIPTIVE' THEN 1 ELSE 0 END) Descriptive,SUM(CASE WHEN Status='REPORTED' AND Num=0 THEN 1 ELSE 0 END) Zeros,SUM(CASE WHEN Status='REPORTED' AND Num<0 THEN 1 ELSE 0 END) Negatives,SUM(CASE WHEN Status='REPORTED' AND Num<>FLOOR(Num) THEN 1 ELSE 0 END) Fractional,MIN(CASE WHEN Status='REPORTED' THEN Num END) MinValue,MAX(CASE WHEN Status='REPORTED' THEN Num END) MaxValue INTO #ActualProfile FROM Classified GROUP BY Worksheet,FieldCode;

INSERT #PatientQA SELECT 'PAT-RAW-033', N'D - Values', N'Total nonidentifier observations', 394596, (SELECT COUNT_BIG(*) FROM #Observations);

INSERT #PatientQA SELECT 'PAT-RAW-034', N'D - Values', N'Reported observations', 285070, (SELECT SUM(Reported) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-035', N'D - Values', N'NotEntered observations', 51909, (SELECT SUM(NotEntered) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-036', N'D - Values', N'PatientSuppressed observations', 57512, (SELECT SUM(PatientSuppressed) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-037', N'D - Values', N'ConfidentialSuppressed observations', 0, (SELECT SUM(ConfidentialSuppressed) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-038', N'D - Values', N'Blank observations', 0, (SELECT SUM(Blank) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-039', N'D - Values', N'Invalid observations', 0, (SELECT SUM(Invalid) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-040', N'D - Values', N'Descriptive observations', 105, (SELECT SUM(Descriptive) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-041', N'D - Values', N'Zeros observations', 94762, (SELECT SUM(Zeros) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-042', N'D - Values', N'Negatives observations', 0, (SELECT SUM(Negatives) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-043', N'D - Values', N'Fractional observations', 0, (SELECT SUM(Fractional) FROM #ActualProfile);

INSERT #PatientQA SELECT 'PAT-RAW-044', N'D - Values', N'Field profile differences in either direction', 0, (SELECT (SELECT COUNT(*) FROM (SELECT * FROM #ExpectedProfile EXCEPT SELECT * FROM #ActualProfile) a)+(SELECT COUNT(*) FROM (SELECT * FROM #ActualProfile EXCEPT SELECT * FROM #ExpectedProfile) b));

;WITH V AS (SELECT TRY_CONVERT(decimal(28,6),NULLIF(TRIM(a.T3a_L39_Ca),'')) M,TRY_CONVERT(decimal(28,6),NULLIF(TRIM(a.T3a_L39_Cb),'')) F,TRY_CONVERT(decimal(28,6),NULLIF(TRIM(b.T3b_L8_Cd),'')) R,TRY_CONVERT(decimal(28,6),NULLIF(TRIM(c.T4_L6_Ca),'')) I,TRY_CONVERT(decimal(28,6),NULLIF(TRIM(c.T4_L12_Ca),'')) IA,TRY_CONVERT(decimal(28,6),NULLIF(TRIM(c.T4_L12_Cb),'')) IB FROM raw.PatientTable3A a JOIN raw.PatientTable3B b ON TRIM(a.BHCMISID)=TRIM(b.BHCMISID) JOIN raw.PatientTable4 c ON TRIM(a.BHCMISID)=TRIM(c.BHCMISID)) SELECT *,CASE WHEN M IS NULL OR F IS NULL OR R IS NULL OR I IS NULL OR IA IS NULL OR IB IS NULL THEN 'NOT_EVALUABLE' WHEN M+F=R AND M+F=I AND M+F=IA+IB THEN 'MATCHED' ELSE 'MISMATCHED' END Result INTO #CrossTotals FROM V;

INSERT #PatientQA SELECT 'PAT-RAW-045', N'D - Values', N'Cross worksheet totals MATCHED', 1346, (SELECT COUNT(*) FROM #CrossTotals WHERE Result=N'MATCHED');

INSERT #PatientQA SELECT 'PAT-RAW-046', N'D - Values', N'Cross worksheet totals NOT_EVALUABLE', 10, (SELECT COUNT(*) FROM #CrossTotals WHERE Result=N'NOT_EVALUABLE');

INSERT #PatientQA SELECT 'PAT-RAW-047', N'D - Values', N'Cross worksheet totals MISMATCHED', 0, (SELECT COUNT(*) FROM #CrossTotals WHERE Result=N'MISMATCHED');

INSERT #PatientQA SELECT 'PAT-RAW-048', N'D - Values', N'Authoritative population available', 1356, (SELECT COUNT(*) FROM #CrossTotals WHERE M IS NOT NULL AND F IS NOT NULL);

INSERT #PatientQA SELECT 'PAT-RAW-049', N'E - Audit', N'Original batch audit records', 3, (SELECT COUNT(*) FROM audit.IngestionLog WHERE LoadBatchID=@Batch);

INSERT #PatientQA SELECT 'PAT-RAW-050', N'E - Audit', N'Table3A completed audit record', 1, (SELECT COUNT(*) FROM audit.IngestionLog WHERE LoadBatchID=@Batch AND SourceWorksheet=N'Table3A' AND TargetTable=N'PatientTable3A' AND TargetSchema='raw' AND SourceFileName='H80-2025.xlsx' AND SourceReportingYear=2025 AND SourceRowCount=1356 AND LoadedRowCount=1356 AND LoadStatus='Completed' AND ErrorMessage IS NULL AND LoadCompletedAtUTC>=LoadStartedAtUTC);

INSERT #PatientQA SELECT 'PAT-RAW-051', N'E - Audit', N'Table3B completed audit record', 1, (SELECT COUNT(*) FROM audit.IngestionLog WHERE LoadBatchID=@Batch AND SourceWorksheet=N'Table3B' AND TargetTable=N'PatientTable3B' AND TargetSchema='raw' AND SourceFileName='H80-2025.xlsx' AND SourceReportingYear=2025 AND SourceRowCount=1356 AND LoadedRowCount=1356 AND LoadStatus='Completed' AND ErrorMessage IS NULL AND LoadCompletedAtUTC>=LoadStartedAtUTC);

INSERT #PatientQA SELECT 'PAT-RAW-052', N'E - Audit', N'Table4 completed audit record', 1, (SELECT COUNT(*) FROM audit.IngestionLog WHERE LoadBatchID=@Batch AND SourceWorksheet=N'Table4' AND TargetTable=N'PatientTable4' AND TargetSchema='raw' AND SourceFileName='H80-2025.xlsx' AND SourceReportingYear=2025 AND SourceRowCount=1356 AND LoadedRowCount=1356 AND LoadStatus='Completed' AND ErrorMessage IS NULL AND LoadCompletedAtUTC>=LoadStartedAtUTC);

INSERT #PatientQA SELECT 'PAT-RAW-053', N'E - Audit', N'Other completed patient loads', 0, (SELECT COUNT(*) FROM audit.IngestionLog WHERE TargetSchema='raw' AND TargetTable IN ('PatientTable3A','PatientTable3B','PatientTable4') AND LoadStatus='Completed' AND LoadBatchID<>@Batch);

-- F: final gate and diagnostic grids
SELECT *,CASE WHEN ActualValue=ExpectedValue THEN 'PASS' ELSE 'FAIL' END ValidationResult FROM #PatientQA ORDER BY CheckID;
SELECT Worksheet,SUM(Reported) Reported,SUM(NotEntered) NotEntered,SUM(PatientSuppressed) PatientSuppressed,SUM(ConfidentialSuppressed) ConfidentialSuppressed,SUM(Blank) Blank,SUM(Invalid) Invalid,SUM(Descriptive) Descriptive FROM #ActualProfile GROUP BY Worksheet;
SELECT * FROM #ExpectedProfile EXCEPT SELECT * FROM #ActualProfile;
SELECT * FROM #ActualProfile EXCEPT SELECT * FROM #ExpectedProfile;
SELECT 53 ExpectedChecks,COUNT(*) ExecutedChecks,SUM(CASE WHEN ActualValue=ExpectedValue THEN 1 ELSE 0 END) PassedChecks,SUM(CASE WHEN ActualValue=ExpectedValue THEN 0 ELSE 1 END) FailedChecks,CASE WHEN COUNT(*)=53 AND SUM(CASE WHEN ActualValue=ExpectedValue THEN 1 ELSE 0 END)=53 THEN 'PASS' ELSE 'FAIL' END FinalTechnicalAcceptance, SYSUTCDATETIME() ValidatedAtUTC FROM #PatientQA;

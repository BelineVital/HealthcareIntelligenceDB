-- 020_ValidateStagingPatientData.sql | Phase 05B.1 | v1.2
-- v1.1: Explicit derived-table column aliases in QA-003, 023, 024, 026, 027.
-- v1.2: Explicit database-default collation for temporary text and cross-source comparisons; binary value checks retained.
-- Read-only permanent tables; run in a quiet database session.
USE HealthcareIntelligenceDB;
GO
SET NOCOUNT ON;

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


DROP TABLE IF EXISTS #QA,#Cols,#Constraints,#M,#R,#V,#Expected,#Diff;
CREATE TABLE #QA(CheckID varchar(20) COLLATE DATABASE_DEFAULT PRIMARY KEY,CheckCategory varchar(40) COLLATE DATABASE_DEFAULT,CheckDescription nvarchar(200) COLLATE DATABASE_DEFAULT,ExpectedValue bigint,ActualValue bigint);
CREATE TABLE #Cols(T nvarchar(128) COLLATE DATABASE_DEFAULT,P int,C nvarchar(128) COLLATE DATABASE_DEFAULT,Typ nvarchar(128) COLLATE DATABASE_DEFAULT,L int,N bit,I bit,S int);
INSERT #Cols VALUES
(N'PatientSourceRecord',1,N'PatientSourceRecordID',N'bigint',8,0,1,0),
(N'PatientSourceRecord',2,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientSourceRecord',3,N'RawRecordID',N'bigint',8,0,0,0),
(N'PatientSourceRecord',4,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientSourceRecord',5,N'BHCMISID',N'nvarchar',40,0,0,0),
(N'PatientSourceRecord',6,N'GrantNumber',N'nvarchar',40,1,0,0),
(N'PatientSourceRecord',7,N'LoadBatchID',N'uniqueidentifier',16,0,0,0),
(N'PatientSourceRecord',8,N'StagedAtUTC',N'datetime2',7,0,0,3),
(N'PatientMeasureDefinition',1,N'PatientMeasureDefinitionID',N'int',4,0,1,0),
(N'PatientMeasureDefinition',2,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientMeasureDefinition',3,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientMeasureDefinition',4,N'SourceFieldCode',N'nvarchar',256,0,0,0),
(N'PatientMeasureDefinition',5,N'SourceColumnPosition',N'int',4,0,0,0),
(N'PatientMeasureDefinition',6,N'SourceDescription',N'nvarchar',-1,0,0,0),
(N'PatientMeasureDefinition',7,N'ExpectedValueType',N'varchar',16,0,0,0),
(N'PatientMeasureDefinition',8,N'UnitOfMeasure',N'varchar',20,0,0,0),
(N'PatientMeasureDefinition',9,N'ApplicabilityRule',N'varchar',20,0,0,0),
(N'PatientMeasureDefinition',10,N'StagedAtUTC',N'datetime2',7,0,0,3),
(N'PatientObservation',1,N'PatientObservationID',N'bigint',8,0,1,0),
(N'PatientObservation',2,N'PatientSourceRecordID',N'bigint',8,0,0,0),
(N'PatientObservation',3,N'PatientMeasureDefinitionID',N'int',4,0,0,0),
(N'PatientObservation',4,N'SourceWorksheet',N'nvarchar',256,0,0,0),
(N'PatientObservation',5,N'SourceReportingYear',N'smallint',2,0,0,0),
(N'PatientObservation',6,N'ExpectedValueType',N'varchar',16,0,0,0),
(N'PatientObservation',7,N'OriginalSourceValue',N'nvarchar',-1,1,0,0),
(N'PatientObservation',8,N'NumericValue',N'bigint',8,1,0,0),
(N'PatientObservation',9,N'ValueStatus',N'varchar',24,0,0,0),
(N'PatientObservation',10,N'ReportingApplicability',N'varchar',16,0,0,0),
(N'PatientObservation',11,N'StagedAtUTC',N'datetime2',7,0,0,3);
CREATE TABLE #Constraints(T nvarchar(128) COLLATE DATABASE_DEFAULT,N nvarchar(128) COLLATE DATABASE_DEFAULT,K varchar(2) COLLATE DATABASE_DEFAULT);
INSERT #Constraints VALUES (N'PatientSourceRecord',N'PK_PatientSourceRecord',N'PK'),(N'PatientSourceRecord',N'DF_PatientSourceRecord_UTC',N'D'),(N'PatientSourceRecord',N'UQ_PatientSourceRecord_Raw',N'UQ'),(N'PatientSourceRecord',N'UQ_PatientSourceRecord_Business',N'UQ'),(N'PatientSourceRecord',N'UQ_PatientSourceRecord_Reference',N'UQ'),(N'PatientSourceRecord',N'CK_PatientSourceRecord_Worksheet',N'C'),(N'PatientSourceRecord',N'CK_PatientSourceRecord_Identifier',N'C'),(N'PatientMeasureDefinition',N'PK_PatientMeasureDefinition',N'PK'),(N'PatientMeasureDefinition',N'DF_PatientMeasureDefinition_UTC',N'D'),(N'PatientMeasureDefinition',N'UQ_PatientMeasureDefinition_Field',N'UQ'),(N'PatientMeasureDefinition',N'UQ_PatientMeasureDefinition_Position',N'UQ'),(N'PatientMeasureDefinition',N'UQ_PatientMeasureDefinition_Reference',N'UQ'),(N'PatientMeasureDefinition',N'CK_PatientMeasureDefinition_Worksheet',N'C'),(N'PatientMeasureDefinition',N'CK_PatientMeasureDefinition_Position',N'C'),(N'PatientMeasureDefinition',N'CK_PatientMeasureDefinition_Type',N'C'),(N'PatientMeasureDefinition',N'CK_PatientMeasureDefinition_Applicability',N'C'),(N'PatientObservation',N'PK_PatientObservation',N'PK'),(N'PatientObservation',N'DF_PatientObservation_UTC',N'D'),(N'PatientObservation',N'UQ_PatientObservation_Grain',N'UQ'),(N'PatientObservation',N'FK_PatientObservation_Record',N'F'),(N'PatientObservation',N'FK_PatientObservation_Measure',N'F'),(N'PatientObservation',N'CK_PatientObservation_Status',N'C'),(N'PatientObservation',N'CK_PatientObservation_Applicability',N'C'),(N'PatientObservation',N'CK_PatientObservation_Numeric',N'C'),(N'PatientObservation',N'CK_PatientObservation_Descriptive',N'C'),(N'PatientObservation',N'CK_PatientObservation_Token',N'C');
INSERT #QA SELECT 'PAT-STG-QA-001',N'A - Physical',N'Staging tables present',3,(SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('stg') AND name COLLATE DATABASE_DEFAULT IN (SELECT DISTINCT T FROM #Cols));
INSERT #QA SELECT 'PAT-STG-QA-002',N'A - Physical',N'Column inventory set differences',0,(SELECT COUNT(*) FROM (SELECT * FROM #Cols EXCEPT SELECT t.name COLLATE DATABASE_DEFAULT,c.column_id,c.name COLLATE DATABASE_DEFAULT,TYPE_NAME(c.user_type_id) COLLATE DATABASE_DEFAULT,CONVERT(int,c.max_length),c.is_nullable,c.is_identity,CONVERT(int,c.scale) FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id WHERE t.schema_id=SCHEMA_ID('stg') AND t.name COLLATE DATABASE_DEFAULT IN (SELECT DISTINCT T FROM #Cols)) d);
INSERT #QA SELECT 'PAT-STG-QA-003',N'A - Physical',N'Column inventory set differences',0,(SELECT COUNT(*) FROM (SELECT t.name COLLATE DATABASE_DEFAULT,c.column_id,c.name COLLATE DATABASE_DEFAULT,TYPE_NAME(c.user_type_id) COLLATE DATABASE_DEFAULT,CONVERT(int,c.max_length),c.is_nullable,c.is_identity,CONVERT(int,c.scale) FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id WHERE t.schema_id=SCHEMA_ID('stg') AND t.name COLLATE DATABASE_DEFAULT IN (SELECT DISTINCT T FROM #Cols) EXCEPT SELECT * FROM #Cols) d(TableName,ColumnPosition,ColumnName,DataType,MaxLengthBytes,IsNullable,IsIdentity,Scale));
INSERT #QA SELECT 'PAT-STG-QA-004',N'A - Physical',N'Missing named constraints',0,(SELECT COUNT(*) FROM #Constraints e WHERE NOT EXISTS(SELECT 1 FROM sys.objects o WHERE o.parent_object_id=OBJECT_ID('stg.'+e.T) AND o.name COLLATE DATABASE_DEFAULT=e.N AND o.type COLLATE DATABASE_DEFAULT=e.K));
INSERT #QA SELECT 'PAT-STG-QA-005',N'A - Physical',N'Disabled or untrusted checks and foreign keys',0,(SELECT COUNT(*) FROM (SELECT parent_object_id,is_disabled,is_not_trusted FROM sys.check_constraints UNION ALL SELECT parent_object_id,is_disabled,is_not_trusted FROM sys.foreign_keys) c WHERE parent_object_id IN (SELECT OBJECT_ID('stg.'+T) FROM #Cols) AND (is_disabled=1 OR is_not_trusted=1));
INSERT #QA SELECT 'PAT-STG-QA-006',N'A - Physical',N'Disabled unique indexes',0,(SELECT COUNT(*) FROM sys.indexes WHERE object_id IN (SELECT OBJECT_ID('stg.'+T) FROM #Cols) AND is_unique=1 AND is_disabled=1);
INSERT #QA SELECT 'PAT-STG-QA-007',N'A - Physical',N'Enabled measure lookup index',1,(SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID('stg.PatientObservation') AND name='IX_PatientObservation_Measure' AND is_disabled=0);
INSERT #QA SELECT 'PAT-STG-QA-008',N'B - Grain',N'PatientSourceRecord count',4068,(SELECT COUNT_BIG(*) FROM stg.PatientSourceRecord);
INSERT #QA SELECT 'PAT-STG-QA-009',N'B - Grain',N'PatientSourceRecord duplicate grain',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet,RawRecordID FROM stg.PatientSourceRecord GROUP BY SourceWorksheet,RawRecordID HAVING COUNT(*)>1)d);
INSERT #QA SELECT 'PAT-STG-QA-010',N'B - Grain',N'PatientSourceRecord Table3A',1356,(SELECT COUNT_BIG(*) FROM stg.PatientSourceRecord WHERE SourceWorksheet=N'Table3A');
INSERT #QA SELECT 'PAT-STG-QA-011',N'B - Grain',N'PatientSourceRecord Table3B',1356,(SELECT COUNT_BIG(*) FROM stg.PatientSourceRecord WHERE SourceWorksheet=N'Table3B');
INSERT #QA SELECT 'PAT-STG-QA-012',N'B - Grain',N'PatientSourceRecord Table4',1356,(SELECT COUNT_BIG(*) FROM stg.PatientSourceRecord WHERE SourceWorksheet=N'Table4');
INSERT #QA SELECT 'PAT-STG-QA-013',N'B - Grain',N'PatientMeasureDefinition count',291,(SELECT COUNT_BIG(*) FROM stg.PatientMeasureDefinition);
INSERT #QA SELECT 'PAT-STG-QA-014',N'B - Grain',N'PatientMeasureDefinition duplicate grain',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet,SourceReportingYear,SourceFieldCode FROM stg.PatientMeasureDefinition GROUP BY SourceWorksheet,SourceReportingYear,SourceFieldCode HAVING COUNT(*)>1)d);
INSERT #QA SELECT 'PAT-STG-QA-015',N'B - Grain',N'PatientMeasureDefinition Table3A',78,(SELECT COUNT_BIG(*) FROM stg.PatientMeasureDefinition WHERE SourceWorksheet=N'Table3A');
INSERT #QA SELECT 'PAT-STG-QA-016',N'B - Grain',N'PatientMeasureDefinition Table3B',155,(SELECT COUNT_BIG(*) FROM stg.PatientMeasureDefinition WHERE SourceWorksheet=N'Table3B');
INSERT #QA SELECT 'PAT-STG-QA-017',N'B - Grain',N'PatientMeasureDefinition Table4',58,(SELECT COUNT_BIG(*) FROM stg.PatientMeasureDefinition WHERE SourceWorksheet=N'Table4');
INSERT #QA SELECT 'PAT-STG-QA-018',N'B - Grain',N'PatientObservation count',394596,(SELECT COUNT_BIG(*) FROM stg.PatientObservation);
INSERT #QA SELECT 'PAT-STG-QA-019',N'B - Grain',N'PatientObservation duplicate grain',0,(SELECT COUNT(*) FROM (SELECT PatientSourceRecordID,PatientMeasureDefinitionID FROM stg.PatientObservation GROUP BY PatientSourceRecordID,PatientMeasureDefinitionID HAVING COUNT(*)>1)d);
INSERT #QA SELECT 'PAT-STG-QA-020',N'B - Grain',N'PatientObservation Table3A',105768,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE SourceWorksheet=N'Table3A');
INSERT #QA SELECT 'PAT-STG-QA-021',N'B - Grain',N'PatientObservation Table3B',210180,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE SourceWorksheet=N'Table3B');
INSERT #QA SELECT 'PAT-STG-QA-022',N'B - Grain',N'PatientObservation Table4',78648,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE SourceWorksheet=N'Table4');
CREATE TABLE #M(SourceWorksheet nvarchar(128) COLLATE DATABASE_DEFAULT,SourceReportingYear smallint,SourceFieldCode nvarchar(128) COLLATE DATABASE_DEFAULT,SourceColumnPosition int,SourceDescription nvarchar(max) COLLATE DATABASE_DEFAULT,ExpectedValueType varchar(16) COLLATE DATABASE_DEFAULT,UnitOfMeasure varchar(20) COLLATE DATABASE_DEFAULT,ApplicabilityRule varchar(20) COLLATE DATABASE_DEFAULT);
INSERT #M VALUES
(N'Table3A',2025,N'T3a_L1_Ca',3,N'Under age 1-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L1_Cb',4,N'Under age 1-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L2_Ca',5,N'Age 1-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L2_Cb',6,N'Age 1-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L3_Ca',7,N'Age 2-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L3_Cb',8,N'Age 2-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L4_Ca',9,N'Age 3-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L4_Cb',10,N'Age 3-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L5_Ca',11,N'Age 4-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L5_Cb',12,N'Age 4-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L6_Ca',13,N'Age 5-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L6_Cb',14,N'Age 5-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L7_Ca',15,N'Age 6-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L7_Cb',16,N'Age 6-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L8_Ca',17,N'Age 7-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L8_Cb',18,N'Age 7-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L9_Ca',19,N'Age 8-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L9_Cb',20,N'Age 8-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L10_Ca',21,N'Age 9-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L10_Cb',22,N'Age 9-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L11_Ca',23,N'Age 10-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L11_Cb',24,N'Age 10-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L12_Ca',25,N'Age 11-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L12_Cb',26,N'Age 11-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L13_Ca',27,N'Age 12-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L13_Cb',28,N'Age 12-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L14_Ca',29,N'Age 13-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L14_Cb',30,N'Age 13-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L15_Ca',31,N'Age 14-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L15_Cb',32,N'Age 14-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L16_Ca',33,N'Age 15-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L16_Cb',34,N'Age 15-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L17_Ca',35,N'Age 16-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L17_Cb',36,N'Age 16-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L18_Ca',37,N'Age 17-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L18_Cb',38,N'Age 17-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L19_Ca',39,N'Age 18-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L19_Cb',40,N'Age 18-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L20_Ca',41,N'Age 19-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L20_Cb',42,N'Age 19-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L21_Ca',43,N'Age 20-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L21_Cb',44,N'Age 20-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L22_Ca',45,N'Age 21-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L22_Cb',46,N'Age 21-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L23_Ca',47,N'Age 22-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L23_Cb',48,N'Age 22-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L24_Ca',49,N'Age 23-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L24_Cb',50,N'Age 23-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L25_Ca',51,N'Age 24-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L25_Cb',52,N'Age 24-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L26_Ca',53,N'Ages 25–29-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L26_Cb',54,N'Ages 25–29-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L27_Ca',55,N'Ages 30–34-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L27_Cb',56,N'Ages 30–34-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L28_Ca',57,N'Ages 35–39-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L28_Cb',58,N'Ages 35–39-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L29_Ca',59,N'Ages 40–44-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L29_Cb',60,N'Ages 40–44-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L30_Ca',61,N'Ages 45–49-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L30_Cb',62,N'Ages 45–49-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L31_Ca',63,N'Ages 50–54-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L31_Cb',64,N'Ages 50–54-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L32_Ca',65,N'Ages 55–59-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L32_Cb',66,N'Ages 55–59-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L33_Ca',67,N'Ages 60–64-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L33_Cb',68,N'Ages 60–64-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L34_Ca',69,N'Ages 65–69-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L34_Cb',70,N'Ages 65–69-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L35_Ca',71,N'Ages 70–74-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L35_Cb',72,N'Ages 70–74-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L36_Ca',73,N'Ages 75–79-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L36_Cb',74,N'Ages 75–79-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L37_Ca',75,N'Ages 80–84-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L37_Cb',76,N'Ages 80–84-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L38_Ca',77,N'Age 85 and over-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L38_Cb',78,N'Age 85 and over-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L39_Ca',79,N'Total Patients (Sum of Lines 1-38)-Male Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3A',2025,N'T3a_L39_Cb',80,N'Total Patients (Sum of Lines 1-38)-Female Patients (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca1',3,N'Asian Indian-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca2',4,N'Asian Indian-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca3',5,N'Asian Indian-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca4',6,N'Asian Indian-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca5',7,N'Asian Indian-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Ca',8,N'Asian Indian-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Cb',9,N'Asian Indian-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1a_Cd',10,N'Asian Indian-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca1',11,N'Chinese-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca2',12,N'Chinese-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca3',13,N'Chinese-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca4',14,N'Chinese-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca5',15,N'Chinese-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Ca',16,N'Chinese-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Cb',17,N'Chinese-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1b_Cd',18,N'Chinese-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca1',19,N'Filipino-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca2',20,N'Filipino-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca3',21,N'Filipino-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca4',22,N'Filipino-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca5',23,N'Filipino-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Ca',24,N'Filipino-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Cb',25,N'Filipino-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1c_Cd',26,N'Filipino-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca1',27,N'Japanese-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca2',28,N'Japanese-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca3',29,N'Japanese-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca4',30,N'Japanese-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca5',31,N'Japanese-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Ca',32,N'Japanese-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Cb',33,N'Japanese-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1d_Cd',34,N'Japanese-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca1',35,N'Korean-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca2',36,N'Korean-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca3',37,N'Korean-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca4',38,N'Korean-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca5',39,N'Korean-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Ca',40,N'Korean-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Cb',41,N'Korean-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1e_Cd',42,N'Korean-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca1',43,N'Vietnamese-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca2',44,N'Vietnamese-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca3',45,N'Vietnamese-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca4',46,N'Vietnamese-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca5',47,N'Vietnamese-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Ca',48,N'Vietnamese-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Cb',49,N'Vietnamese-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1f_Cd',50,N'Vietnamese-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca1',51,N'Other Asian-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca2',52,N'Other Asian-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca3',53,N'Other Asian-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca4',54,N'Other Asian-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca5',55,N'Other Asian-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Ca',56,N'Other Asian-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Cb',57,N'Other Asian-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1g_Cd',58,N'Other Asian-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca1',59,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca2',60,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca3',61,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca4',62,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca5',63,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Ca',64,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Cb',65,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L1_Cd',66,N'Total Asian (Sum Lines 1a+1b+1c+1d+1e+1f+1g)-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca1',67,N'Native Hawaiian-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca2',68,N'Native Hawaiian-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca3',69,N'Native Hawaiian-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca4',70,N'Native Hawaiian-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca5',71,N'Native Hawaiian-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Ca',72,N'Native Hawaiian-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Cb',73,N'Native Hawaiian-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2a_Cd',74,N'Native Hawaiian-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca1',75,N'Other Pacific Islander-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca2',76,N'Other Pacific Islander-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca3',77,N'Other Pacific Islander-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca4',78,N'Other Pacific Islander-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca5',79,N'Other Pacific Islander-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Ca',80,N'Other Pacific Islander-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Cb',81,N'Other Pacific Islander-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2b_Cd',82,N'Other Pacific Islander-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca1',83,N'Guamanian or Chamorro-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca2',84,N'Guamanian or Chamorro-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca3',85,N'Guamanian or Chamorro-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca4',86,N'Guamanian or Chamorro-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca5',87,N'Guamanian or Chamorro-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Ca',88,N'Guamanian or Chamorro-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Cb',89,N'Guamanian or Chamorro-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2c_Cd',90,N'Guamanian or Chamorro-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca1',91,N'Samoan-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca2',92,N'Samoan-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca3',93,N'Samoan-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca4',94,N'Samoan-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca5',95,N'Samoan-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Ca',96,N'Samoan-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Cb',97,N'Samoan-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2d_Cd',98,N'Samoan-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca1',99,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca2',100,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca3',101,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca4',102,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca5',103,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Ca',104,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Cb',105,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L2_Cd',106,N'Total Native Hawaiian/Other Pacific Islander (Sum Lines 2a+2b+2c+2d)-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca1',107,N'Black or African American-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca2',108,N'Black or African American-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca3',109,N'Black or African American-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca4',110,N'Black or African American-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca5',111,N'Black or African American-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Ca',112,N'Black or African American-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Cb',113,N'Black or African American-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L3_Cd',114,N'Black or African American-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca1',115,N'American Indian/Alaska Native-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca2',116,N'American Indian/Alaska Native-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca3',117,N'American Indian/Alaska Native-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca4',118,N'American Indian/Alaska Native-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca5',119,N'American Indian/Alaska Native-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Ca',120,N'American Indian/Alaska Native-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Cb',121,N'American Indian/Alaska Native-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L4_Cd',122,N'American Indian/Alaska Native-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca1',123,N'White-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca2',124,N'White-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca3',125,N'White-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca4',126,N'White-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca5',127,N'White-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Ca',128,N'White-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Cb',129,N'White-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L5_Cd',130,N'White-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca1',131,N'More than one race-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca2',132,N'More than one race-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca3',133,N'More than one race-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca4',134,N'More than one race-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca5',135,N'More than one race-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Ca',136,N'More than one race-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Cb',137,N'More than one race-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L6_Cd',138,N'More than one race-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca1',139,N'Unreported/Chose not to disclose race-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca2',140,N'Unreported/Chose not to disclose race-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca3',141,N'Unreported/Chose not to disclose race-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca4',142,N'Unreported/Chose not to disclose race-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca5',143,N'Unreported/Chose not to disclose race-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Ca',144,N'Unreported/Chose not to disclose race-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Cb',145,N'Unreported/Chose not to disclose race-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Cc',146,N'Unreported/Chose not to disclose race-Unreported/ Chose Not to Disclose Ethnicity (c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L7_Cd',147,N'Unreported/Chose not to disclose race-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca1',148,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Yes, Mexican, Mexican American, Chicano/a (a1)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca2',149,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Yes, Puerto Rican (a2)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca3',150,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Yes, Cuban (a3)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca4',151,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Yes, Another Hispanic, Latino/a, or Spanish Origin (a4)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca5',152,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Yes, Hispanic, Latino/a, Spanish Origin, Combined (a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Ca',153,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Total Hispanic, Latino/a, or Spanish Origin (a) (Sum Columns a1 + a2 + a3 + a4 + a5)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Cb',154,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Not Hispanic, Latino/a, or Spanish Origin (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Cc',155,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Unreported/ Chose Not to Disclose Ethnicity (c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L8_Cd',156,N'Total Patients (Sum of Lines 1 + 2 + 3 to 7)-Total (d) (Sum Columns a+b+c)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table3B',2025,N'T3b_L12_Ca',157,N'Patients with Limited English Proficiency-Number (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L1_Ca',3,N'100% and below-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L2_Ca',4,N'101–150%-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L3_Ca',5,N'151–200%-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L4_Ca',6,N'Over 200%-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L5_Ca',7,N'Unknown-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L6_Ca',8,N'TOTAL (Sum of Lines 1–5)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L7_Ca',9,N'None/Uninsured-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L7_Cb',10,N'None/Uninsured-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8a_Ca',11,N'Medicaid (Title XIX)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8a_Cb',12,N'Medicaid (Title XIX)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8b_Ca',13,N'CHIP Medicaid-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8b_Cb',14,N'CHIP Medicaid-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8_Ca',15,N'Total Medicaid (Line 8a + 8b)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L8_Cb',16,N'Total Medicaid (Line 8a + 8b)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L9a_Ca',17,N'Dually Eligible (Medicare and Medicaid)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L9a_Cb',18,N'Dually Eligible (Medicare and Medicaid)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L9_Ca',19,N'Medicare (Inclusive of dually eligible and other Title XVIII beneficiaries)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L9_Cb',20,N'Medicare (Inclusive of dually eligible and other Title XVIII beneficiaries)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10a_other',21,N'Other Public Insurance (Non-CHIP)-Others',N'DESCRIPTIVE',N'TEXT',N'ALL'),
(N'Table4',2025,N'T4_L10a_Ca',22,N'Other Public Insurance (Non-CHIP)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10a_Cb',23,N'Other Public Insurance (Non-CHIP)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10b_Ca',24,N'Other Public Insurance CHIP-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10b_Cb',25,N'Other Public Insurance CHIP-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10_Ca',26,N'Total Public Insurance (Line 10a + 10b)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L10_Cb',27,N'Total Public Insurance (Line 10a + 10b)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L11_Ca',28,N'Private Insurance-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L11_Cb',29,N'Private Insurance-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L12_Ca',30,N'TOTAL (Sum of Lines 7 + 8 + 9 +10 +11)-0-17 years old (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L12_Cb',31,N'TOTAL (Sum of Lines 7 + 8 + 9 +10 +11)-18 and older (b)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L13a_Ca',32,N'Capitated Member Months-Medicaid (a)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13a_Cb',33,N'Capitated Member Months-Medicare (b)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13a_Cc',34,N'Capitated Member Months-Other Public Including Non-Medicaid CHIP (c)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13a_Cd',35,N'Capitated Member Months-Private (d)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13a_Ce',36,N'Capitated Member Months-TOTAL (e)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13b_Ca',37,N'Fee-for-service Member Months-Medicaid (a)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13b_Cb',38,N'Fee-for-service Member Months-Medicare (b)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13b_Cc',39,N'Fee-for-service Member Months-Other Public Including Non-Medicaid CHIP (c)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13b_Cd',40,N'Fee-for-service Member Months-Private (d)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13b_Ce',41,N'Fee-for-service Member Months-TOTAL (e)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13c_Ca',42,N'Total Member Months (Sum of Lines 13a + 13b)-Medicaid (a)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13c_Cb',43,N'Total Member Months (Sum of Lines 13a + 13b)-Medicare (b)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13c_Cc',44,N'Total Member Months (Sum of Lines 13a + 13b)-Other Public Including Non-Medicaid CHIP (c)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13c_Cd',45,N'Total Member Months (Sum of Lines 13a + 13b)-Private (d)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L13c_Ce',46,N'Total Member Months (Sum of Lines 13a + 13b)-TOTAL (e)',N'INTEGER',N'MEMBER_MONTHS',N'ALL'),
(N'Table4',2025,N'T4_L14_Ca',47,N'Migratory Agricultural Workers or Their Family Members (330g awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330G'),
(N'Table4',2025,N'T4_L15_Ca',48,N'Seasonal Agricultural Workers or Their Family Members (330g awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330G'),
(N'Table4',2025,N'T4_L16_Ca',49,N'Total Migratory and Seasonal Agricultural Workers or Their Family Members (All health centers report this line)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L17_Ca',50,N'Homeless Shelter (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L18_Ca',51,N'Transitional (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L19_Ca',52,N'Doubling Up (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L20_Ca',53,N'Street (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L21a_Ca',54,N'Permanent Supportive Housing (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L21_Ca',55,N'Other (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L22_Ca',56,N'Unknown (330h awardees only)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'330H'),
(N'Table4',2025,N'T4_L23_Ca',57,N'Total Homeless Population (All health centers report this line)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L24_Ca',58,N'Total School-Based Service Site Patients (All health centers report this line)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L25_Ca',59,N'Total Veterans (All health centers report this line)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL'),
(N'Table4',2025,N'T4_L26_Ca',60,N'Total Residents of Public Housing1 (All health centers report this line)-Number of Patients (a)',N'INTEGER',N'PATIENTS',N'ALL');
SELECT * INTO #R FROM (SELECT SourceWorksheet,RawRecordID,SourceReportingYear,TRIM(BHCMISID) BHCMISID,TRIM(GrantNumber) GrantNumber,LoadBatchID FROM raw.PatientTable3A UNION ALL SELECT SourceWorksheet,RawRecordID,SourceReportingYear,TRIM(BHCMISID) BHCMISID,TRIM(GrantNumber) GrantNumber,LoadBatchID FROM raw.PatientTable3B UNION ALL SELECT SourceWorksheet,RawRecordID,SourceReportingYear,TRIM(BHCMISID) BHCMISID,TRIM(GrantNumber) GrantNumber,LoadBatchID FROM raw.PatientTable4) r;
INSERT #QA SELECT 'PAT-STG-QA-023',N'C - Lineage',N'#R missing or differing in stg.PatientSourceRecord',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,RawRecordID,SourceReportingYear,CONVERT(varbinary(max),BHCMISID),CONVERT(varbinary(max),GrantNumber),LoadBatchID FROM #R EXCEPT SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,RawRecordID,SourceReportingYear,CONVERT(varbinary(max),BHCMISID),CONVERT(varbinary(max),GrantNumber),LoadBatchID FROM stg.PatientSourceRecord)d(SourceWorksheet,RawRecordID,SourceReportingYear,BHCMISID,GrantNumber,LoadBatchID));
INSERT #QA SELECT 'PAT-STG-QA-024',N'C - Lineage',N'stg.PatientSourceRecord missing or differing in #R',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,RawRecordID,SourceReportingYear,CONVERT(varbinary(max),BHCMISID),CONVERT(varbinary(max),GrantNumber),LoadBatchID FROM stg.PatientSourceRecord EXCEPT SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,RawRecordID,SourceReportingYear,CONVERT(varbinary(max),BHCMISID),CONVERT(varbinary(max),GrantNumber),LoadBatchID FROM #R)d(SourceWorksheet,RawRecordID,SourceReportingYear,BHCMISID,GrantNumber,LoadBatchID));
INSERT #QA SELECT 'PAT-STG-QA-025',N'C - Lineage',N'Unexpected year or batch',0,(SELECT COUNT(*) FROM stg.PatientSourceRecord WHERE SourceReportingYear<>2025 OR LoadBatchID<>@Batch);
INSERT #QA SELECT 'PAT-STG-QA-026',N'D - Measures',N'#M missing or differing in stg.PatientMeasureDefinition',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,SourceReportingYear,CONVERT(varbinary(max),SourceFieldCode),SourceColumnPosition,CONVERT(varbinary(max),SourceDescription),ExpectedValueType COLLATE DATABASE_DEFAULT,UnitOfMeasure COLLATE DATABASE_DEFAULT,ApplicabilityRule COLLATE DATABASE_DEFAULT FROM #M EXCEPT SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,SourceReportingYear,CONVERT(varbinary(max),SourceFieldCode),SourceColumnPosition,CONVERT(varbinary(max),SourceDescription),ExpectedValueType COLLATE DATABASE_DEFAULT,UnitOfMeasure COLLATE DATABASE_DEFAULT,ApplicabilityRule COLLATE DATABASE_DEFAULT FROM stg.PatientMeasureDefinition)d(SourceWorksheet,SourceReportingYear,SourceFieldCode,SourceColumnPosition,SourceDescription,ExpectedValueType,UnitOfMeasure,ApplicabilityRule));
INSERT #QA SELECT 'PAT-STG-QA-027',N'D - Measures',N'stg.PatientMeasureDefinition missing or differing in #M',0,(SELECT COUNT(*) FROM (SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,SourceReportingYear,CONVERT(varbinary(max),SourceFieldCode),SourceColumnPosition,CONVERT(varbinary(max),SourceDescription),ExpectedValueType COLLATE DATABASE_DEFAULT,UnitOfMeasure COLLATE DATABASE_DEFAULT,ApplicabilityRule COLLATE DATABASE_DEFAULT FROM stg.PatientMeasureDefinition EXCEPT SELECT SourceWorksheet COLLATE DATABASE_DEFAULT,SourceReportingYear,CONVERT(varbinary(max),SourceFieldCode),SourceColumnPosition,CONVERT(varbinary(max),SourceDescription),ExpectedValueType COLLATE DATABASE_DEFAULT,UnitOfMeasure COLLATE DATABASE_DEFAULT,ApplicabilityRule COLLATE DATABASE_DEFAULT FROM #M)d(SourceWorksheet,SourceReportingYear,SourceFieldCode,SourceColumnPosition,SourceDescription,ExpectedValueType,UnitOfMeasure,ApplicabilityRule));
SELECT * INTO #V FROM (SELECT N'Table3A' SourceWorksheet,r.RawRecordID,v.FieldCode,v.RawValue FROM raw.PatientTable3A r CROSS APPLY (VALUES (N'T3a_L1_Ca',r.[T3a_L1_Ca]),(N'T3a_L1_Cb',r.[T3a_L1_Cb]),(N'T3a_L2_Ca',r.[T3a_L2_Ca]),(N'T3a_L2_Cb',r.[T3a_L2_Cb]),(N'T3a_L3_Ca',r.[T3a_L3_Ca]),(N'T3a_L3_Cb',r.[T3a_L3_Cb]),(N'T3a_L4_Ca',r.[T3a_L4_Ca]),(N'T3a_L4_Cb',r.[T3a_L4_Cb]),(N'T3a_L5_Ca',r.[T3a_L5_Ca]),(N'T3a_L5_Cb',r.[T3a_L5_Cb]),(N'T3a_L6_Ca',r.[T3a_L6_Ca]),(N'T3a_L6_Cb',r.[T3a_L6_Cb]),(N'T3a_L7_Ca',r.[T3a_L7_Ca]),(N'T3a_L7_Cb',r.[T3a_L7_Cb]),(N'T3a_L8_Ca',r.[T3a_L8_Ca]),(N'T3a_L8_Cb',r.[T3a_L8_Cb]),(N'T3a_L9_Ca',r.[T3a_L9_Ca]),(N'T3a_L9_Cb',r.[T3a_L9_Cb]),(N'T3a_L10_Ca',r.[T3a_L10_Ca]),(N'T3a_L10_Cb',r.[T3a_L10_Cb]),(N'T3a_L11_Ca',r.[T3a_L11_Ca]),(N'T3a_L11_Cb',r.[T3a_L11_Cb]),(N'T3a_L12_Ca',r.[T3a_L12_Ca]),(N'T3a_L12_Cb',r.[T3a_L12_Cb]),(N'T3a_L13_Ca',r.[T3a_L13_Ca]),(N'T3a_L13_Cb',r.[T3a_L13_Cb]),(N'T3a_L14_Ca',r.[T3a_L14_Ca]),(N'T3a_L14_Cb',r.[T3a_L14_Cb]),(N'T3a_L15_Ca',r.[T3a_L15_Ca]),(N'T3a_L15_Cb',r.[T3a_L15_Cb]),(N'T3a_L16_Ca',r.[T3a_L16_Ca]),(N'T3a_L16_Cb',r.[T3a_L16_Cb]),(N'T3a_L17_Ca',r.[T3a_L17_Ca]),(N'T3a_L17_Cb',r.[T3a_L17_Cb]),(N'T3a_L18_Ca',r.[T3a_L18_Ca]),(N'T3a_L18_Cb',r.[T3a_L18_Cb]),(N'T3a_L19_Ca',r.[T3a_L19_Ca]),(N'T3a_L19_Cb',r.[T3a_L19_Cb]),(N'T3a_L20_Ca',r.[T3a_L20_Ca]),(N'T3a_L20_Cb',r.[T3a_L20_Cb]),(N'T3a_L21_Ca',r.[T3a_L21_Ca]),(N'T3a_L21_Cb',r.[T3a_L21_Cb]),(N'T3a_L22_Ca',r.[T3a_L22_Ca]),(N'T3a_L22_Cb',r.[T3a_L22_Cb]),(N'T3a_L23_Ca',r.[T3a_L23_Ca]),(N'T3a_L23_Cb',r.[T3a_L23_Cb]),(N'T3a_L24_Ca',r.[T3a_L24_Ca]),(N'T3a_L24_Cb',r.[T3a_L24_Cb]),(N'T3a_L25_Ca',r.[T3a_L25_Ca]),(N'T3a_L25_Cb',r.[T3a_L25_Cb]),(N'T3a_L26_Ca',r.[T3a_L26_Ca]),(N'T3a_L26_Cb',r.[T3a_L26_Cb]),(N'T3a_L27_Ca',r.[T3a_L27_Ca]),(N'T3a_L27_Cb',r.[T3a_L27_Cb]),(N'T3a_L28_Ca',r.[T3a_L28_Ca]),(N'T3a_L28_Cb',r.[T3a_L28_Cb]),(N'T3a_L29_Ca',r.[T3a_L29_Ca]),(N'T3a_L29_Cb',r.[T3a_L29_Cb]),(N'T3a_L30_Ca',r.[T3a_L30_Ca]),(N'T3a_L30_Cb',r.[T3a_L30_Cb]),(N'T3a_L31_Ca',r.[T3a_L31_Ca]),(N'T3a_L31_Cb',r.[T3a_L31_Cb]),(N'T3a_L32_Ca',r.[T3a_L32_Ca]),(N'T3a_L32_Cb',r.[T3a_L32_Cb]),(N'T3a_L33_Ca',r.[T3a_L33_Ca]),(N'T3a_L33_Cb',r.[T3a_L33_Cb]),(N'T3a_L34_Ca',r.[T3a_L34_Ca]),(N'T3a_L34_Cb',r.[T3a_L34_Cb]),(N'T3a_L35_Ca',r.[T3a_L35_Ca]),(N'T3a_L35_Cb',r.[T3a_L35_Cb]),(N'T3a_L36_Ca',r.[T3a_L36_Ca]),(N'T3a_L36_Cb',r.[T3a_L36_Cb]),(N'T3a_L37_Ca',r.[T3a_L37_Ca]),(N'T3a_L37_Cb',r.[T3a_L37_Cb]),(N'T3a_L38_Ca',r.[T3a_L38_Ca]),(N'T3a_L38_Cb',r.[T3a_L38_Cb]),(N'T3a_L39_Ca',r.[T3a_L39_Ca]),(N'T3a_L39_Cb',r.[T3a_L39_Cb])) v(FieldCode,RawValue) UNION ALL SELECT N'Table3B' SourceWorksheet,r.RawRecordID,v.FieldCode,v.RawValue FROM raw.PatientTable3B r CROSS APPLY (VALUES (N'T3b_L1a_Ca1',r.[T3b_L1a_Ca1]),(N'T3b_L1a_Ca2',r.[T3b_L1a_Ca2]),(N'T3b_L1a_Ca3',r.[T3b_L1a_Ca3]),(N'T3b_L1a_Ca4',r.[T3b_L1a_Ca4]),(N'T3b_L1a_Ca5',r.[T3b_L1a_Ca5]),(N'T3b_L1a_Ca',r.[T3b_L1a_Ca]),(N'T3b_L1a_Cb',r.[T3b_L1a_Cb]),(N'T3b_L1a_Cd',r.[T3b_L1a_Cd]),(N'T3b_L1b_Ca1',r.[T3b_L1b_Ca1]),(N'T3b_L1b_Ca2',r.[T3b_L1b_Ca2]),(N'T3b_L1b_Ca3',r.[T3b_L1b_Ca3]),(N'T3b_L1b_Ca4',r.[T3b_L1b_Ca4]),(N'T3b_L1b_Ca5',r.[T3b_L1b_Ca5]),(N'T3b_L1b_Ca',r.[T3b_L1b_Ca]),(N'T3b_L1b_Cb',r.[T3b_L1b_Cb]),(N'T3b_L1b_Cd',r.[T3b_L1b_Cd]),(N'T3b_L1c_Ca1',r.[T3b_L1c_Ca1]),(N'T3b_L1c_Ca2',r.[T3b_L1c_Ca2]),(N'T3b_L1c_Ca3',r.[T3b_L1c_Ca3]),(N'T3b_L1c_Ca4',r.[T3b_L1c_Ca4]),(N'T3b_L1c_Ca5',r.[T3b_L1c_Ca5]),(N'T3b_L1c_Ca',r.[T3b_L1c_Ca]),(N'T3b_L1c_Cb',r.[T3b_L1c_Cb]),(N'T3b_L1c_Cd',r.[T3b_L1c_Cd]),(N'T3b_L1d_Ca1',r.[T3b_L1d_Ca1]),(N'T3b_L1d_Ca2',r.[T3b_L1d_Ca2]),(N'T3b_L1d_Ca3',r.[T3b_L1d_Ca3]),(N'T3b_L1d_Ca4',r.[T3b_L1d_Ca4]),(N'T3b_L1d_Ca5',r.[T3b_L1d_Ca5]),(N'T3b_L1d_Ca',r.[T3b_L1d_Ca]),(N'T3b_L1d_Cb',r.[T3b_L1d_Cb]),(N'T3b_L1d_Cd',r.[T3b_L1d_Cd]),(N'T3b_L1e_Ca1',r.[T3b_L1e_Ca1]),(N'T3b_L1e_Ca2',r.[T3b_L1e_Ca2]),(N'T3b_L1e_Ca3',r.[T3b_L1e_Ca3]),(N'T3b_L1e_Ca4',r.[T3b_L1e_Ca4]),(N'T3b_L1e_Ca5',r.[T3b_L1e_Ca5]),(N'T3b_L1e_Ca',r.[T3b_L1e_Ca]),(N'T3b_L1e_Cb',r.[T3b_L1e_Cb]),(N'T3b_L1e_Cd',r.[T3b_L1e_Cd]),(N'T3b_L1f_Ca1',r.[T3b_L1f_Ca1]),(N'T3b_L1f_Ca2',r.[T3b_L1f_Ca2]),(N'T3b_L1f_Ca3',r.[T3b_L1f_Ca3]),(N'T3b_L1f_Ca4',r.[T3b_L1f_Ca4]),(N'T3b_L1f_Ca5',r.[T3b_L1f_Ca5]),(N'T3b_L1f_Ca',r.[T3b_L1f_Ca]),(N'T3b_L1f_Cb',r.[T3b_L1f_Cb]),(N'T3b_L1f_Cd',r.[T3b_L1f_Cd]),(N'T3b_L1g_Ca1',r.[T3b_L1g_Ca1]),(N'T3b_L1g_Ca2',r.[T3b_L1g_Ca2]),(N'T3b_L1g_Ca3',r.[T3b_L1g_Ca3]),(N'T3b_L1g_Ca4',r.[T3b_L1g_Ca4]),(N'T3b_L1g_Ca5',r.[T3b_L1g_Ca5]),(N'T3b_L1g_Ca',r.[T3b_L1g_Ca]),(N'T3b_L1g_Cb',r.[T3b_L1g_Cb]),(N'T3b_L1g_Cd',r.[T3b_L1g_Cd]),(N'T3b_L1_Ca1',r.[T3b_L1_Ca1]),(N'T3b_L1_Ca2',r.[T3b_L1_Ca2]),(N'T3b_L1_Ca3',r.[T3b_L1_Ca3]),(N'T3b_L1_Ca4',r.[T3b_L1_Ca4]),(N'T3b_L1_Ca5',r.[T3b_L1_Ca5]),(N'T3b_L1_Ca',r.[T3b_L1_Ca]),(N'T3b_L1_Cb',r.[T3b_L1_Cb]),(N'T3b_L1_Cd',r.[T3b_L1_Cd]),(N'T3b_L2a_Ca1',r.[T3b_L2a_Ca1]),(N'T3b_L2a_Ca2',r.[T3b_L2a_Ca2]),(N'T3b_L2a_Ca3',r.[T3b_L2a_Ca3]),(N'T3b_L2a_Ca4',r.[T3b_L2a_Ca4]),(N'T3b_L2a_Ca5',r.[T3b_L2a_Ca5]),(N'T3b_L2a_Ca',r.[T3b_L2a_Ca]),(N'T3b_L2a_Cb',r.[T3b_L2a_Cb]),(N'T3b_L2a_Cd',r.[T3b_L2a_Cd]),(N'T3b_L2b_Ca1',r.[T3b_L2b_Ca1]),(N'T3b_L2b_Ca2',r.[T3b_L2b_Ca2]),(N'T3b_L2b_Ca3',r.[T3b_L2b_Ca3]),(N'T3b_L2b_Ca4',r.[T3b_L2b_Ca4]),(N'T3b_L2b_Ca5',r.[T3b_L2b_Ca5]),(N'T3b_L2b_Ca',r.[T3b_L2b_Ca]),(N'T3b_L2b_Cb',r.[T3b_L2b_Cb]),(N'T3b_L2b_Cd',r.[T3b_L2b_Cd]),(N'T3b_L2c_Ca1',r.[T3b_L2c_Ca1]),(N'T3b_L2c_Ca2',r.[T3b_L2c_Ca2]),(N'T3b_L2c_Ca3',r.[T3b_L2c_Ca3]),(N'T3b_L2c_Ca4',r.[T3b_L2c_Ca4]),(N'T3b_L2c_Ca5',r.[T3b_L2c_Ca5]),(N'T3b_L2c_Ca',r.[T3b_L2c_Ca]),(N'T3b_L2c_Cb',r.[T3b_L2c_Cb]),(N'T3b_L2c_Cd',r.[T3b_L2c_Cd]),(N'T3b_L2d_Ca1',r.[T3b_L2d_Ca1]),(N'T3b_L2d_Ca2',r.[T3b_L2d_Ca2]),(N'T3b_L2d_Ca3',r.[T3b_L2d_Ca3]),(N'T3b_L2d_Ca4',r.[T3b_L2d_Ca4]),(N'T3b_L2d_Ca5',r.[T3b_L2d_Ca5]),(N'T3b_L2d_Ca',r.[T3b_L2d_Ca]),(N'T3b_L2d_Cb',r.[T3b_L2d_Cb]),(N'T3b_L2d_Cd',r.[T3b_L2d_Cd]),(N'T3b_L2_Ca1',r.[T3b_L2_Ca1]),(N'T3b_L2_Ca2',r.[T3b_L2_Ca2]),(N'T3b_L2_Ca3',r.[T3b_L2_Ca3]),(N'T3b_L2_Ca4',r.[T3b_L2_Ca4]),(N'T3b_L2_Ca5',r.[T3b_L2_Ca5]),(N'T3b_L2_Ca',r.[T3b_L2_Ca]),(N'T3b_L2_Cb',r.[T3b_L2_Cb]),(N'T3b_L2_Cd',r.[T3b_L2_Cd]),(N'T3b_L3_Ca1',r.[T3b_L3_Ca1]),(N'T3b_L3_Ca2',r.[T3b_L3_Ca2]),(N'T3b_L3_Ca3',r.[T3b_L3_Ca3]),(N'T3b_L3_Ca4',r.[T3b_L3_Ca4]),(N'T3b_L3_Ca5',r.[T3b_L3_Ca5]),(N'T3b_L3_Ca',r.[T3b_L3_Ca]),(N'T3b_L3_Cb',r.[T3b_L3_Cb]),(N'T3b_L3_Cd',r.[T3b_L3_Cd]),(N'T3b_L4_Ca1',r.[T3b_L4_Ca1]),(N'T3b_L4_Ca2',r.[T3b_L4_Ca2]),(N'T3b_L4_Ca3',r.[T3b_L4_Ca3]),(N'T3b_L4_Ca4',r.[T3b_L4_Ca4]),(N'T3b_L4_Ca5',r.[T3b_L4_Ca5]),(N'T3b_L4_Ca',r.[T3b_L4_Ca]),(N'T3b_L4_Cb',r.[T3b_L4_Cb]),(N'T3b_L4_Cd',r.[T3b_L4_Cd]),(N'T3b_L5_Ca1',r.[T3b_L5_Ca1]),(N'T3b_L5_Ca2',r.[T3b_L5_Ca2]),(N'T3b_L5_Ca3',r.[T3b_L5_Ca3]),(N'T3b_L5_Ca4',r.[T3b_L5_Ca4]),(N'T3b_L5_Ca5',r.[T3b_L5_Ca5]),(N'T3b_L5_Ca',r.[T3b_L5_Ca]),(N'T3b_L5_Cb',r.[T3b_L5_Cb]),(N'T3b_L5_Cd',r.[T3b_L5_Cd]),(N'T3b_L6_Ca1',r.[T3b_L6_Ca1]),(N'T3b_L6_Ca2',r.[T3b_L6_Ca2]),(N'T3b_L6_Ca3',r.[T3b_L6_Ca3]),(N'T3b_L6_Ca4',r.[T3b_L6_Ca4]),(N'T3b_L6_Ca5',r.[T3b_L6_Ca5]),(N'T3b_L6_Ca',r.[T3b_L6_Ca]),(N'T3b_L6_Cb',r.[T3b_L6_Cb]),(N'T3b_L6_Cd',r.[T3b_L6_Cd]),(N'T3b_L7_Ca1',r.[T3b_L7_Ca1]),(N'T3b_L7_Ca2',r.[T3b_L7_Ca2]),(N'T3b_L7_Ca3',r.[T3b_L7_Ca3]),(N'T3b_L7_Ca4',r.[T3b_L7_Ca4]),(N'T3b_L7_Ca5',r.[T3b_L7_Ca5]),(N'T3b_L7_Ca',r.[T3b_L7_Ca]),(N'T3b_L7_Cb',r.[T3b_L7_Cb]),(N'T3b_L7_Cc',r.[T3b_L7_Cc]),(N'T3b_L7_Cd',r.[T3b_L7_Cd]),(N'T3b_L8_Ca1',r.[T3b_L8_Ca1]),(N'T3b_L8_Ca2',r.[T3b_L8_Ca2]),(N'T3b_L8_Ca3',r.[T3b_L8_Ca3]),(N'T3b_L8_Ca4',r.[T3b_L8_Ca4]),(N'T3b_L8_Ca5',r.[T3b_L8_Ca5]),(N'T3b_L8_Ca',r.[T3b_L8_Ca]),(N'T3b_L8_Cb',r.[T3b_L8_Cb]),(N'T3b_L8_Cc',r.[T3b_L8_Cc]),(N'T3b_L8_Cd',r.[T3b_L8_Cd]),(N'T3b_L12_Ca',r.[T3b_L12_Ca])) v(FieldCode,RawValue) UNION ALL SELECT N'Table4' SourceWorksheet,r.RawRecordID,v.FieldCode,v.RawValue FROM raw.PatientTable4 r CROSS APPLY (VALUES (N'T4_L1_Ca',r.[T4_L1_Ca]),(N'T4_L2_Ca',r.[T4_L2_Ca]),(N'T4_L3_Ca',r.[T4_L3_Ca]),(N'T4_L4_Ca',r.[T4_L4_Ca]),(N'T4_L5_Ca',r.[T4_L5_Ca]),(N'T4_L6_Ca',r.[T4_L6_Ca]),(N'T4_L7_Ca',r.[T4_L7_Ca]),(N'T4_L7_Cb',r.[T4_L7_Cb]),(N'T4_L8a_Ca',r.[T4_L8a_Ca]),(N'T4_L8a_Cb',r.[T4_L8a_Cb]),(N'T4_L8b_Ca',r.[T4_L8b_Ca]),(N'T4_L8b_Cb',r.[T4_L8b_Cb]),(N'T4_L8_Ca',r.[T4_L8_Ca]),(N'T4_L8_Cb',r.[T4_L8_Cb]),(N'T4_L9a_Ca',r.[T4_L9a_Ca]),(N'T4_L9a_Cb',r.[T4_L9a_Cb]),(N'T4_L9_Ca',r.[T4_L9_Ca]),(N'T4_L9_Cb',r.[T4_L9_Cb]),(N'T4_L10a_other',r.[T4_L10a_other]),(N'T4_L10a_Ca',r.[T4_L10a_Ca]),(N'T4_L10a_Cb',r.[T4_L10a_Cb]),(N'T4_L10b_Ca',r.[T4_L10b_Ca]),(N'T4_L10b_Cb',r.[T4_L10b_Cb]),(N'T4_L10_Ca',r.[T4_L10_Ca]),(N'T4_L10_Cb',r.[T4_L10_Cb]),(N'T4_L11_Ca',r.[T4_L11_Ca]),(N'T4_L11_Cb',r.[T4_L11_Cb]),(N'T4_L12_Ca',r.[T4_L12_Ca]),(N'T4_L12_Cb',r.[T4_L12_Cb]),(N'T4_L13a_Ca',r.[T4_L13a_Ca]),(N'T4_L13a_Cb',r.[T4_L13a_Cb]),(N'T4_L13a_Cc',r.[T4_L13a_Cc]),(N'T4_L13a_Cd',r.[T4_L13a_Cd]),(N'T4_L13a_Ce',r.[T4_L13a_Ce]),(N'T4_L13b_Ca',r.[T4_L13b_Ca]),(N'T4_L13b_Cb',r.[T4_L13b_Cb]),(N'T4_L13b_Cc',r.[T4_L13b_Cc]),(N'T4_L13b_Cd',r.[T4_L13b_Cd]),(N'T4_L13b_Ce',r.[T4_L13b_Ce]),(N'T4_L13c_Ca',r.[T4_L13c_Ca]),(N'T4_L13c_Cb',r.[T4_L13c_Cb]),(N'T4_L13c_Cc',r.[T4_L13c_Cc]),(N'T4_L13c_Cd',r.[T4_L13c_Cd]),(N'T4_L13c_Ce',r.[T4_L13c_Ce]),(N'T4_L14_Ca',r.[T4_L14_Ca]),(N'T4_L15_Ca',r.[T4_L15_Ca]),(N'T4_L16_Ca',r.[T4_L16_Ca]),(N'T4_L17_Ca',r.[T4_L17_Ca]),(N'T4_L18_Ca',r.[T4_L18_Ca]),(N'T4_L19_Ca',r.[T4_L19_Ca]),(N'T4_L20_Ca',r.[T4_L20_Ca]),(N'T4_L21a_Ca',r.[T4_L21a_Ca]),(N'T4_L21_Ca',r.[T4_L21_Ca]),(N'T4_L22_Ca',r.[T4_L22_Ca]),(N'T4_L23_Ca',r.[T4_L23_Ca]),(N'T4_L24_Ca',r.[T4_L24_Ca]),(N'T4_L25_Ca',r.[T4_L25_Ca]),(N'T4_L26_Ca',r.[T4_L26_Ca])) v(FieldCode,RawValue)) v;
SELECT v.*,r.SourceReportingYear,m.ExpectedValueType,m.ApplicabilityRule,
CASE WHEN t.Token IS NULL OR t.Token=N'' THEN 'BLANK' WHEN t.Token=N'-' THEN 'NOT_ENTERED' WHEN t.Token=N'--' THEN 'PATIENT_SUPPRESSED' WHEN t.Token=N'---' THEN 'CONFIDENTIAL_SUPPRESSED' WHEN m.ExpectedValueType='DESCRIPTIVE' THEN 'DESCRIPTIVE' WHEN t.Token COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%' AND TRY_CONVERT(bigint,t.Token) IS NOT NULL THEN 'REPORTED' ELSE 'INVALID' END ExpectedStatus,
CASE WHEN m.ExpectedValueType='INTEGER' AND t.Token COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%' AND t.Token<>N'' THEN TRY_CONVERT(bigint,t.Token) END ExpectedNumeric,
CASE WHEN m.ApplicabilityRule='ALL' THEN 'APPLICABLE' WHEN m.ApplicabilityRule='330G' AND f.FundingMSAW=1 OR m.ApplicabilityRule='330H' AND f.FundingHP=1 THEN 'APPLICABLE' WHEN m.ApplicabilityRule='330G' AND f.FundingMSAW=0 OR m.ApplicabilityRule='330H' AND f.FundingHP=0 THEN 'NOT_APPLICABLE' ELSE 'UNKNOWN' END ExpectedApplicability
INTO #Expected FROM #V v JOIN #R r ON r.SourceWorksheet COLLATE DATABASE_DEFAULT=v.SourceWorksheet COLLATE DATABASE_DEFAULT AND r.RawRecordID=v.RawRecordID JOIN #M m ON m.SourceWorksheet COLLATE DATABASE_DEFAULT=v.SourceWorksheet COLLATE DATABASE_DEFAULT AND m.SourceFieldCode COLLATE DATABASE_DEFAULT=v.FieldCode COLLATE DATABASE_DEFAULT AND m.SourceReportingYear=r.SourceReportingYear
LEFT JOIN dw.DimHealthCenter c ON c.BHCMISID COLLATE DATABASE_DEFAULT=r.BHCMISID COLLATE DATABASE_DEFAULT AND c.ReportingYear=r.SourceReportingYear LEFT JOIN dw.FactHealthCenterAnnual f ON f.HealthCenterKey=c.HealthCenterKey AND f.ReportingYearKey=c.ReportingYear
CROSS APPLY (VALUES(TRIM(v.RawValue))) t(Token);
SELECT e.SourceWorksheet,e.RawRecordID,e.FieldCode,o.PatientObservationID,
CASE WHEN o.PatientObservationID IS NULL THEN 1 ELSE 0 END MissingObservation,
CASE WHEN EXISTS(SELECT CONVERT(varbinary(max),e.RawValue) EXCEPT SELECT CONVERT(varbinary(max),o.OriginalSourceValue)) THEN 1 ELSE 0 END OriginalMismatch,
CASE WHEN EXISTS(SELECT e.ExpectedNumeric EXCEPT SELECT o.NumericValue) THEN 1 ELSE 0 END NumericMismatch,
CASE WHEN EXISTS(SELECT e.ExpectedStatus COLLATE DATABASE_DEFAULT EXCEPT SELECT o.ValueStatus COLLATE DATABASE_DEFAULT) THEN 1 ELSE 0 END StatusMismatch,
CASE WHEN EXISTS(SELECT e.ExpectedApplicability COLLATE DATABASE_DEFAULT EXCEPT SELECT o.ReportingApplicability COLLATE DATABASE_DEFAULT) THEN 1 ELSE 0 END ApplicabilityMismatch,
CASE WHEN EXISTS(SELECT e.SourceWorksheet COLLATE DATABASE_DEFAULT,e.SourceReportingYear,e.ExpectedValueType COLLATE DATABASE_DEFAULT EXCEPT SELECT o.SourceWorksheet COLLATE DATABASE_DEFAULT,o.SourceReportingYear,o.ExpectedValueType COLLATE DATABASE_DEFAULT) THEN 1 ELSE 0 END RelationshipMismatch
INTO #Diff FROM #Expected e LEFT JOIN stg.PatientSourceRecord r ON r.SourceWorksheet COLLATE DATABASE_DEFAULT=e.SourceWorksheet COLLATE DATABASE_DEFAULT AND r.RawRecordID=e.RawRecordID LEFT JOIN stg.PatientMeasureDefinition m ON m.SourceWorksheet COLLATE DATABASE_DEFAULT=e.SourceWorksheet COLLATE DATABASE_DEFAULT AND m.SourceReportingYear=e.SourceReportingYear AND m.SourceFieldCode COLLATE DATABASE_DEFAULT=e.FieldCode COLLATE DATABASE_DEFAULT LEFT JOIN stg.PatientObservation o ON o.PatientSourceRecordID=r.PatientSourceRecordID AND o.PatientMeasureDefinitionID=m.PatientMeasureDefinitionID;
INSERT #QA SELECT 'PAT-STG-QA-028',N'E - Observations',N'Expected source observations',394596,(SELECT COUNT_BIG(*) FROM #Expected);
INSERT #QA SELECT 'PAT-STG-QA-029',N'E - Observations',N'MissingObservation',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE MissingObservation=1);
INSERT #QA SELECT 'PAT-STG-QA-030',N'E - Observations',N'OriginalMismatch',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE OriginalMismatch=1);
INSERT #QA SELECT 'PAT-STG-QA-031',N'E - Observations',N'RelationshipMismatch',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE RelationshipMismatch=1);
INSERT #QA SELECT 'PAT-STG-QA-032',N'E - Observations',N'Unexpected staged observations',0,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o WHERE NOT EXISTS(SELECT 1 FROM #Diff d WHERE d.PatientObservationID=o.PatientObservationID));
INSERT #QA SELECT 'PAT-STG-QA-033',N'F - Suppression',N'NumericMismatch',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE NumericMismatch=1);
INSERT #QA SELECT 'PAT-STG-QA-034',N'F - Suppression',N'StatusMismatch',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE StatusMismatch=1);
INSERT #QA SELECT 'PAT-STG-QA-035',N'F - Suppression',N'REPORTED',285070,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'REPORTED');
INSERT #QA SELECT 'PAT-STG-QA-036',N'F - Suppression',N'NOT_ENTERED',51909,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'NOT_ENTERED');
INSERT #QA SELECT 'PAT-STG-QA-037',N'F - Suppression',N'PATIENT_SUPPRESSED',57512,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'PATIENT_SUPPRESSED');
INSERT #QA SELECT 'PAT-STG-QA-038',N'F - Suppression',N'DESCRIPTIVE',105,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'DESCRIPTIVE');
INSERT #QA SELECT 'PAT-STG-QA-039',N'F - Suppression',N'CONFIDENTIAL_SUPPRESSED',0,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'CONFIDENTIAL_SUPPRESSED');
INSERT #QA SELECT 'PAT-STG-QA-040',N'F - Suppression',N'BLANK',0,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'BLANK');
INSERT #QA SELECT 'PAT-STG-QA-041',N'F - Suppression',N'INVALID',0,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ValueStatus=N'INVALID');
INSERT #QA SELECT 'PAT-STG-QA-042',N'F - Suppression',N'Explicit numeric zeros',94762,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE NumericValue=0 AND ValueStatus='REPORTED');
INSERT #QA SELECT 'PAT-STG-QA-043',N'G - Applicability',N'Applicability mismatches',0,(SELECT COUNT_BIG(*) FROM #Diff WHERE ApplicabilityMismatch=1);
INSERT #QA SELECT 'PAT-STG-QA-044',N'G - Applicability',N'ALL APPLICABLE',382392,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o JOIN stg.PatientMeasureDefinition m ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID WHERE m.ApplicabilityRule=N'ALL' AND o.ReportingApplicability=N'APPLICABLE');
INSERT #QA SELECT 'PAT-STG-QA-045',N'G - Applicability',N'330G APPLICABLE',348,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o JOIN stg.PatientMeasureDefinition m ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID WHERE m.ApplicabilityRule=N'330G' AND o.ReportingApplicability=N'APPLICABLE');
INSERT #QA SELECT 'PAT-STG-QA-046',N'G - Applicability',N'330G NOT_APPLICABLE',2364,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o JOIN stg.PatientMeasureDefinition m ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID WHERE m.ApplicabilityRule=N'330G' AND o.ReportingApplicability=N'NOT_APPLICABLE');
INSERT #QA SELECT 'PAT-STG-QA-047',N'G - Applicability',N'330H APPLICABLE',2086,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o JOIN stg.PatientMeasureDefinition m ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID WHERE m.ApplicabilityRule=N'330H' AND o.ReportingApplicability=N'APPLICABLE');
INSERT #QA SELECT 'PAT-STG-QA-048',N'G - Applicability',N'330H NOT_APPLICABLE',7406,(SELECT COUNT_BIG(*) FROM stg.PatientObservation o JOIN stg.PatientMeasureDefinition m ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID WHERE m.ApplicabilityRule=N'330H' AND o.ReportingApplicability=N'NOT_APPLICABLE');
INSERT #QA SELECT 'PAT-STG-QA-049',N'G - Applicability',N'Unknown applicability',0,(SELECT COUNT_BIG(*) FROM stg.PatientObservation WHERE ReportingApplicability='UNKNOWN');
SELECT *,CASE WHEN ExpectedValue=ActualValue THEN 'PASS' ELSE 'FAIL' END ValidationResult FROM #QA ORDER BY CheckID;
SELECT SourceWorksheet,ValueStatus,COUNT_BIG(*) ObservationCount FROM stg.PatientObservation GROUP BY SourceWorksheet,ValueStatus ORDER BY 1,2;
SELECT TOP (100) * FROM #Diff WHERE MissingObservation+OriginalMismatch+NumericMismatch+StatusMismatch+ApplicabilityMismatch+RelationshipMismatch>0;
SELECT 49 ExpectedChecks,COUNT(*) ExecutedChecks,SUM(CASE WHEN ExpectedValue=ActualValue THEN 1 ELSE 0 END) PassedChecks,SUM(CASE WHEN ExpectedValue=ActualValue THEN 0 ELSE 1 END) FailedChecks,CASE WHEN COUNT(*)=49 AND SUM(CASE WHEN ExpectedValue=ActualValue THEN 0 ELSE 1 END)=0 THEN 'PASS' ELSE 'FAIL' END FinalTechnicalAcceptance,SYSUTCDATETIME() ValidatedAtUTC FROM #QA;

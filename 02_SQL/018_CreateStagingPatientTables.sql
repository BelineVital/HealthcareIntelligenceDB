-- 018_CreateStagingPatientTables.sql | Phase 05B.1 | v1.0
-- DDL only. No source data changes or staging inserts.
USE HealthcareIntelligenceDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF SCHEMA_ID(N'stg') IS NULL THROW 51000, 'Expected stg schema is missing.', 1;
 IF OBJECT_ID(N'raw.PatientTable3A',N'U') IS NULL OR OBJECT_ID(N'raw.PatientTable3B',N'U') IS NULL OR OBJECT_ID(N'raw.PatientTable4',N'U') IS NULL THROW 51001, 'Required raw patient tables are missing.', 1;
 IF OBJECT_ID(N'stg.PatientSourceRecord',N'U') IS NULL
 CREATE TABLE stg.PatientSourceRecord (
  PatientSourceRecordID bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_PatientSourceRecord PRIMARY KEY,
  SourceWorksheet nvarchar(128) NOT NULL,
  RawRecordID bigint NOT NULL,
  SourceReportingYear smallint NOT NULL,
  BHCMISID nvarchar(20) NOT NULL,
  GrantNumber nvarchar(20) NULL,
  LoadBatchID uniqueidentifier NOT NULL,
  StagedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_PatientSourceRecord_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_PatientSourceRecord_Raw UNIQUE(SourceWorksheet,RawRecordID),
  CONSTRAINT UQ_PatientSourceRecord_Business UNIQUE(SourceWorksheet,SourceReportingYear,BHCMISID),
  CONSTRAINT UQ_PatientSourceRecord_Reference UNIQUE(PatientSourceRecordID,SourceWorksheet,SourceReportingYear),
  CONSTRAINT CK_PatientSourceRecord_Worksheet CHECK(SourceWorksheet IN (N'Table3A',N'Table3B',N'Table4')),
  CONSTRAINT CK_PatientSourceRecord_Identifier CHECK(LEN(TRIM(BHCMISID))>0)
 );
 IF OBJECT_ID(N'stg.PatientMeasureDefinition',N'U') IS NULL
 CREATE TABLE stg.PatientMeasureDefinition (
  PatientMeasureDefinitionID int IDENTITY(1,1) NOT NULL CONSTRAINT PK_PatientMeasureDefinition PRIMARY KEY,
  SourceWorksheet nvarchar(128) NOT NULL,
  SourceReportingYear smallint NOT NULL,
  SourceFieldCode nvarchar(128) NOT NULL,
  SourceColumnPosition int NOT NULL,
  SourceDescription nvarchar(max) NOT NULL,
  ExpectedValueType varchar(16) NOT NULL,
  UnitOfMeasure varchar(20) NOT NULL,
  ApplicabilityRule varchar(20) NOT NULL,
  StagedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_PatientMeasureDefinition_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_PatientMeasureDefinition_Field UNIQUE(SourceWorksheet,SourceReportingYear,SourceFieldCode),
  CONSTRAINT UQ_PatientMeasureDefinition_Position UNIQUE(SourceWorksheet,SourceReportingYear,SourceColumnPosition),
  CONSTRAINT UQ_PatientMeasureDefinition_Reference UNIQUE(PatientMeasureDefinitionID,SourceWorksheet,SourceReportingYear,ExpectedValueType),
  CONSTRAINT CK_PatientMeasureDefinition_Worksheet CHECK(SourceWorksheet IN (N'Table3A',N'Table3B',N'Table4')),
  CONSTRAINT CK_PatientMeasureDefinition_Position CHECK(SourceColumnPosition>=3),
  CONSTRAINT CK_PatientMeasureDefinition_Type CHECK((ExpectedValueType='INTEGER' AND UnitOfMeasure IN ('PATIENTS','MEMBER_MONTHS')) OR (ExpectedValueType='DESCRIPTIVE' AND UnitOfMeasure='TEXT')),
  CONSTRAINT CK_PatientMeasureDefinition_Applicability CHECK(ApplicabilityRule IN ('ALL','330G','330H','UNKNOWN'))
 );
 IF OBJECT_ID(N'stg.PatientObservation',N'U') IS NULL
 CREATE TABLE stg.PatientObservation (
  PatientObservationID bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_PatientObservation PRIMARY KEY,
  PatientSourceRecordID bigint NOT NULL,
  PatientMeasureDefinitionID int NOT NULL,
  SourceWorksheet nvarchar(128) NOT NULL,
  SourceReportingYear smallint NOT NULL,
  ExpectedValueType varchar(16) NOT NULL,
  OriginalSourceValue nvarchar(max) NULL,
  NumericValue bigint NULL,
  ValueStatus varchar(24) NOT NULL,
  ReportingApplicability varchar(16) NOT NULL,
  StagedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_PatientObservation_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_PatientObservation_Grain UNIQUE(PatientSourceRecordID,PatientMeasureDefinitionID),
  CONSTRAINT FK_PatientObservation_Record FOREIGN KEY(PatientSourceRecordID,SourceWorksheet,SourceReportingYear) REFERENCES stg.PatientSourceRecord(PatientSourceRecordID,SourceWorksheet,SourceReportingYear),
  CONSTRAINT FK_PatientObservation_Measure FOREIGN KEY(PatientMeasureDefinitionID,SourceWorksheet,SourceReportingYear,ExpectedValueType) REFERENCES stg.PatientMeasureDefinition(PatientMeasureDefinitionID,SourceWorksheet,SourceReportingYear,ExpectedValueType),
  CONSTRAINT CK_PatientObservation_Status CHECK(ValueStatus IN ('REPORTED','NOT_ENTERED','PATIENT_SUPPRESSED','CONFIDENTIAL_SUPPRESSED','BLANK','INVALID','DESCRIPTIVE')),
  CONSTRAINT CK_PatientObservation_Applicability CHECK(ReportingApplicability IN ('APPLICABLE','NOT_APPLICABLE','UNKNOWN')),
  CONSTRAINT CK_PatientObservation_Numeric CHECK((ValueStatus='REPORTED' AND ExpectedValueType='INTEGER' AND NumericValue IS NOT NULL AND NumericValue>=0 AND OriginalSourceValue IS NOT NULL) OR (ValueStatus<>'REPORTED' AND NumericValue IS NULL)),
  CONSTRAINT CK_PatientObservation_Descriptive CHECK(ValueStatus<>'DESCRIPTIVE' OR (ExpectedValueType='DESCRIPTIVE' AND OriginalSourceValue IS NOT NULL)),
  CONSTRAINT CK_PatientObservation_Token CHECK(
   (ValueStatus='BLANK' AND (OriginalSourceValue IS NULL OR TRIM(OriginalSourceValue)=N'')) OR
   (ValueStatus='NOT_ENTERED' AND OriginalSourceValue IS NOT NULL AND TRIM(OriginalSourceValue)=N'-') OR
   (ValueStatus='PATIENT_SUPPRESSED' AND OriginalSourceValue IS NOT NULL AND TRIM(OriginalSourceValue)=N'--') OR
   (ValueStatus='CONFIDENTIAL_SUPPRESSED' AND OriginalSourceValue IS NOT NULL AND TRIM(OriginalSourceValue)=N'---') OR
   (ValueStatus IN ('REPORTED','INVALID','DESCRIPTIVE') AND OriginalSourceValue IS NOT NULL AND TRIM(OriginalSourceValue) NOT IN (N'',N'-',N'--',N'---'))
  )
 );
 IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'stg.PatientObservation') AND name=N'IX_PatientObservation_Measure')
 CREATE INDEX IX_PatientObservation_Measure ON stg.PatientObservation(PatientMeasureDefinitionID,PatientSourceRecordID);
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- Deployment inventory (not formal acceptance).
SELECT t.name TableName, COUNT(c.column_id) ActualColumns,
 CASE t.name WHEN 'PatientSourceRecord' THEN 8 WHEN 'PatientMeasureDefinition' THEN 10 ELSE 11 END ExpectedColumns
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.schema_id=SCHEMA_ID(N'stg') AND t.name IN ('PatientSourceRecord','PatientMeasureDefinition','PatientObservation') GROUP BY t.name ORDER BY t.name;
SELECT 'stg.PatientSourceRecord' TableName,COUNT_BIG(*) StagingRows FROM stg.PatientSourceRecord
UNION ALL SELECT 'stg.PatientMeasureDefinition',COUNT_BIG(*) FROM stg.PatientMeasureDefinition
UNION ALL SELECT 'stg.PatientObservation',COUNT_BIG(*) FROM stg.PatientObservation;
SELECT t.name TableName,c.column_id ColumnPosition,c.name ColumnName,TYPE_NAME(c.user_type_id) DataType,c.max_length MaxLengthBytes,c.is_nullable IsNullable,c.is_identity IsIdentity
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id WHERE t.schema_id=SCHEMA_ID(N'stg') AND t.name IN ('PatientSourceRecord','PatientMeasureDefinition','PatientObservation') ORDER BY t.name,c.column_id;

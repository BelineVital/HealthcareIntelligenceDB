-- 021_CreatePatientWarehouseTables.sql | Phase 05B.1 | v1.0
-- DDL only. Based on HIP-DOC-016 sections 23-27 and accepted staging DDL 018.
-- Run in SSMS as a complete script. No source or existing warehouse data changes.
-- Existing objects are not migrated; formal schema reconciliation follows deployment.
USE HealthcareIntelligenceDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF SCHEMA_ID(N'dw') IS NULL OR OBJECT_ID(N'dw.DimHealthCenter',N'U') IS NULL OR OBJECT_ID(N'dw.DimReportingYear',N'U') IS NULL
  THROW 51021, 'Required conformed dimensions are missing.', 1;
 IF OBJECT_ID(N'stg.PatientSourceRecord',N'U') IS NULL OR OBJECT_ID(N'stg.PatientMeasureDefinition',N'U') IS NULL OR OBJECT_ID(N'stg.PatientObservation',N'U') IS NULL
  THROW 51022, 'Required patient staging tables are missing.', 1;
 IF OBJECT_ID(N'dw.DimPatientMeasure',N'U') IS NULL
 CREATE TABLE dw.DimPatientMeasure (
  PatientMeasureKey int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimPatientMeasure PRIMARY KEY,
  ReportingYear smallint NOT NULL,
  SourceWorksheet nvarchar(128) NOT NULL,
  SourceFieldCode nvarchar(128) NOT NULL,
  SourceColumnPosition int NOT NULL,
  SourceDescription nvarchar(max) NOT NULL,
  ExpectedValueType varchar(16) NOT NULL,
  UnitOfMeasure varchar(20) NOT NULL,
  ApplicabilityRule varchar(20) NOT NULL,
  MeasureFamily nvarchar(100) NOT NULL,
  MeasureCategory nvarchar(200) NOT NULL,
  MeasureSubcategory nvarchar(200) NULL,
  SourceAgeCategory nvarchar(100) NULL,
  AnalyticalAgeGroup nvarchar(50) NULL,
  SexCategory nvarchar(30) NULL,
  InsuranceAgeCategory nvarchar(30) NULL,
  HierarchyRole varchar(24) NOT NULL,
  ParentCategoryCode nvarchar(128) NULL,
  AggregationGroup nvarchar(128) NULL,
  SortOrder int NULL,
  StagingMeasureDefinitionID int NOT NULL,
  CreatedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_DimPatientMeasure_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_DimPatientMeasure_Field UNIQUE(SourceWorksheet,ReportingYear,SourceFieldCode),
  CONSTRAINT UQ_DimPatientMeasure_Position UNIQUE(SourceWorksheet,ReportingYear,SourceColumnPosition),
  CONSTRAINT UQ_DimPatientMeasure_Staging UNIQUE(StagingMeasureDefinitionID),
  CONSTRAINT UQ_DimPatientMeasure_Reference UNIQUE(PatientMeasureKey,ReportingYear,SourceWorksheet,ExpectedValueType),
  CONSTRAINT CK_DimPatientMeasure_Year CHECK(ReportingYear BETWEEN 1900 AND 9999),
  CONSTRAINT CK_DimPatientMeasure_Worksheet CHECK(SourceWorksheet IN (N'Table3A',N'Table3B',N'Table4')),
  CONSTRAINT CK_DimPatientMeasure_Position CHECK(SourceColumnPosition>=3),
  CONSTRAINT CK_DimPatientMeasure_Type CHECK((ExpectedValueType='INTEGER' AND UnitOfMeasure IN ('PATIENTS','MEMBER_MONTHS')) OR (ExpectedValueType='DESCRIPTIVE' AND UnitOfMeasure='TEXT')),
  CONSTRAINT CK_DimPatientMeasure_Applicability CHECK(ApplicabilityRule IN ('ALL','330G','330H','UNKNOWN')),
  CONSTRAINT CK_DimPatientMeasure_Role CHECK(HierarchyRole IN ('DETAIL','SUBTOTAL','TOTAL','SUBSET','OVERLAPPING','DESCRIPTIVE','SUPPORTING')),
  CONSTRAINT CK_DimPatientMeasure_Sort CHECK(SortOrder IS NULL OR SortOrder>=0),
  CONSTRAINT CK_DimPatientMeasure_Labels CHECK(LEN(TRIM(MeasureFamily))>0 AND LEN(TRIM(MeasureCategory))>0)
 );
 IF OBJECT_ID(N'dw.FactPatientPopulation',N'U') IS NULL
 CREATE TABLE dw.FactPatientPopulation (
  PatientPopulationKey bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_FactPatientPopulation PRIMARY KEY,
  HealthCenterKey int NOT NULL,
  ReportingYearKey smallint NOT NULL,
  ReportedMalePatients bigint NULL,
  ReportedFemalePatients bigint NULL,
  TotalReportedPatients AS (CONVERT(decimal(20,0),ReportedMalePatients)+CONVERT(decimal(20,0),ReportedFemalePatients)) PERSISTED,
  MaleValueStatus varchar(24) NOT NULL,
  FemaleValueStatus varchar(24) NOT NULL,
  PopulationReportingStatus AS (CONVERT(varchar(16),CASE WHEN ReportedMalePatients IS NOT NULL AND ReportedFemalePatients IS NOT NULL THEN 'COMPLETE' ELSE 'UNAVAILABLE' END)) PERSISTED,
  SourceWorksheet nvarchar(128) NOT NULL,
  RawRecordID bigint NOT NULL,
  StagingSourceRecordID bigint NOT NULL,
  MaleStagingObservationID bigint NOT NULL,
  FemaleStagingObservationID bigint NOT NULL,
  LoadBatchID uniqueidentifier NOT NULL,
  CreatedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_FactPatientPopulation_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_FactPatientPopulation_Grain UNIQUE(HealthCenterKey,ReportingYearKey),
  CONSTRAINT UQ_FactPatientPopulation_Raw UNIQUE(SourceWorksheet,RawRecordID),
  CONSTRAINT UQ_FactPatientPopulation_Staging UNIQUE(StagingSourceRecordID),
  CONSTRAINT UQ_FactPatientPopulation_Male UNIQUE(MaleStagingObservationID),
  CONSTRAINT UQ_FactPatientPopulation_Female UNIQUE(FemaleStagingObservationID),
  CONSTRAINT FK_FactPatientPopulation_HealthCenter FOREIGN KEY(HealthCenterKey,ReportingYearKey) REFERENCES dw.DimHealthCenter(HealthCenterKey,ReportingYear),
  CONSTRAINT FK_FactPatientPopulation_Year FOREIGN KEY(ReportingYearKey) REFERENCES dw.DimReportingYear(ReportingYearKey),
  CONSTRAINT CK_FactPatientPopulation_Source CHECK(SourceWorksheet=N'Table3A' AND MaleStagingObservationID<>FemaleStagingObservationID),
  CONSTRAINT CK_FactPatientPopulation_Male CHECK((MaleValueStatus='REPORTED' AND ReportedMalePatients IS NOT NULL AND ReportedMalePatients>=0) OR (MaleValueStatus IN ('NOT_ENTERED','PATIENT_SUPPRESSED','CONFIDENTIAL_SUPPRESSED','BLANK','INVALID') AND ReportedMalePatients IS NULL)),
  CONSTRAINT CK_FactPatientPopulation_Female CHECK((FemaleValueStatus='REPORTED' AND ReportedFemalePatients IS NOT NULL AND ReportedFemalePatients>=0) OR (FemaleValueStatus IN ('NOT_ENTERED','PATIENT_SUPPRESSED','CONFIDENTIAL_SUPPRESSED','BLANK','INVALID') AND ReportedFemalePatients IS NULL))
 );
 IF OBJECT_ID(N'dw.FactPatientObservation',N'U') IS NULL
 CREATE TABLE dw.FactPatientObservation (
  PatientObservationKey bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_FactPatientObservation PRIMARY KEY,
  HealthCenterKey int NOT NULL,
  ReportingYearKey smallint NOT NULL,
  PatientMeasureKey int NOT NULL,
  SourceWorksheet nvarchar(128) NOT NULL,
  ExpectedValueType varchar(16) NOT NULL,
  NumericValue bigint NULL,
  ValueStatus varchar(24) NOT NULL,
  ReportingApplicability varchar(16) NOT NULL,
  RawRecordID bigint NOT NULL,
  StagingSourceRecordID bigint NOT NULL,
  StagingObservationID bigint NOT NULL,
  LoadBatchID uniqueidentifier NOT NULL,
  CreatedAtUTC datetime2(3) NOT NULL CONSTRAINT DF_FactPatientObservation_UTC DEFAULT SYSUTCDATETIME(),
  CONSTRAINT UQ_FactPatientObservation_Grain UNIQUE(HealthCenterKey,ReportingYearKey,PatientMeasureKey),
  CONSTRAINT UQ_FactPatientObservation_Staging UNIQUE(StagingObservationID),
  CONSTRAINT FK_FactPatientObservation_HealthCenter FOREIGN KEY(HealthCenterKey,ReportingYearKey) REFERENCES dw.DimHealthCenter(HealthCenterKey,ReportingYear),
  CONSTRAINT FK_FactPatientObservation_Year FOREIGN KEY(ReportingYearKey) REFERENCES dw.DimReportingYear(ReportingYearKey),
  CONSTRAINT FK_FactPatientObservation_Measure FOREIGN KEY(PatientMeasureKey,ReportingYearKey,SourceWorksheet,ExpectedValueType) REFERENCES dw.DimPatientMeasure(PatientMeasureKey,ReportingYear,SourceWorksheet,ExpectedValueType),
  CONSTRAINT CK_FactPatientObservation_Status CHECK(ValueStatus IN ('REPORTED','NOT_ENTERED','PATIENT_SUPPRESSED','CONFIDENTIAL_SUPPRESSED','BLANK','INVALID','DESCRIPTIVE')),
  CONSTRAINT CK_FactPatientObservation_Applicability CHECK(ReportingApplicability IN ('APPLICABLE','NOT_APPLICABLE','UNKNOWN')),
  CONSTRAINT CK_FactPatientObservation_Numeric CHECK((ValueStatus='REPORTED' AND ExpectedValueType='INTEGER' AND NumericValue IS NOT NULL AND NumericValue>=0) OR (ValueStatus<>'REPORTED' AND NumericValue IS NULL)),
  CONSTRAINT CK_FactPatientObservation_Descriptive CHECK(ValueStatus<>'DESCRIPTIVE' OR ExpectedValueType='DESCRIPTIVE')
 );
 IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dw.FactPatientObservation') AND name=N'IX_FactPatientObservation_MeasureYear')
  CREATE INDEX IX_FactPatientObservation_MeasureYear ON dw.FactPatientObservation(PatientMeasureKey,ReportingYearKey,HealthCenterKey);
 IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dw.FactPatientPopulation') AND name=N'IX_FactPatientPopulation_Year')
  CREATE INDEX IX_FactPatientPopulation_Year ON dw.FactPatientPopulation(ReportingYearKey,HealthCenterKey);
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- Deployment inventory; not formal technical acceptance.
SELECT t.name AS TableName,COUNT(c.column_id) AS ActualColumns,
 CASE t.name WHEN N'DimPatientMeasure' THEN 22 WHEN N'FactPatientPopulation' THEN 16 ELSE 14 END AS ExpectedColumns
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.schema_id=SCHEMA_ID(N'dw') AND t.name IN (N'DimPatientMeasure',N'FactPatientPopulation',N'FactPatientObservation')
GROUP BY t.name ORDER BY t.name;
SELECT N'dw.DimPatientMeasure' AS TableName,COUNT_BIG(*) AS WarehouseRows FROM dw.DimPatientMeasure
UNION ALL SELECT N'dw.FactPatientPopulation',COUNT_BIG(*) FROM dw.FactPatientPopulation
UNION ALL SELECT N'dw.FactPatientObservation',COUNT_BIG(*) FROM dw.FactPatientObservation;
SELECT t.name AS TableName,c.column_id AS ColumnPosition,c.name AS ColumnName,TYPE_NAME(c.user_type_id) AS DataType,c.max_length AS MaxLengthBytes,c.precision,c.scale,c.is_nullable,c.is_identity,c.is_computed
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.schema_id=SCHEMA_ID(N'dw') AND t.name IN (N'DimPatientMeasure',N'FactPatientPopulation',N'FactPatientObservation') ORDER BY t.name,c.column_id;

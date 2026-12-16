-- 023_LoadPatientWarehouseFacts.sql | Phase 05B.1 | v1.0
-- Accepted 2025 staging batch; insert-only, atomic load of both facts.
-- Dependencies: 020 v1.2, 021, 022 and HIP-DOC-016 section 10.
USE HealthcareIntelligenceDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DROP TABLE IF EXISTS #ExpectedObservation;
DROP TABLE IF EXISTS #ExpectedPopulation;
DECLARE @ObservationInserted bigint=0,@PopulationInserted bigint=0,@LockResult int,@ExistingO bigint,@ExistingP bigint,@ExecutionResult varchar(24);
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC @LockResult=sys.sp_getapplock @Resource=N'HIP.PatientWarehouseFacts',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=30000;
 IF @LockResult<0 THROW 51023,'Unable to acquire patient fact load lock.',1;
 -- A. Preflight; hold source and dimension read locks through commit.
 IF (SELECT COUNT_BIG(*) FROM stg.PatientSourceRecord WITH (HOLDLOCK))<>4068
 OR (SELECT COUNT_BIG(*) FROM stg.PatientMeasureDefinition WITH (HOLDLOCK))<>291
 OR (SELECT COUNT_BIG(*) FROM stg.PatientObservation WITH (HOLDLOCK))<>394596
 OR (SELECT COUNT_BIG(*) FROM dw.DimPatientMeasure WITH (HOLDLOCK))<>291
 THROW 51024,'Unexpected accepted source or dimension population.',1;
 IF EXISTS (SELECT 1 FROM stg.PatientSourceRecord WHERE SourceReportingYear<>2025)
 OR EXISTS (SELECT 1 FROM stg.PatientMeasureDefinition WHERE SourceReportingYear<>2025)
 THROW 51025,'Unexpected reporting year.',1;
 -- B. Resolve every observation using conformed keys and staging measure lineage.
 SELECT h.HealthCenterKey,y.ReportingYearKey,d.PatientMeasureKey,
 o.SourceWorksheet,o.ExpectedValueType,o.NumericValue,o.ValueStatus,o.ReportingApplicability,
 r.RawRecordID,r.PatientSourceRecordID AS StagingSourceRecordID,
 o.PatientObservationID AS StagingObservationID,r.LoadBatchID
 INTO #ExpectedObservation
 FROM stg.PatientObservation o WITH (HOLDLOCK)
 JOIN stg.PatientSourceRecord r WITH (HOLDLOCK) ON r.PatientSourceRecordID=o.PatientSourceRecordID AND r.SourceWorksheet=o.SourceWorksheet AND r.SourceReportingYear=o.SourceReportingYear
 JOIN stg.PatientMeasureDefinition m WITH (HOLDLOCK) ON m.PatientMeasureDefinitionID=o.PatientMeasureDefinitionID AND m.SourceWorksheet=o.SourceWorksheet AND m.SourceReportingYear=o.SourceReportingYear AND m.ExpectedValueType=o.ExpectedValueType
 JOIN dw.DimPatientMeasure d WITH (HOLDLOCK) ON d.StagingMeasureDefinitionID=m.PatientMeasureDefinitionID AND d.ReportingYear=m.SourceReportingYear AND d.SourceWorksheet=m.SourceWorksheet AND d.SourceFieldCode=m.SourceFieldCode AND d.ExpectedValueType=m.ExpectedValueType
 JOIN dw.DimHealthCenter h WITH (HOLDLOCK) ON h.BHCMISID=r.BHCMISID AND h.ReportingYear=r.SourceReportingYear
 JOIN dw.DimReportingYear y WITH (HOLDLOCK) ON y.ReportingYear=r.SourceReportingYear AND y.ReportingYearKey=h.ReportingYear;
 IF (SELECT COUNT_BIG(*) FROM #ExpectedObservation)<>394596 THROW 51026,'Observation key resolution count mismatch.',1;
 CREATE UNIQUE CLUSTERED INDEX IX_ExpectedObservation ON #ExpectedObservation(StagingObservationID);
 CREATE UNIQUE INDEX IX_ExpectedObservation_Grain ON #ExpectedObservation(HealthCenterKey,ReportingYearKey,PatientMeasureKey);
 IF EXISTS (SELECT PatientObservationID FROM stg.PatientObservation EXCEPT SELECT StagingObservationID FROM #ExpectedObservation) THROW 51027,'Unresolved staging observation.',1;
 -- C. Authoritative population: pair the two reported sex totals from the same source row.
 SELECT a.HealthCenterKey,a.ReportingYearKey,a.NumericValue AS ReportedMalePatients,b.NumericValue AS ReportedFemalePatients,
 a.ValueStatus AS MaleValueStatus,b.ValueStatus AS FemaleValueStatus,a.SourceWorksheet,a.RawRecordID,a.StagingSourceRecordID,
 a.StagingObservationID AS MaleStagingObservationID,b.StagingObservationID AS FemaleStagingObservationID,a.LoadBatchID
 INTO #ExpectedPopulation
 FROM #ExpectedObservation a
 JOIN #ExpectedObservation b ON b.HealthCenterKey=a.HealthCenterKey AND b.ReportingYearKey=a.ReportingYearKey AND b.StagingSourceRecordID=a.StagingSourceRecordID AND b.RawRecordID=a.RawRecordID AND b.LoadBatchID=a.LoadBatchID
 JOIN dw.DimPatientMeasure ma ON ma.PatientMeasureKey=a.PatientMeasureKey
 JOIN dw.DimPatientMeasure mb ON mb.PatientMeasureKey=b.PatientMeasureKey
 WHERE a.SourceWorksheet=N'Table3A' AND b.SourceWorksheet=N'Table3A'
 AND ma.SourceFieldCode=N'T3a_L39_Ca' AND mb.SourceFieldCode=N'T3a_L39_Cb'
 AND a.ExpectedValueType='INTEGER' AND b.ExpectedValueType='INTEGER';
 IF (SELECT COUNT_BIG(*) FROM #ExpectedPopulation)<>1356 THROW 51028,'Authoritative population pairing mismatch.',1;
 CREATE UNIQUE CLUSTERED INDEX IX_ExpectedPopulation ON #ExpectedPopulation(HealthCenterKey,ReportingYearKey);
 IF EXISTS (SELECT 1 FROM #ExpectedPopulation WHERE MaleValueStatus<>'REPORTED' OR FemaleValueStatus<>'REPORTED' OR ReportedMalePatients IS NULL OR ReportedFemalePatients IS NULL) THROW 51029,'Unexpected unavailable authoritative total in accepted 2025 batch.',1;
 -- D. Lock both targets; reject partial populations. No repair or update.
 SELECT @ExistingP=COUNT_BIG(*) FROM dw.FactPatientPopulation WITH (TABLOCKX,HOLDLOCK);
 SELECT @ExistingO=COUNT_BIG(*) FROM dw.FactPatientObservation WITH (TABLOCKX,HOLDLOCK);
 IF @ExistingP=0 AND @ExistingO=0
 BEGIN
  INSERT dw.FactPatientPopulation (HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID)
  SELECT HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID FROM #ExpectedPopulation;
  SET @PopulationInserted=@@ROWCOUNT;
  INSERT dw.FactPatientObservation (HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID)
  SELECT HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID FROM #ExpectedObservation;
  SET @ObservationInserted=@@ROWCOUNT;
  SET @ExecutionResult='INITIAL LOAD';
 END
 ELSE IF @ExistingP=1356 AND @ExistingO=394596 SET @ExecutionResult='IDENTICAL REPEAT';
 ELSE THROW 51030,'Partial or unexpected fact population; no changes permitted.',1;
 -- E. Bidirectional reconciliation of all non-generated attributes.
 IF (SELECT COUNT_BIG(*) FROM dw.FactPatientPopulation)<>1356
 OR EXISTS (SELECT HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID FROM #ExpectedPopulation EXCEPT SELECT HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID FROM dw.FactPatientPopulation)
 OR EXISTS (SELECT HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID FROM dw.FactPatientPopulation EXCEPT SELECT HealthCenterKey,ReportingYearKey,ReportedMalePatients,ReportedFemalePatients,MaleValueStatus,FemaleValueStatus,SourceWorksheet,RawRecordID,StagingSourceRecordID,MaleStagingObservationID,FemaleStagingObservationID,LoadBatchID FROM #ExpectedPopulation)
 THROW 51031,'FactPatientPopulation reconciliation failed.',1;
 IF (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation)<>394596
 OR EXISTS (SELECT HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID FROM #ExpectedObservation EXCEPT SELECT HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID FROM dw.FactPatientObservation)
 OR EXISTS (SELECT HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID FROM dw.FactPatientObservation EXCEPT SELECT HealthCenterKey,ReportingYearKey,PatientMeasureKey,SourceWorksheet,ExpectedValueType,NumericValue,ValueStatus,ReportingApplicability,RawRecordID,StagingSourceRecordID,StagingObservationID,LoadBatchID FROM #ExpectedObservation)
 THROW 51031,'FactPatientObservation reconciliation failed.',1;
 IF EXISTS (SELECT 1 FROM dw.FactPatientPopulation WHERE PopulationReportingStatus<>'COMPLETE' OR TotalReportedPatients IS NULL OR TotalReportedPatients<>CONVERT(decimal(20,0),ReportedMalePatients)+CONVERT(decimal(20,0),ReportedFemalePatients)) THROW 51032,'Computed population reconciliation failed.',1;
 IF (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ValueStatus='REPORTED')<>285070
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ValueStatus='NOT_ENTERED')<>51909
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ValueStatus='PATIENT_SUPPRESSED')<>57512
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ValueStatus='DESCRIPTIVE')<>105
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ValueStatus='REPORTED' AND NumericValue=0)<>94762
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ReportingApplicability='APPLICABLE')<>384826
 OR (SELECT COUNT_BIG(*) FROM dw.FactPatientObservation WHERE ReportingApplicability='NOT_APPLICABLE')<>9770
 THROW 51033,'Accepted status, zero or applicability baseline mismatch.',1;
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
-- F. Results (no permanent writes).
SELECT @PopulationInserted AS PopulationRecordsInserted,@ObservationInserted AS ObservationRecordsInserted,@ExecutionResult AS ExecutionResult;
SELECT y.ReportingYear,COUNT_BIG(*) AS ReportingOrganizations,
 COUNT_BIG(p.TotalReportedPatients) AS OrganizationsWithAvailablePatientTotals,
 SUM(CONVERT(decimal(38,0),p.ReportedMalePatients)) AS ReportedMalePatients,
 SUM(CONVERT(decimal(38,0),p.ReportedFemalePatients)) AS ReportedFemalePatients,
 SUM(p.TotalReportedPatients) AS TotalReportedPatients
FROM dw.FactPatientPopulation p JOIN dw.DimReportingYear y ON y.ReportingYearKey=p.ReportingYearKey GROUP BY y.ReportingYear;
SELECT SourceWorksheet,COUNT_BIG(*) AS ObservationCount FROM dw.FactPatientObservation GROUP BY SourceWorksheet ORDER BY SourceWorksheet;
SELECT ValueStatus,COUNT_BIG(*) AS ObservationCount FROM dw.FactPatientObservation GROUP BY ValueStatus ORDER BY ValueStatus;
SELECT ReportingApplicability,COUNT_BIG(*) AS ObservationCount FROM dw.FactPatientObservation GROUP BY ReportingApplicability ORDER BY ReportingApplicability;
DROP TABLE #ExpectedObservation;
DROP TABLE #ExpectedPopulation;

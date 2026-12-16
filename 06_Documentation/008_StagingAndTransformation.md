# Staging and Transformation Implementation

## 1. Implementation Overview

- **Project:** Healthcare Intelligence Platform
- **Database:** HealthcareIntelligenceDB
- **Source:** H80-2025.xlsx
- **Reporting Year:** 2025
- **Implementation Completion Date:** December 12, 2026
- **Development Phase:** Phase 3 — Staging and Transformation
- **Status:** Implementation and scoped validation completed; outstanding considerations documented

### Supporting Scripts

| Script | Purpose |
|---|---|
| 005_ValidateDatabaseSchemas.sql | Validate foundational database schemas |
| 006_CreateStagingHealthCenterTables.sql | Create typed staging tables and constraints |
| 007_LoadStagingHealthCenterData.sql | Transform, load and validate health center records |
| 008_LoadStagingHealthCenterSiteData.sql | Audit, transform, load and validate health center site records |

### Supporting Documentation

- 004_RawDataProfilingFindings.md
- DataQuality/DQ001_CentersWithoutSites.csv
- DataQuality/DQ002_DuplicateSiteRecords.csv
- DataQuality/DQ003_DuplicateSiteKeys.csv
- DataQuality/DQ004_IncompleteAddressKeys.csv

## 2. Staging Objectives

The staging and transformation phase was conducted to:

- Establish typed and standardized representations of raw source data.
- Implement transformation rules established during raw data profiling.
- Preserve original source records and ingestion lineage.
- Exclude redundant business records through a documented and reproducible process.
- Enforce appropriate database constraints.
- Validate transformed record populations and relationships.
- Establish repeat-load protection for unchanged source data.
- Prepare validated data for downstream dimensional modeling.

## 3. Database Architecture

The implementation maintains separation between raw source data, transformation audit records and standardized staging data.

| Schema | Responsibility |
|---|---|
| raw | Preserve original source records and ingestion metadata |
| audit | Maintain ingestion tracking and duplicate exclusion lineage |
| stg | Store typed, cleaned and standardized source records |

### 3.1 Data Flow

```text
H80-2025.xlsx
    |
    v
Raw Ingestion Layer
    |
    +-- raw.HealthCenterInfo
    |       |
    |       v
    |   stg.HealthCenterInfo
    |
    +-- raw.HealthCenterSiteInfo
            |
            +-- Duplicate Identification
            |       |
            |       v
            |   audit.HealthCenterSiteDuplicateExclusion
            |
            +-- Eligible Source Records
                    |
                    v
                stg.HealthCenterSiteInfo
```

The raw layer remains the preserved representation of the original source dataset.

Staging transformations do not modify or delete original raw records.

## 4. Table Definitions and Record Grain

### 4.1 Health Center Staging

**Table:** stg.HealthCenterInfo

**Record Grain:** One health center per source reporting year.

**Business Key:** SourceReportingYear + BHCMISID

**Primary Key:** StagingRecordID

The table contains standardized organization identifiers, address information, project director contact information, funding indicators and geographic classifications.

Database constraints enforce:

- Unique health center business keys.
- Valid raw record references.
- Agreement between ReportingYear and SourceReportingYear.
- Non-null required identification fields.

### 4.2 Health Center Site Staging

**Table:** stg.HealthCenterSiteInfo

**Record Grain:** One retained source site business record.

**Primary Key:** StagingRecordID

**Unique Source Reference:** RawRecordID

The table contains standardized site identification, operational characteristics, location classifications, address information, Medicaid identifiers and source reporting timestamps.

Database constraints enforce:

- Unique raw record references.
- Valid raw record lineage.
- Non-null required identification fields.
- Weekly operating hours between 0 and 168 when populated.

The source dataset does not contain a dedicated persistent site identifier.

StagingRecordID represents a technical staging identifier and must not be interpreted as a persistent site business identifier across reporting years.

### 4.3 Duplicate Exclusion Audit

**Table:** audit.HealthCenterSiteDuplicateExclusion

**Record Grain:** One audit record per excluded raw site record.

**Primary Key:** DuplicateExclusionID

**Unique Source Reference:** ExcludedRawRecordID

The audit table preserves:

- Source reporting year.
- Ingestion batch identifier.
- Retained raw record identifier.
- Excluded raw record identifier.
- Exclusion reason.
- Deduplication rule version.
- UTC exclusion timestamp.

Foreign key constraints ensure that both retained and excluded records exist in the raw source table.

A check constraint prevents a record from referencing itself as an excluded duplicate.

## 5. Source-to-Target Transformation Rules

### 5.1 General Standardization

| Transformation Category | Implementation |
|---|---|
| Text standardization | Trim leading and trailing spaces |
| Missing-value handling | Convert applicable source placeholders to NULL |
| Source identifiers | Preserve as text |
| State abbreviations | Standardize to uppercase |
| ZIP codes | Preserve as text |
| Source lineage | Preserve RawRecordID, SourceReportingYear and LoadBatchID |
| Staging timestamps | Record staging insertion time in UTC |

Missing source values are not automatically interpreted as zero, false or inactive.

### 5.2 Health Center Transformations

| Field or Category | Transformation |
|---|---|
| BHCMISID | Trim and preserve as NVARCHAR(20) |
| GrantNumber | Trim and preserve as NVARCHAR(20) |
| ReportingYear | Convert to SMALLINT using TRY_CONVERT |
| HealthCenterName | Trim and preserve source name |
| HealthCenterState | Trim and convert to uppercase |
| HealthCenterOtherAddress | Convert applicable placeholders to NULL |
| HealthCenterZIPCode | Preserve as text; convert applicable placeholders to NULL |
| ProjectDirectorPhoneExt | Convert applicable placeholders to NULL |
| ProjectDirectorFax | Convert applicable placeholders to NULL |
| FundingCHC | Convert to BIT |
| FundingMSAW | Convert to BIT |
| FundingHP | Convert to BIT |
| FundingRPH | Convert to BIT |
| UrbanRuralFlag | Trim and preserve source classification |

Missing-value standardization is applied selectively to designated health center fields.

### 5.3 Health Center Site Transformations

| Field or Category | Transformation |
|---|---|
| BHCMISID and GrantNumber | Preserve as text |
| HealthCenterName and SiteName | Standardize text while preserving source identification |
| Site classifications | Standardize text and applicable missing-value placeholders |
| Operational classifications | Preserve standardized source categories |
| TotalWeeklyHoursOfOperation | Convert to DECIMAL(7,2) |
| Physical and mailing addresses | Standardize text and applicable missing values |
| State abbreviations | Convert to uppercase |
| ZIP codes | Preserve as text |
| Medicaid identifiers | Preserve as text |
| DataAsof | Convert to DATETIMEOFFSET(0) |

Numeric and date conversions were evaluated before staging insertion.

Three source records contained missing weekly operating hours represented by a hyphen. These values were standardized to NULL rather than assigned an assumed numeric value.

## 6. Duplicate Exclusion and Audit Strategy

### 6.1 Deduplication Rule

- **Rule Version:** 1.0
- **Exclusion Reason:** Redundant source business record

Duplicate identification evaluates source business attributes within the same reporting year while excluding technical ingestion metadata.

The lowest RawRecordID is retained within an identified redundant business record group.

Comparisons follow SQL Server collation and string comparison behavior.

The deduplication process does not exclude records solely because they share a site name or physical address.

### 6.2 Audit-Driven Exclusion

Duplicate exclusion decisions are persisted in audit.HealthCenterSiteDuplicateExclusion before site staging insertion.

The staging load references the audit table to identify eligible source records using:

- ExcludedRawRecordID.
- SourceReportingYear.
- RuleVersion.

This approach separates duplicate identification from staging insertion and preserves an explicit record of exclusion decisions.

### 6.3 Duplicate Exclusion Results

| Metric | Record Count |
|---|---:|
| Raw site records | 16,675 |
| Audited redundant records | 14 |
| Distinct excluded raw records | 14 |
| Affected retained raw records | 14 |
| Eligible staging records | 16,661 |

All excluded records remain available in the raw source table.

## 7. Data Quality Findings and Disposition

### 7.1 Original Profiling Findings

| Finding ID | Finding | Staging Disposition |
|---|---|---|
| DQ001 | Health centers without associated sites | Accepted source condition; all four health centers retained |
| DQ002 | Redundant site business records | Addressed through audited exclusion of 14 redundant records |
| DQ003 | Duplicate candidate site keys | Nonredundant records retained; persistent site identification remains outstanding |
| DQ004 | Incomplete address keys | Retained; physical addresses are not treated as mandatory unique identifiers |

Original profiling evidence is preserved in the DataQuality directory.

### 7.2 Transformation Rule Compliance

| Rule ID | Requirement | Implementation Status |
|---|---|---|
| STG-001 | Preserve all original raw records | Verified through population and lineage reconciliation |
| STG-002 | Exclude redundant business records within the same reporting year | Verified |
| STG-003 | Retain sites with identical names but different addresses | Implemented through business-record deduplication logic |
| STG-004 | Retain distinct operations sharing a physical address | Implemented through business-record deduplication logic |
| STG-005 | Flag unresolved site record conflicts | Outstanding |
| STG-006 | Retain health centers without associated sites | Verified through complete health center retention |
| STG-007 | Standardize missing-value placeholders where appropriate | Implemented |
| STG-008 | Preserve source identifiers as text | Implemented |
| STG-009 | Maintain source record lineage throughout transformation | Verified |
| STG-010 | Do not assume site names or addresses are persistent unique identifiers | Design requirement upheld |

Formal conflict flagging remains an outstanding requirement. Unresolved nonredundant records are retained rather than silently excluded.

### 7.3 Accepted Source Limitations

Three retained site records contain missing weekly operating hours.

These records remain eligible for staging because weekly operating hours are not required for source record identification or retention.

The missing values must be considered when calculating downstream operational capacity metrics.

## 8. Pre-Load Validation

Pre-load validation was conducted to evaluate the transformed site population before insertion.

### 8.1 Site Transformation Validation

| Validation Check | Result |
|---|---:|
| Eligible staging records | 16,661 |
| Missing BHCMISID | 0 |
| Missing HealthCenterName | 0 |
| Missing SiteName | 0 |
| NULL weekly operating hours | 3 |
| Invalid weekly operating hours | 0 |
| NULL DataAsof | 0 |

### 8.2 Field Length Validation

All 22 assessed site text fields were evaluated against their target staging column lengths.

No records exceeded the defined target column lengths.

### 8.3 Parent Relationship Validation

| Metric | Record Count |
|---|---:|
| Raw site records | 16,675 |
| Matched parent records | 16,675 |
| Unmatched parent records | 0 |

All raw site records were matched to a corresponding health center using BHCMISID and SourceReportingYear.

## 9. Post-Load Reconciliation and Validation

### 9.1 Population Reconciliation

| Entity | Raw Records | Excluded | Expected Staging | Actual Staging | Variance |
|---|---:|---:|---:|---:|---:|
| Health Centers | 1,356 | 0 | 1,356 | 1,356 | 0 |
| Health Center Sites | 16,675 | 14 | 16,661 | 16,661 | 0 |
| Total | 18,031 | 14 | 18,017 | 18,017 | 0 |

**Reconciliation Status:** PASS

### 9.2 Health Center Integrity Validation

Supporting script: 007_LoadStagingHealthCenterData.sql — Section A4.

| Validation Check | Exception Count | Status |
|---|---:|---|
| Raw records missing from staging | 0 | PASS |
| Staging records missing from raw | 0 | PASS |
| Business identifier mismatches | 0 | PASS |
| Reporting year mismatches | 0 | PASS |
| Load batch lineage mismatches | 0 | PASS |
| Missing required business fields | 0 | PASS |
| Missing converted funding flags | 0 | PASS |
| Funding flag value mismatches | 0 | PASS |

### 9.3 Site Record-Level Lineage Validation

Supporting script: 008_LoadStagingHealthCenterSiteData.sql — Section B7b.

| Validation Metric | Record Count |
|---|---:|
| Raw site records | 16,675 |
| Staged only | 16,661 |
| Excluded only | 14 |
| Staged and excluded | 0 |
| Unaccounted records | 0 |
| Staging lineage mismatches | 0 |
| Audited exclusions | 14 |
| Matched retained records | 14 |
| Missing retained records | 0 |

Every raw site record was accounted for through either staging retention or audited exclusion.

The mutually exclusive disposition was verified through reconciliation queries rather than enforced by a cross-table database constraint.

### 9.4 Site Post-Load Data Quality Validation

Supporting script: 008_LoadStagingHealthCenterSiteData.sql — Section B7c.

| Validation Check | Expected | Actual | Status |
|---|---:|---:|---|
| Staging records | 16,661 | 16,661 | PASS |
| Distinct raw records | 16,661 | 16,661 | PASS |
| Missing BHCMISID | 0 | 0 | PASS |
| Missing HealthCenterName | 0 | 0 | PASS |
| Missing SiteName | 0 | 0 | PASS |
| NULL weekly operating hours | 3 | 3 | PASS |
| Invalid weekly operating hours | 0 | 0 | PASS |
| NULL DataAsof | 0 | 0 | PASS |
| Unmatched parent records | 0 | 0 | PASS |

Post-load results matched the established pre-load expectations.

## 10. Idempotency and Rerun Behavior

### 10.1 Health Center Load

The health center staging load implements:

- An explicit database transaction.
- XACT_ABORT.
- TRY/CATCH error handling.
- Rollback on transaction failure.
- NOT EXISTS filtering against existing raw record references.
- UPDLOCK and HOLDLOCK during existing-record checks.

The business key constraint provides additional protection against duplicate health center records within a reporting year.

### 10.2 Site Load

The site staging process implements:

- Existing audit record checks.
- Audit-driven exclusion filtering.
- Existing staging record checks.
- Unique constraints on excluded and staged raw record references.

### 10.3 Sequential Rerun Validation

Validation date: December 12, 2026.

| Validation Check | Expected | Actual | Status |
|---|---:|---:|---|
| Additional duplicate exclusion audit records | 0 | 0 | PASS |
| Additional site staging records | 0 | 0 | PASS |
| Raw site population | 16,675 | 16,675 | PASS |
| Audited exclusion population | 14 | 14 | PASS |
| Site staging population | 16,661 | 16,661 | PASS |

Sequential site load testing confirmed that rerunning the audit and staging insertion logic against unchanged source data did not create additional records.

A separate health center zero-insert rerun result is not included in this assessment.

### 10.4 Rerun Limitations

The current implementation does not establish:

- Concurrent execution safety for the complete pipeline.
- Automated handling of corrected source records.
- Historical exclusion decisions across multiple rule versions.
- Atomic execution of the complete site audit and staging workflow.

The current audit uniqueness constraint permits one exclusion decision per excluded raw record, despite preserving the rule version.

These considerations are deferred to future pipeline hardening.

## 11. Performance Investigation

### 11.1 Incident Overview

- **Incident ID:** PERF-001
- **Date:** December 12, 2026
- **Affected Process:** Health center site transformation
- **Environment:** Local SQL Server development instance
- **Status:** Resolved for the current development session

### 11.2 Observed Symptoms

The site transformation query remained in execution for an extended period despite the relatively small source population.

SQL Server diagnostic queries identified a suspended request with a RESOURCE_SEMAPHORE wait.

### 11.3 Diagnostic Findings

| Diagnostic Metric | Observed Value |
|---|---:|
| Wait type | RESOURCE_SEMAPHORE |
| Blocking session ID | 0 |
| Elapsed execution time | Approximately 117 seconds |
| CPU execution time | 50 milliseconds |
| Requested query memory | 52.03 MB |
| Required query memory | 0.625 MB |
| Granted query memory | 0 MB |
| Available resource semaphore memory | Approximately 6.45 MB |
| Total physical memory | Approximately 7,846 MB |
| Available physical memory before cleanup | Approximately 718 MB |

The request was waiting for an execution memory grant rather than actively consuming significant CPU resources.

No blocking session was identified.

The SQL Server maximum server memory configuration was not explicitly restricted to a low configured value.

### 11.4 Corrective Actions

The local development environment was reviewed for competing memory usage.

Unnecessary applications were removed and nonessential application processes were closed.

Available physical memory was subsequently reassessed.

| Metric | Before Cleanup | After Cleanup |
|---|---:|---:|
| Windows memory utilization | 89% | 63% |
| Available physical memory | 718 MB | 2,233 MB |

Following environment cleanup, the transformation query completed within seconds.

### 11.5 Resolution Assessment

Observed diagnostic evidence and successful execution following memory recovery support local environment memory pressure as the contributing cause of the execution delay.

The incident did not require modification of source records or removal of staging integrity constraints.

MAXDOP 1 was retained in the site transformation execution logic during the investigation.

The independent performance impact of this query hint was not established.

### 11.6 Future Considerations

- Monitor available physical memory during development.
- Evaluate execution plans when transformation complexity increases.
- Review query memory grants as additional reporting years are introduced.
- Assess development environment capacity before larger-scale ingestion.
- Reevaluate diagnostic query hints during future performance optimization.

## 12. Outstanding Considerations

The following considerations remain outside the completed staging validation scope:

| Consideration | Disposition |
|---|---|
| Persistent site identity across reporting years | Address during dimensional modeling and longitudinal source assessment |
| Formal flagging of unresolved site conflicts | Outstanding STG-005 requirement |
| Missing weekly operating hours | Accepted source limitation; preserve NULL |
| Centers without associated sites | Accepted source condition |
| Source correction and replacement handling | Future pipeline hardening |
| Concurrent pipeline execution | Future pipeline hardening |
| Historical deduplication rule decisions | Future audit architecture enhancement |
| Unified transactional site workflow | Future pipeline hardening |
| Additional reporting year validation | Required before establishing longitudinal behavior |

These considerations must not be interpreted as resolved solely because the current reporting population passed staging validation.

## 13. Conclusion

The staging and transformation implementation successfully established typed and standardized representations of the 2025 HRSA health center and site source populations.

A total of 18,017 records were retained in staging, with 14 redundant site records excluded through a documented audit process.

All 18,031 original source records remain preserved in the raw layer.

Population reconciliation, source lineage validation, required field validation, funding conversion validation and site relationship validation produced the expected results.

Sequential site rerun testing confirmed repeat-load protection against unchanged source data.

The validated staging population supports progression to dimensional modeling, subject to the documented source limitations and outstanding requirements.
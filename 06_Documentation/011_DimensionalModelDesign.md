# Healthcare Intelligence Platform — Dimensional Model Design

## 1. Document Overview

- **Project:** Healthcare Intelligence Platform
- **Database:** HealthcareIntelligenceDB
- **Development Phase:** Phase 4 — Dimensional Modeling
- **Implementation Release:** Release 1 — Healthcare Organization and Site Intelligence
- **Author:** Beline Vital
- **Created:** December 12, 2026
- **Version:** 1.0
- **Status:** Approved conceptual architecture; physical implementation pending

### 1.1 Supporting Documentation

- [004_RawDataProfilingFindings.md](004_RawDataProfilingFindings.md)
- [008_StagingAndTransformation.md](008_StagingAndTransformation.md)
- [009_BusinessRequirements.md](009_BusinessRequirements.md)
- [010_SourceCapabilityAssessment.md](010_SourceCapabilityAssessment.md)

## 2. Purpose

This document establishes the dimensional architecture, logical table specifications, key strategies, historical reporting behavior and validation requirements for Release 1 of the Healthcare Intelligence Platform.

The dimensional model is designed to support healthcare organization and service site intelligence while establishing a scalable foundation for future population, workforce, clinical, financial and operational reporting.

The design preserves the distinct reporting grains identified in the validated staging population and prevents unsupported aggregation across analytical subject areas.

## 3. Approved Architectural Decisions

| Decision ID | Architectural Decision | Status |
|---|---|---|
| ADR-009 | Implement independent organization reporting and site operations fact tables | Approved |
| ADR-010 | Preserve health center descriptive attributes by reporting year | Approved |
| ADR-011 | Store annual funding indicators in FactHealthCenterAnnual | Approved |
| ADR-012 | Defer geography normalization until Release 2 | Approved |
| ADR-013 | Preserve reported site record identity without inventing persistent facility identifiers | Approved |

### 3.1 Additional Physical Design Conventions

The following implementation conventions are proposed as part of the detailed design:

- Establish a dedicated dw schema.
- Use integer surrogate keys for dimensional records.
- Use bigint surrogate keys for fact records.
- Preserve raw and staging record lineage.
- Use explicit primary, foreign, unique and check constraints.
- Enforce reporting-year consistency across related records.
- Maintain separate analytical facts for distinct business processes.
- Prevent duplicate warehouse records during repeated loads.

Exact source-derived SQL data types and field lengths will be verified against the staging schema before physical implementation.

## 4. Release 1 Scope

### 4.1 Source Foundation

| Source Table | Validated Records |
|---|---:|
| stg.HealthCenterInfo | 1,356 |
| stg.HealthCenterSiteInfo | 16,661 |
| Total | 18,017 |

The initial reporting population represents reporting year 2025.

### 4.2 Supported Business Requirements

| Requirement | Supported Analytical Scope |
|---|---|
| BR-001 | Healthcare organization and reported service site characteristics |
| BR-002 | Geographic service footprint |
| BR-003 | Reported operating schedules and weekly operating hours |
| BR-007 | Annual funding classifications |

### 4.3 Scope Exclusions

Release 1 does not establish actual facility utilization, patient-serving capacity, patient demand, workforce sufficiency, clinical performance, financial sustainability or patient satisfaction.

Persistent cross-year site identity and longitudinal performance analysis remain outside the validated initial scope.

## 5. Business Processes and Grain

### 5.1 BP-001 — Organization Reporting

**Fact Table:** dw.FactHealthCenterAnnual

**Declared Grain:** One record per reporting health center per reporting year.

**Validated Source Business Key:**

BHCMISID + ReportingYear

This process represents annual reporting participation and funding classifications.

Organization reporting records must remain available independently of associated service site records.

### 5.2 BP-002 — Site Operations

**Fact Table:** dw.FactSiteOperations

**Declared Grain:** One record per retained source site business record within a reporting year.

**Source Record Identity:**

RawRecordID

The RawRecordID identifies a retained record within the current raw source table. It does not represent a persistent physical facility identifier.

Site counts must be described as reported site record counts unless a validated facility identity strategy is established.

## 6. Physical Architecture

### 6.1 Database Schema

The dimensional warehouse will be implemented within the dw schema of HealthcareIntelligenceDB.

| Schema | Responsibility |
|---|---|
| raw | Original source records and ingestion metadata |
| stg | Typed, standardized and validated source records |
| audit | Ingestion, transformation and data quality governance |
| dw | Dimensional warehouse and analytical business processes |

### 6.2 Warehouse Table Inventory

| Table | Classification | Expected Initial Rows |
|---|---|---:|
| dw.DimReportingYear | Dimension | 1 |
| dw.DimHealthCenter | Dimension | 1,356 |
| dw.DimServiceSite | Dimension | 16,661 |
| dw.FactHealthCenterAnnual | Annual snapshot fact | 1,356 |
| dw.FactSiteOperations | Reported site snapshot fact | 16,661 |
| Total | | 36,035 |

Expected populations are reconciliation targets based on validated staging data.

## 7. Dimension Specifications

### 7.1 dw.DimReportingYear

**Purpose:** Provide consistent annual reporting context across analytical business processes.

**Grain:** One record per reporting year.

| Column | Proposed SQL Type | Nullable | Description |
|---|---|---|---|
| ReportingYearKey | SMALLINT | No | Primary key; assigned reporting year value |
| ReportingYear | SMALLINT | No | Business reporting year |
| CreatedAtUTC | DATETIME2(0) | No | Warehouse record creation timestamp |

#### Key and Constraint Requirements

- Primary key: ReportingYearKey.
- Unique constraint: ReportingYear.
- Check constraint: ReportingYearKey equals ReportingYear.
- Reporting years must be valid and supported by source data.

The reporting year key is a meaningful assigned key rather than an identity-generated surrogate.

A daily calendar dimension is not required for the current annual reporting grain.

### 7.2 dw.DimHealthCenter

**Purpose:** Preserve descriptive healthcare organization attributes as reported for each reporting year.

**Grain:** One reported health center version per reporting year.

| Column | Proposed SQL Type | Nullable | Description |
|---|---|---|---|
| HealthCenterKey | INT IDENTITY | No | Warehouse surrogate key |
| BHCMISID | Inherit staging | No | Source organization identifier |
| ReportingYear | SMALLINT | No | Organization version year |
| GrantNumber | Inherit staging | Match staging | Reported grant identifier |
| HealthCenterName | Inherit staging | No | Reported organization name |
| HealthCenterStreetAddress | Inherit staging | Match staging | Administrative street address |
| HealthCenterOtherAddress | Inherit staging | Match staging | Additional address information |
| HealthCenterCity | Inherit staging | Match staging | Administrative city |
| HealthCenterState | Inherit staging | Match staging | Administrative state |
| HealthCenterZIPCode | Inherit staging | Match staging | Administrative ZIP code |
| UrbanRuralFlag | Inherit staging | Match staging | Reported urban or rural classification |
| RawRecordID | BIGINT | No | Original raw record identifier |
| StagingRecordID | BIGINT | No | Validated staging record identifier |
| LoadBatchID | UNIQUEIDENTIFIER | No | Source ingestion batch identifier |
| CreatedAtUTC | DATETIME2(0) | No | Warehouse record creation timestamp |

#### Key and Constraint Requirements

- Primary key: HealthCenterKey.
- Unique business version: BHCMISID + ReportingYear.
- Unique lineage identifier: RawRecordID.
- Unique lineage identifier: StagingRecordID.
- Unique alternate key: HealthCenterKey + ReportingYear.
- Required organization identity fields must not be blank.

#### Attribute Placement

GrantNumber is retained as a descriptive attribute of the annual health center version.

It is not treated as the permanent organization identifier.

Funding indicators are excluded from this dimension and retained in FactHealthCenterAnnual in accordance with ADR-011.

Project director names, email addresses, phone numbers and fax information are excluded from the initial dimensional model because they are not required for Release 1 analytical objectives.

These attributes remain available within the governed source preparation layers.

### 7.3 dw.DimServiceSite

**Purpose:** Preserve descriptive attributes associated with each retained reported service site record.

**Grain:** One dimension record per retained source site business record.

| Column | Proposed SQL Type | Nullable | Description |
|---|---|---|---|
| ServiceSiteKey | INT IDENTITY | No | Warehouse surrogate key |
| BHCMISID | Inherit staging | No | Reported parent organization identifier |
| ReportingYear | SMALLINT | No | Source reporting year |
| SiteName | Inherit staging | No | Reported service site name |
| SiteType | Inherit staging | Match staging | Reported site classification |
| SiteStatus | Inherit staging | Match staging | Reported operational status |
| LocationType | Inherit staging | Match staging | Reported location type |
| LocationSetting | Inherit staging | Match staging | Reported location setting |
| OperationalSchedule | Inherit staging | Match staging | Reported operational schedule |
| CalendarSchedule | Inherit staging | Match staging | Reported calendar schedule |
| ServiceAreaPopulation | Inherit staging | Match staging | Reported population classification |
| SiteOperatedBy | Inherit staging | Match staging | Reported operating entity |
| SiteStreetAddress | Inherit staging | Match staging | Physical street address |
| SiteCity | Inherit staging | Match staging | Physical city |
| SiteState | Inherit staging | Match staging | Physical state |
| SiteZIPCode | Inherit staging | Match staging | Physical ZIP code |
| MailingStreetAddress | Inherit staging | Match staging | Mailing street address |
| MailingCity | Inherit staging | Match staging | Mailing city |
| MailingState | Inherit staging | Match staging | Mailing state |
| MailingZIPCode | Inherit staging | Match staging | Mailing ZIP code |
| RawRecordID | BIGINT | No | Original raw record identifier |
| StagingRecordID | BIGINT | No | Validated staging record identifier |
| LoadBatchID | UNIQUEIDENTIFIER | No | Source ingestion batch identifier |
| CreatedAtUTC | DATETIME2(0) | No | Warehouse record creation timestamp |

#### Key and Constraint Requirements

- Primary key: ServiceSiteKey.
- Unique source record identity: RawRecordID.
- Unique lineage identifier: StagingRecordID.
- Unique alternate key: ServiceSiteKey + ReportingYear.
- Required site identity fields must not be blank.

#### Attribute Placement

Site status and operating schedule classifications are descriptive attributes of the reported site version.

Reported weekly operating hours are retained as a numeric fact measure.

MedicaidNumber and MedicaidPharmNumber are excluded from the initial dimensional model because their analytical purpose and identifier behavior have not been established.

Site-level grant and organization name attributes are not duplicated in the dimension for analytical use. Their original values remain available through source lineage.

No persistent facility business key will be generated from site names, addresses or unvalidated identifier combinations.

## 8. Fact Table Specifications

### 8.1 dw.FactHealthCenterAnnual

**Purpose:** Represent annual health center reporting participation and funding classifications.

**Grain:** One reporting health center per reporting year.

| Column | Proposed SQL Type | Nullable | Description |
|---|---|---|---|
| HealthCenterAnnualKey | BIGINT IDENTITY | No | Fact record primary key |
| HealthCenterKey | INT | No | Applicable annual organization version |
| ReportingYearKey | SMALLINT | No | Reporting period key |
| HealthCenterCount | TINYINT | No | Constant value of 1 |
| FundingCHC | BIT | No | Reported CHC funding indicator |
| FundingMSAW | BIT | No | Reported MSAW funding indicator |
| FundingHP | BIT | No | Reported HP funding indicator |
| FundingRPH | BIT | No | Reported RPH funding indicator |
| RawRecordID | BIGINT | No | Original raw record identifier |
| StagingRecordID | BIGINT | No | Validated staging record identifier |
| LoadBatchID | UNIQUEIDENTIFIER | No | Source ingestion batch identifier |
| CreatedAtUTC | DATETIME2(0) | No | Warehouse record creation timestamp |

#### Key and Constraint Requirements

- Primary key: HealthCenterAnnualKey.
- Foreign key: HealthCenterKey + ReportingYearKey to DimHealthCenter.HealthCenterKey + ReportingYear.
- Foreign key: ReportingYearKey to DimReportingYear.
- Unique constraint: HealthCenterKey + ReportingYearKey.
- Unique constraint: RawRecordID.
- Unique constraint: StagingRecordID.
- Check constraint: HealthCenterCount equals 1.
- Funding indicators must contain validated non-null Boolean values.

#### Aggregation Behavior

HealthCenterCount is additive across distinct organization reporting records.

Across multiple reporting years, its sum represents organization-year observations rather than distinct healthcare organizations.

Funding indicators may overlap.

Funding membership counts must be calculated independently and must not be summed to establish the total number of reporting health centers.

SQL Server BIT values require conversion to an appropriate numeric type before SUM aggregation.

### 8.2 dw.FactSiteOperations

**Purpose:** Represent reported site operating characteristics and weekly operating hours.

**Grain:** One retained source site business record within a reporting year.

| Column | Proposed SQL Type | Nullable | Description |
|---|---|---|---|
| SiteOperationsKey | BIGINT IDENTITY | No | Fact record primary key |
| HealthCenterKey | INT | No | Applicable annual organization version |
| ReportingYearKey | SMALLINT | No | Reporting period key |
| ServiceSiteKey | INT | No | Reported service site dimension record |
| SiteRecordCount | TINYINT | No | Constant value of 1 |
| WeeklyOperatingHours | DECIMAL(7,2) | Yes | Reported weekly operating hours |
| OperatingHoursReportedCount | TINYINT | No | Indicator that weekly hours are reported |
| OperatingHoursMissingCount | TINYINT | No | Indicator that weekly hours are missing |
| DataAsof | DATETIMEOFFSET(0) | No | Source data reference timestamp |
| RawRecordID | BIGINT | No | Original raw record identifier |
| StagingRecordID | BIGINT | No | Validated staging record identifier |
| LoadBatchID | UNIQUEIDENTIFIER | No | Source ingestion batch identifier |
| CreatedAtUTC | DATETIME2(0) | No | Warehouse record creation timestamp |

#### Key and Constraint Requirements

- Primary key: SiteOperationsKey.
- Foreign key: HealthCenterKey + ReportingYearKey to DimHealthCenter.HealthCenterKey + ReportingYear.
- Foreign key: ReportingYearKey to DimReportingYear.
- Foreign key: ServiceSiteKey + ReportingYearKey to DimServiceSite.ServiceSiteKey + ReportingYear.
- Unique constraint: ServiceSiteKey.
- Unique constraint: RawRecordID.
- Unique constraint: StagingRecordID.
- Check constraint: SiteRecordCount equals 1.
- Check constraint: WeeklyOperatingHours is NULL or between 0 and 168.
- Operating hours indicators must be either 0 or 1.
- Operating hours indicators must sum to 1.
- Operating hours indicators must agree with the NULL status of WeeklyOperatingHours.

Operating hours indicators may be implemented as deterministic computed columns to prevent inconsistent stored values.

Parent organization identity and source lineage consistency between the site dimension, organization dimension and site fact must be validated during loading and reconciliation.

#### Aggregation Behavior

SiteRecordCount represents retained reported site records.

WeeklyOperatingHours may be aggregated across applicable site records within a reporting year, subject to documented operational status filters.

Aggregated weekly hours represent the sum of reported operating schedules, not actual hours worked, patient-serving capacity or unique facility operating hours.

Missing operating hours must remain NULL.

Weekly operating hours must not be summed across reporting years and presented as a single weekly operating capacity measure.

## 9. Relationships and Referential Integrity

### 9.1 Logical Relationships

| Parent Dimension | Related Fact | Cardinality |
|---|---|---|
| DimReportingYear | FactHealthCenterAnnual | One-to-many |
| DimReportingYear | FactSiteOperations | One-to-many |
| DimHealthCenter | FactHealthCenterAnnual | One-to-zero-or-one per annual version |
| DimHealthCenter | FactSiteOperations | One-to-many |
| DimServiceSite | FactSiteOperations | One-to-one for Release 1 |

The conceptual architecture follows a fact constellation pattern.

Actual cardinalities reflect the declared reporting grains and enforced uniqueness constraints.

### 9.2 Relationship Rules

- Fact tables must not be directly related to one another.
- Shared dimensions provide the common analytical context.
- Organization-level measures must not be replicated across site records.
- All fact dimension keys must resolve to valid dimension records.
- Organization and site versions must belong to the fact reporting year.
- The parent BHCMISID associated with a site must agree with the selected health center dimension version.
- Site dimension and site fact lineage must identify the same retained source record.

### 9.3 Organizations Without Sites

All validated health center records must be retained in DimHealthCenter and FactHealthCenterAnnual.

The four health centers without associated site records must remain available for organization-level reporting.

Their absence from FactSiteOperations must not be treated as evidence of missing warehouse dimension relationships.

### 9.4 Unknown Dimension Members

Unknown dimension members are not required for the initial validated population because all retained site records resolve to valid parent organizations.

Future unmatched records must be handled through an explicitly documented exception or unknown-member policy.

Unmatched records must not be silently discarded or assigned fabricated organization identifiers.

## 10. Historical Tracking Strategy

### 10.1 Health Center Versioning

DimHealthCenter will preserve descriptive attributes by reporting year.

A new reporting year creates a new organization version even when descriptive attributes remain unchanged.

This approach represents annual source reporting snapshots rather than event-driven Slowly Changing Dimension Type 2 history.

Exact attribute change dates must not be inferred from annual reporting data.

BHCMISID provides the candidate cross-year organization identifier, subject to validation when additional reporting years are introduced.

### 10.2 Service Site Versioning

DimServiceSite represents retained reported source records.

ServiceSiteKey is a warehouse surrogate key and does not establish persistent facility identity.

Cross-year site matching remains deferred until a reliable identity strategy is supported by source evidence.

### 10.3 Within-Year Corrections

The initial implementation supports repeat execution against unchanged validated staging records.

Changes to previously loaded records within the same reporting year must be detected and handled through an explicitly approved correction process.

Existing annual versions must not be silently overwritten or duplicated.

Correction processing and source revision history remain future implementation considerations.

## 11. Geography Strategy

Geographic attributes will remain embedded within DimHealthCenter and DimServiceSite for Release 1.

The model distinguishes:

- Organization administrative geography.
- Service site physical geography.
- Service site mailing geography.
- Future reported patient geography.

A conformed geography dimension will be evaluated during Release 2 when patient ZIP code data and potential external geographic enrichment sources are assessed.

ZIP codes must be retained as text to preserve leading zeros and source formatting.

Organization and site geography must not be interpreted as patient residence or validated service area boundaries.

## 12. Measure Specifications

### 12.1 Initial Analytical Measures

| Measure ID | Measure | Definition |
|---|---|---|
| M-001 | Reporting Health Centers | Sum of HealthCenterCount within the applicable reporting period |
| M-002 | Distinct Health Centers | Distinct count of BHCMISID represented by applicable organization facts |
| M-003 | Reported Site Records | Sum of SiteRecordCount |
| M-004 | CHC Funding Centers | Count of applicable organization facts with FundingCHC equal to 1 |
| M-005 | MSAW Funding Centers | Count of applicable organization facts with FundingMSAW equal to 1 |
| M-006 | HP Funding Centers | Count of applicable organization facts with FundingHP equal to 1 |
| M-007 | RPH Funding Centers | Count of applicable organization facts with FundingRPH equal to 1 |
| M-008 | Total Reported Weekly Operating Hours | Sum of non-null WeeklyOperatingHours within an applicable reporting year |
| M-009 | Average Reported Weekly Operating Hours | Average of non-null WeeklyOperatingHours |
| M-010 | Sites With Reported Hours | Sum of OperatingHoursReportedCount |
| M-011 | Sites With Missing Hours | Sum of OperatingHoursMissingCount |
| M-012 | Operating Hours Completeness Rate | Sites With Reported Hours divided by Reported Site Records |
| M-013 | Health Centers Without Reported Sites | Applicable organization reporting records without corresponding site facts |
| M-014 | Average Reported Sites per Health Center | Reported Site Records divided by Reporting Health Centers within a consistent reporting period and organization population |

### 12.2 Business Requirement Traceability

| Measure Group | Supported Requirements | Executive Questions |
|---|---|---|
| M-001 through M-003 | BR-001, BR-002 | EX-001 |
| M-004 through M-007 | BR-007 | EX-006 — funding context only |
| M-008 through M-012 | BR-003 | EX-003 — operating schedule context only |
| M-013 through M-014 | BR-001, BR-002 | EX-001 |

### 12.3 Measure Governance

- Counts must be labeled according to their actual reporting grain.
- Missing values must not be converted to zero without a documented business rule.
- Funding classifications must not be treated as mutually exclusive.
- Averages must use appropriate non-null denominators.
- Ratios must be recalculated from their underlying components.
- Division by zero must return an appropriate undefined or blank result.
- Measures spanning multiple reporting years must distinguish distinct entities from annual observations.
- Measures combining facts must use compatible shared dimensional context.
- Site-only filters must not implicitly redefine the organization reporting population.

Final SQL reporting views and semantic measure implementations will be documented during Phases 5 and 6.

## 13. Source-to-Target Mapping

| Target Table | Primary Source | Mapping Strategy |
|---|---|---|
| DimReportingYear | Both staging tables | Distinct validated reporting years |
| DimHealthCenter | stg.HealthCenterInfo | One annual dimension version per validated organization record |
| DimServiceSite | stg.HealthCenterSiteInfo | One dimension record per retained site record |
| FactHealthCenterAnnual | stg.HealthCenterInfo | Resolve annual organization and reporting year keys; retain funding indicators |
| FactSiteOperations | stg.HealthCenterSiteInfo | Resolve parent organization, site and reporting year keys; retain operating measures |

### 13.1 Organization Key Resolution

Organization dimension keys must be resolved using:

BHCMISID + ReportingYear

### 13.2 Site Key Resolution

Site dimension keys must be resolved using:

RawRecordID

Reporting year, parent organization identity and staging lineage must also agree.

### 13.3 Measure Derivation

| Target Measure | Transformation |
|---|---|
| HealthCenterCount | Constant 1 |
| SiteRecordCount | Constant 1 |
| Funding indicators | Direct validated staging mapping |
| WeeklyOperatingHours | Map from TotalWeeklyHoursOfOperation |
| OperatingHoursReportedCount | 1 when weekly operating hours are not NULL; otherwise 0 |
| OperatingHoursMissingCount | 1 when weekly operating hours are NULL; otherwise 0 |

No additional site deduplication will be performed during dimensional loading.

The dimensional warehouse will consume the validated staging population.

## 14. Lineage and Audit Strategy

Source-derived dimension and fact records will preserve:

- RawRecordID.
- StagingRecordID.
- LoadBatchID.
- Warehouse creation timestamp.

Reporting year context will be preserved directly in dimensions and through ReportingYearKey in facts.

Source filenames, worksheet names and original row numbers remain available through raw record lineage.

The initial design uses lineage identifiers for reconciliation without requiring physical foreign keys from the warehouse to the staging layer.

This avoids unnecessary coupling between warehouse persistence and future staging maintenance.

Lineage validity must instead be verified through explicit load validation and reconciliation queries.

The source ingestion batch identifier must not be interpreted as a separate dimensional execution identifier.

Future dimensional execution auditing may introduce an independent warehouse load identifier.

## 15. Dimensional Load Strategy

### 15.1 Load Dependency Order

1. Create the dw schema.
2. Create dimension tables.
3. Create fact tables and associated constraints.
4. Load DimReportingYear.
5. Load DimHealthCenter.
6. Load DimServiceSite.
7. Load FactHealthCenterAnnual.
8. Load FactSiteOperations.
9. Execute dimensional reconciliation and integrity validation.

### 15.2 Load Requirements

Dimensional loading must:

- Use explicit source and target column mappings.
- Resolve surrogate keys using validated source identifiers.
- Detect missing or ambiguous dimension relationships.
- Prevent duplicate warehouse records.
- Preserve validated source values.
- Detect changes to previously loaded records.
- Avoid destructive table truncation during routine execution.
- Use appropriate transaction and error-handling controls.
- Preserve consistency between dimension and fact populations.

### 15.3 Repeat Execution

Repeated execution against unchanged validated staging data must insert zero additional dimension and fact records.

Existing surrogate keys must remain unchanged.

Unexpected source changes or conflicting target records must be identified and reported rather than silently ignored.

## 16. Indexing Strategy

The initial physical implementation will include:

- Primary key indexes.
- Unique indexes supporting validated business keys.
- Unique indexes supporting source record identity.
- Supporting indexes for composite foreign key relationships where appropriate.

Additional indexes will be evaluated based on actual analytical query patterns and execution plans.

The initial warehouse population does not justify introducing partitioning, columnstore indexes or other advanced physical optimization without demonstrated need.

## 17. Dimensional Validation and Acceptance Criteria

### 17.1 Expected Population Reconciliation

| Validation ID | Validation | Expected Result |
|---|---|---:|
| DW-QA-001 | DimReportingYear records | 1 |
| DW-QA-002 | DimHealthCenter records | 1,356 |
| DW-QA-003 | DimServiceSite records | 16,661 |
| DW-QA-004 | FactHealthCenterAnnual records | 1,356 |
| DW-QA-005 | FactSiteOperations records | 16,661 |
| DW-QA-006 | Duplicate organization versions | 0 |
| DW-QA-007 | Duplicate retained site identities | 0 |
| DW-QA-008 | Duplicate organization facts | 0 |
| DW-QA-009 | Duplicate site facts | 0 |

### 17.2 Referential Integrity and Lineage

| Validation ID | Validation | Expected Result |
|---|---|---:|
| DW-QA-010 | Unresolved organization dimension keys | 0 |
| DW-QA-011 | Unresolved site dimension keys | 0 |
| DW-QA-012 | Unresolved reporting year keys | 0 |
| DW-QA-013 | Organization reporting year mismatches | 0 |
| DW-QA-014 | Site reporting year mismatches | 0 |
| DW-QA-015 | Site parent organization mismatches | 0 |
| DW-QA-016 | Raw or staging lineage mismatches | 0 |
| DW-QA-017 | Validated staging records missing from the warehouse | 0 |
| DW-QA-018 | Excluded duplicate site records present in the warehouse | 0 |
| DW-QA-019 | Health centers without associated site facts | 4 |
| DW-QA-020 | Unexpected warehouse records without corresponding validated staging records | 0 |

### 17.3 Measure Reconciliation

| Validation ID | Validation | Expected Result |
|---|---|---|
| DW-QA-021 | Sum of HealthCenterCount | 1,356 |
| DW-QA-022 | Sum of SiteRecordCount | 16,661 |
| DW-QA-023 | Sites with reported weekly hours | 16,658 |
| DW-QA-024 | Sites with missing weekly hours | 3 |
| DW-QA-025 | Invalid weekly operating hours | 0 |
| DW-QA-026 | Operating hours indicator inconsistencies | 0 |
| DW-QA-027 | Funding indicator mismatches | 0 |
| DW-QA-028 | Weekly operating hours mismatches | 0 |
| DW-QA-029 | Total reported weekly hours | Matches staging |
| DW-QA-030 | Funding classification totals | Match staging |
| DW-QA-031 | Descriptive attribute mismatches | 0 |
| DW-QA-032 | DataAsof mismatches | 0 |

### 17.4 Repeat Execution Validation

| Validation ID | Validation | Expected Result |
|---|---|---:|
| DW-QA-033 | Additional reporting year records | 0 |
| DW-QA-034 | Additional health center dimension records | 0 |
| DW-QA-035 | Additional service site dimension records | 0 |
| DW-QA-036 | Additional organization fact records | 0 |
| DW-QA-037 | Additional site fact records | 0 |
| DW-QA-038 | Existing surrogate key changes | 0 |

Expected results represent acceptance criteria, not completed validation outcomes.

Actual results will be captured following physical implementation.

## 18. Semantic Model Considerations

The future Power BI semantic model will use shared dimensions to filter the organization and site facts.

The following requirements must be addressed during semantic model development:

- Maintain unambiguous dimension-to-fact filter paths.
- Avoid direct fact-to-fact relationships.
- Avoid bidirectional filtering as a substitute for appropriate dimensional design.
- Distinguish organization geography from site geography.
- Preserve health centers without associated sites.
- Define appropriate cross-fact measure behavior.
- Establish a controlled funding classification filtering strategy.

Because annual funding indicators reside in FactHealthCenterAnnual, they will not automatically filter FactSiteOperations.

Cross-domain funding analysis may require governed measure-level filtering, a shared annual classification structure or a future funding bridge.

The appropriate approach will be evaluated before publishing cross-domain funding measures.

## 19. Outstanding Design Considerations

| Reference | Consideration | Status |
|---|---|---|
| STG-005 | Formal flagging of unresolved conflicting site records | Outstanding |
| ARC-005 | Persistent cross-year site identity | Deferred |
| ARC-004 | Historical reporting comparability | Future source integration |
| ADR-012 | Conformed geography dimension | Deferred to Release 2 |
| DW-OPEN-001 | Within-year source correction policy | Outstanding |
| DW-OPEN-002 | Cross-fact funding classification filtering | Future semantic design |
| DW-OPEN-003 | Independent dimensional execution auditing | Future assessment |
| DW-OPEN-004 | Exact source-derived SQL type verification | Required before DDL |
| DW-OPEN-005 | Physical indexing optimization | Pending query workload assessment |

Unresolved site conflicts remain retained in the validated source population.

The dimensional implementation must not introduce undocumented exclusions to resolve these conflicts.

Formal conflict flagging must be addressed or explicitly accepted as an outstanding limitation before Release 1 publication.

## 20. Implementation Deliverables

The following SQL scripts are proposed for dimensional implementation.

| Script | Responsibility |
|---|---|
| 009_CreateDimensionalWarehouseTables.sql | Create the dw schema, dimensions, facts and constraints |
| 010_LoadWarehouseDimensions.sql | Populate reporting year, health center and service site dimensions |
| 011_LoadWarehouseFacts.sql | Populate organization reporting and site operations facts |
| 012_ValidateDimensionalWarehouse.sql | Execute reconciliation, integrity and measure validation |

Script numbering follows the existing SQL development sequence.

The dimensional implementation results will be recorded in a subsequent phase closeout document. 

### 20.1 Physical Schema Verification

On December 12, 2026, staging column metadata was reviewed directly through SQL Server system catalog views.

The review confirmed source-derived data types, declared text lengths, numeric precision, numeric scale, nullability and collation.

The following physical implementation decisions were established:

- Source-derived text columns retain their verified staging lengths and collation.
- Site reporting year is derived from SourceReportingYear.
- Annual funding indicators are required in the warehouse despite nullable staging definitions.
- DataAsof is required in FactSiteOperations despite its nullable staging definition.
- OperatingHoursReportedCount and OperatingHoursMissingCount are implemented as persisted computed columns.
- Composite foreign keys enforce reporting-year consistency between facts and their associated dimension versions.
- Initial supporting indexes are limited to key constraints and selected fact foreign key access patterns.
- Reporting years are constrained to the technical range 1900 through 9999; source-supported reporting years will be validated during loading.

DW-OPEN-004 — Exact source-derived SQL type verification is resolved.

Physical table creation and dimensional data validation remain pending execution and verification of the associated implementation scripts.

## 21. Conclusion

Release 1 establishes a fact constellation architecture consisting of three dimensions and two independent fact tables.

The design preserves annual organization reporting, retained site record identity, source lineage and distinct analytical business process grains.

The warehouse will support healthcare organization and site intelligence while providing reusable foundational dimensions for future healthcare analytical subject areas.

Physical implementation will proceed following verification of source-derived SQL data types and detailed constraint requirements.

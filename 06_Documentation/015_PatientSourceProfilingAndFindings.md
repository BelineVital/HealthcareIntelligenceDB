# Healthcare Intelligence Platform
## Patient Source Profiling and Findings

---

## 1. Document Control

| Attribute | Value |
|---|---|
| Document ID | HIP-DOC-015 |
| Project | Healthcare Intelligence Platform |
| Project Phase | 05B.1 — Patients Domain |
| Document Category | Source Assessment and Data Quality |
| Author | Beline Vital |
| Version | 1.0 |
| Document Date | December 13, 2026 |
| Source Dataset | HRSA Uniform Data System (UDS) |
| Reporting Year | 2025 |
| Source Workbook | H80-2025.xlsx |
| Profiling Script | 004_ProfileUDSPatientData.py |
| Script Revision | 1.1 |
| Profiling Acceptance | PASS — With Documented Limitations |
| Approval Status | Approved |

---

## 2. Purpose

This document establishes the source capability assessment, profiling findings, source interpretation standards and technical profiling acceptance for the Patients domain of the Healthcare Intelligence Platform.

The assessment supports the controlled expansion of the existing dimensional warehouse and analytical reporting architecture into patient population reporting.

Its primary objectives are to:

- Establish the structure and analytical capabilities of the patient source worksheets.
- Validate organization identifiers and reporting population coverage.
- Assess numeric data integrity and source reporting conventions.
- Evaluate patient population and category reconciliation.
- Establish authoritative patient population reporting.
- Preserve source disclosure restrictions and patient privacy.
- Document accepted source limitations.
- Establish requirements for subsequent ingestion, transformation, dimensional modeling and reporting.

The source suppression standards established in this document apply across all subsequent UDS analytical domains.

---

## 3. Scope

### 3.1 Included

The source profiling assessment includes:

- Table3A — Patients by age and sex.
- Table3B — Patient demographic characteristics.
- Table4 — Selected patient characteristics.
- HealthCenterInfo organization reference reconciliation.
- Supplemental patient population worksheet coverage assessment.
- Source reporting token interpretation.
- Numeric value profiling.
- Organization identifier validation.
- Cross-worksheet patient population reconciliation.
- Detailed category and subtotal reconciliation.
- Suppression-aware exception classification.
- Authoritative patient population measure validation.
- Profiling regression validation.

### 3.2 Excluded

The following activities remain outside the scope of this document:

- Physical raw table implementation.
- Patient data ingestion into SQL Server.
- Staging and transformation implementation.
- Physical dimensional warehouse expansion.
- Final business metric dictionary development.
- Analytical reporting view implementation.
- Power BI semantic model development.
- Supplemental population worksheet ingestion.
- External data integration.
- Historical population trend analysis.

Acceptance of source profiling does not establish technical acceptance of the completed Patients analytical domain.

---

## 4. Architectural Dependencies

The Patients domain extends the existing Healthcare Intelligence Platform architecture.

The following documents establish its architectural foundation:

| Document | Architectural Dependency |
|---|---|
| 009_BusinessRequirements.md | Healthcare intelligence business requirements |
| 010_SourceCapabilityAssessment.md | Initial UDS source capability assessment |
| 011_DimensionalModelDesign.md | Dimensional warehouse architecture |
| 012_DimensionalImplementationAndValidation.md | Existing warehouse implementation and validation |
| 013_AnalyticalReportingLayerDesign.md | Reporting contracts, metrics and aggregation standards |
| 014_AnalyticalReportingImplementationAndValidation.md | Foundational reporting implementation and acceptance |

The existing raw, staging, dimensional warehouse and reporting layers remain the approved architectural structure.

The Patients domain will reuse the existing conformed organization and reporting-year dimensions where supported by the source reporting grain.

---

## 5. Source Dataset Identification

### 5.1 Source Release Information

The workbook Coversheet establishes the following source metadata.

| Attribute | Source Value |
|---|---|
| DataDumpType | 330 UDS |
| ReportingYear | 2025 |
| TotalNumberOfHealthCenters | 1,356 |
| DateOfLastReportRefresh | 05/07/2026 12:00 AM EST |

The Coversheet also identifies the source reporting conventions for unavailable and suppressed values.

The workbook remains the sole approved data source for Version 1.0 of the Healthcare Intelligence Platform.

### 5.2 Source Evidence

The assessment uses the following source artifacts:

- H80-2025.xlsx
- H80-2025_WorksheetInventory.csv
- H80-2025_ColumnInventory.csv
- H80-2025_HeaderConfiguration.csv
- Original patient profiling outputs.
- Suppression-aware patient profiling outputs.
- Workbook Coversheet reporting conventions.

The source workbook was accessed through read-only profiling operations.

No database or source workbook modifications were performed during profiling.

---

## 6. Source Worksheet Structure

### 6.1 Primary Worksheet Inventory

| Worksheet | Data Records | Source Columns | Header Rows | Profiled Data Fields |
|---|---:|---:|---:|---:|
| Table3A | 1,356 | 80 | 2 | 78 |
| Table3B | 1,356 | 157 | 2 | 155 |
| Table4 | 1,356 | 60 | 2 | 58 |
| **Total** | **4,068** | **297** | | **291** |

The combined record count represents source worksheet records, not distinct reporting organizations or patients.

Each primary worksheet contains 1,356 annual organization records.

### 6.2 Header Configuration

All three primary patient worksheets use a two-row header structure.

| Excel Row | Purpose |
|---|---|
| Row 1 | Original UDS field codes |
| Row 2 | Business field descriptions |
| Row 3 onward | Source data records |

The original UDS field codes provide machine-readable source identifiers.

The business descriptions provide semantic context for source-to-target mappings and analytical metric definitions.

Both header components must be preserved in the source metadata inventory.

### 6.3 Source Identifiers

The primary patient worksheets contain two common organization identifiers:

- BHCMISID
- GrantNumber

BHCMISID provides the primary organization integration identifier within the reporting-year context.

GrantNumber provides a supporting organization reconciliation attribute.

Organization identifiers must remain text-based to preserve leading zeros and alphanumeric identifiers.

### 6.4 Source Reporting Grain

The validated primary worksheet grain is one source record per reporting organization for the 2025 reporting year.

The worksheets contain aggregated organization-level patient information.

They do not contain individual patient records or site-level patient assignments.

Organization-level patient counts must not be allocated to individual service sites without supporting source data.

---

## 7. Source Analytical Capabilities

### 7.1 Table3A — Patients by Age and Sex

Table3A provides patient population counts across reported age and sex categories.

The worksheet contains:

- 38 age categories.
- Two reported sex categories.
- 76 detailed age and sex count fields.
- Two reported population total fields.

The source age granularity supports detailed age distribution reporting and subsequent analytical age groupings.

Original age categories should be retained during dimensional modeling.

Broader analytical age groups may be introduced through documented reporting mappings.

### 7.2 Table3B — Patient Demographic Characteristics

Table3B provides demographic reporting across race, ethnicity and language-related characteristics.

Available analytical capabilities include:

- Reported race categories.
- Detailed racial subgroup categories.
- Reported ethnicity categories.
- Detailed Hispanic origin categories.
- Race and ethnicity subtotals.
- Unknown or unreported demographic classifications.
- Limited English proficiency.
- Overall reported patient population.

The worksheet includes nested categories and reported subtotals.

Detailed categories and their corresponding totals must not be aggregated together without explicit hierarchy and aggregation controls.

### 7.3 Table4 — Selected Patient Characteristics

Table4 provides selected patient characteristics relevant to healthcare access and resource planning.

| Analytical Subject | Source Capability |
|---|---|
| Economic vulnerability | Reported income and poverty-level classifications |
| Insurance coverage | Uninsured, public and private insurance categories |
| Age-specific coverage | Patients ages 0–17 and ages 18 and older |
| Dual eligibility | Medicare and Medicaid dual eligibility |
| Payment arrangements | Capitated and fee-for-service member months |
| Agricultural populations | Migratory and seasonal agricultural workers and family members |
| Housing vulnerability | Homeless population and associated classifications |
| School-based services | Patients receiving school-based services |
| Veterans | Reported veteran patients |
| Public housing | Reported residents of public housing |

Table4 contains multiple measure types, including patient counts, member months and descriptive information.

These measure types must remain semantically distinct.

Dual eligibility is included within the reported Medicare category and must not be added independently when calculating mutually exclusive insurance population totals.

### 7.4 Business Capability Boundaries

The source supports analysis of reported patient population characteristics.

It does not independently establish:

- Individual patient identities.
- Patient-level clinical histories.
- Unique patients across multiple reporting organizations.
- Unmet community healthcare demand.
- Patient travel patterns.
- Site-level patient distribution.
- Causal relationships between population characteristics and clinical outcomes.

The Patients domain must preserve these analytical boundaries.

---

## 8. Approved Source and Architecture Decisions

The following decisions were approved during the Patients source assessment.

| Decision | Approved Requirement |
|---|---|
| Primary source scope | Use Tables 3A, 3B and 4 as the primary Patients sources |
| Source preservation | Preserve original UDS field codes and source values |
| Aggregation integrity | Separate detail categories from reported totals |
| Conformed dimensions | Reuse existing organization and reporting-year dimensions |
| Supplemental populations | Defer supplemental ingestion following coverage assessment |
| Profiling method | Perform read-only full source profiling |
| Source interpretation | Adopt official Coversheet definitions across all UDS domains |
| Typed values | Separate typed numeric values from source reporting status |
| Privacy governance | Adopt suppression rules SUP-001 through SUP-008 |
| Authoritative population | Use Table3A reported population totals |
| Reconciliation framework | Classify reasons for non-evaluable reconciliations |
| Script management | Revise the existing profiling script rather than introducing a separate script |

These decisions establish requirements for subsequent Patients domain design.

Physical fact table structures and final metric definitions remain subject to the next implementation activities.

---

## 9. Profiling Implementation

### 9.1 Script Inventory

| Attribute | Value |
|---|---|
| Script | 004_ProfileUDSPatientData.py |
| Location | 03_Python |
| Initial Revision | 1.0 |
| Accepted Revision | 1.1 |
| Execution Environment | Python 3.13.3 |
| Execution Interface | VS Code integrated PowerShell terminal |
| Database Connection Required | No |
| Source Workbook Modification | None |

The profiling script reads the existing source workbook and generates CSV-based profiling evidence.

The script does not populate SQL Server tables.

### 9.2 Profiling Objectives

| Profile ID | Validation Objective |
|---|---|
| PAT-PROF-001 | Worksheet dimensions and header structure |
| PAT-PROF-002 | Missing and duplicate organization identifiers |
| PAT-PROF-003 | Organization coverage and grant consistency |
| PAT-PROF-004 | Nonnumeric source values and reporting tokens |
| PAT-PROF-005 | Numeric ranges and count integrity |
| PAT-PROF-006 | Age and sex population reconciliation |
| PAT-PROF-007 | Cross-worksheet patient population reconciliation |
| PAT-PROF-008 | Subtotal and category relationship reconciliation |
| PAT-PROF-009 | Supplemental population worksheet coverage |
| PAT-PROF-010 | Authoritative patient population availability |

PAT-PROF-010 was introduced during the suppression-aware script revision.

### 9.3 Profiling Output Inventory

| Output File | Purpose |
|---|---|
| PAT_Profile_Summary.csv | Consolidated profiling results |
| PAT_Profile_Exceptions.csv | Record-level reconciliation exceptions |
| PAT_Profile_FieldProfile.csv | Field-level numeric and reporting status profiles |
| PAT_Profile_SourceTokens.csv | Source token occurrence and classification inventory |
| PAT_Profile_SupplementalCoverage.csv | Supplemental organization coverage |
| PAT_Profile_Headers.csv | Original field codes and business descriptions |

### 9.4 Evidence Preservation

Original profiling outputs are retained in:

`06_Documentation/DataQuality/Patients/`

Revised suppression-aware profiling outputs are retained in:

`06_Documentation/DataQuality/Patients/SuppressionAware/`

The separate output directories preserve the initial and revised profiling evidence without requiring separate permanent profiling scripts.

Subsequent executions of the revised script may replace files within the SuppressionAware directory.

---

## 10. Structural and Organization Integrity

### 10.1 Primary Worksheet Validation

| Validation | Table3A | Table3B | Table4 |
|---|---:|---:|---:|
| Expected source columns | 80 | 157 | 60 |
| Actual source columns | 80 | 157 | 60 |
| Data records | 1,356 | 1,356 | 1,356 |
| Missing identifier records | 0 | 0 | 0 |
| Duplicate BHCMISID records | 0 | 0 | 0 |
| Missing reference organizations | 0 | 0 | 0 |
| Unexpected organizations | 0 | 0 | 0 |
| Grant number mismatches | 0 | 0 | 0 |

### 10.2 Organization Reference Coverage

All three primary patient worksheets reconcile to the 1,356 organizations represented in HealthCenterInfo.

No organization identifier or grant number inconsistencies were identified within the tested source coverage.

These findings support reuse of the existing organization and reporting-year dimensions.

Physical warehouse key resolution must still be independently validated during dimensional implementation.

### 10.3 Structural Acceptance

| Validation Area | Result |
|---|---|
| Worksheet structure | PASS |
| Header configuration | PASS |
| Organization identifier integrity | PASS |
| Organization population coverage | PASS |
| Grant number consistency | PASS |

---

## 11. Numeric Source Integrity

### 11.1 Field Profiling Results

| Worksheet | Profiled Fields | Numeric Values | Nonnumeric Values | Total Profiled Cells |
|---|---:|---:|---:|---:|
| Table3A | 78 | 96,965 | 8,803 | 105,768 |
| Table3B | 155 | 131,848 | 78,332 | 210,180 |
| Table4 | 58 | 56,257 | 22,391 | 78,648 |
| **Total** | **291** | **285,070** | **109,526** | **394,596** |

The profiling inventory excludes the two organization identifier columns from each primary worksheet.

### 11.2 Numeric Integrity Findings

| Validation | Observed Count |
|---|---:|
| Numeric source values | 285,070 |
| Explicitly reported zeros | 94,762 |
| Negative numeric values | 0 |
| Fractional numeric values | 0 |

All observed numeric values are nonnegative whole numbers.

These findings support integer-based storage for observed patient counts and member-month measures, subject to field-specific range assessment and physical data type selection.

Numeric integrity does not establish the completeness of all reported patient categories.

### 11.3 Nonnumeric Source Values

Nonnumeric source values include:

- Unentered values.
- Privacy-suppressed patient counts.
- Legitimate descriptive information.

Nonnumeric values must not automatically be classified as invalid source records.

Their interpretation is governed by the source reporting conventions established in Section 12.

---

## 12. Official Source Reporting Conventions

### 12.1 Source Definition Authority

The workbook Coversheet, rows 4 through 6, provides the authoritative definitions for source reporting tokens.

| Source Token | Official Source Definition |
|---|---|
| `-` | No data entry by health center |
| `--` | Suppressed patient counts between 1–15 to protect patient privacy |
| `---` | Suppressed health center confidential data |

These definitions originate from the source workbook rather than inferred transformation rules.

### 12.2 Interpretation Principles

An explicitly reported zero represents a reported numeric value.

A single hyphen represents a value that was not entered by the reporting health center.

A double hyphen represents intentional patient privacy suppression.

A triple hyphen represents intentional suppression of confidential health center information.

These conditions are not interchangeable.

Intentional suppression must not be classified as an ordinary data entry failure.

The source does not establish that every unentered value is applicable or required. Applicability must be evaluated using the relevant field definitions and reporting requirements.

---

## 13. Platform-Wide Source Value Standard

### 13.1 Approved Value Status Classification

| Original Source Value | Typed Numeric Value | ValueStatus |
|---|---:|---|
| Valid numeric value | Original numeric value | REPORTED |
| Explicit numeric zero | 0 | REPORTED |
| `-` | NULL | NOT_ENTERED |
| `--` | NULL | PATIENT_SUPPRESSED |
| `---` | NULL | CONFIDENTIAL_SUPPRESSED |
| Blank | NULL | BLANK |
| Unexpected text in a numeric field | NULL | INVALID |
| Legitimate descriptive information | Not applicable | DESCRIPTIVE |

Descriptive fields must be handled according to their expected data types and business definitions.

The typed numeric value and source reporting status represent separate attributes.

A NULL numeric value alone is insufficient to distinguish unentered, suppressed, blank and invalid source conditions.

### 13.2 Architectural Application

| Architectural Layer | Required Treatment |
|---|---|
| Raw | Preserve original source values and field codes |
| Staging | Apply typed conversion and explicit reporting status classification |
| Dimensional warehouse | Preserve typed measures, reporting status and source lineage |
| Reporting | Apply governed aggregation and disclosure-aware business rules |
| Power BI semantic model | Preserve reporting status and prevent misleading calculated measures |
| Dashboard and exports | Communicate unavailable or suppressed values without reconstructing protected information |

### 13.3 Platform Applicability

The source value standard applies to:

- Patients.
- Workforce.
- Services.
- Clinical quality.
- Finance.
- Integrated executive reporting.

The standard also informs interpretation of previously implemented source transformations.

Existing foundational transformations should be reviewed for consistency when affected fields are identified. This requirement does not automatically reopen the accepted Phase 05A implementation.

---

## 14. Suppression Governance Standards

### 14.1 Approved Governance Rules

| Rule ID | Requirement |
|---|---|
| SUP-001 | Preserve all original source suppression tokens. |
| SUP-002 | Never convert suppressed values to zero. |
| SUP-003 | Distinguish missing or unentered data from intentional suppression. |
| SUP-004 | Never reconstruct suppressed values through subtraction or other calculations. |
| SUP-005 | Never present partial numeric aggregates as complete population totals. |
| SUP-006 | Use directly reported totals where appropriate. |
| SUP-007 | Preserve suppression protections in calculated metrics, filters, drilldowns and exports. |
| SUP-008 | Distinguish source disclosure completeness from data quality. |

These rules are approved project governance requirements informed by the official source reporting conventions.

They are not presented as an independently published HRSA governance framework.

### 14.2 Aggregation Requirements

Standard SQL aggregation functions may exclude NULL values.

Consequently, summing disclosed numeric values does not necessarily produce a complete population total.

Reporting calculations must establish whether the required source components are available before presenting an aggregate as complete.

Where a directly reported total is available, its use must follow the approved business metric definition and disclosure requirements.

Partial aggregates, if permitted by the applicable reporting contract, must be explicitly identified as partial.

### 14.3 Disclosure Protection

The platform must not derive or expose intentionally suppressed values.

Disclosure protection requirements apply to:

- Calculated measures.
- Category subtotals.
- Complementary population calculations.
- Cross-domain calculations.
- Interactive filtering.
- Drilldown and drillthrough.
- Exported reporting data.

Preserving NULL values and source status indicators is necessary but does not independently establish complete disclosure protection.

Downstream implementation must evaluate whether combinations of otherwise disclosed values could reveal suppressed information.

### 14.4 Governance Validation Boundary

The profiling implementation establishes source token interpretation and conservative exception reporting.

Full enforcement of SUP-001 through SUP-008 remains subject to implementation and validation across subsequent architectural layers.

---

## 15. Source Value Classification Results

### 15.1 Classification by Worksheet

| ValueStatus | Table3A | Table3B | Table4 | Total |
|---|---:|---:|---:|---:|
| REPORTED | 96,965 | 131,848 | 56,257 | 285,070 |
| NOT_ENTERED | 177 | 32,008 | 19,724 | 51,909 |
| PATIENT_SUPPRESSED | 8,626 | 46,324 | 2,562 | 57,512 |
| CONFIDENTIAL_SUPPRESSED | 0 | 0 | 0 | 0 |
| BLANK | 0 | 0 | 0 | 0 |
| INVALID | 0 | 0 | 0 | 0 |
| DESCRIPTIVE | 0 | 0 | 105 | 105 |
| **Total** | **105,768** | **210,180** | **78,648** | **394,596** |

### 15.2 Source Disclosure Findings

| Classification | Source Cells | Percentage of Profiled Cells |
|---|---:|---:|
| Reported numeric | 285,070 | 72.24% |
| Not entered | 51,909 | 13.15% |
| Patient privacy suppressed | 57,512 | 14.57% |
| Descriptive | 105 | 0.03% |

Percentages are rounded independently.

The source contains 109,421 single- and double-hyphen occurrences.

These represent systematic source reporting conditions rather than isolated numeric conversion errors.

### 15.3 Confidential Suppression

No confidential suppression tokens were observed in the three primary patient worksheets.

Support for confidential suppression remains part of the approved platform-wide source value standard.

Its behavior must be validated against subsequent domains where such values are present.

### 15.4 Classification Acceptance

All profiled source values were classified using the revised source value framework.

No invalid numeric-field values or unexplained source token classifications were identified in the accepted profiling outputs.

---

## 16. Reconciliation Framework

### 16.1 Reconciliation Objectives

The reconciliation framework evaluates:

- Age and sex detail counts against reported totals.
- Cross-worksheet patient population consistency.
- Selected category and subtotal relationships.
- Insurance population relationships.
- Availability of authoritative population totals.

Reconciliation mappings are derived from the original source field codes and business descriptions.

### 16.2 Initial Reconciliation Classification

The initial profiling script classified reconciliation instances as:

- MATCHED
- MISMATCHED
- NOT_EVALUABLE

A reconciliation instance was not evaluable when required source components could not be interpreted as numeric values.

The initial classification intentionally avoided substituting unavailable values with zero.

### 16.3 Revised Reconciliation Classification

| Result | Interpretation |
|---|---|
| MATCHED | Required numeric values are available and reconcile |
| MISMATCHED | Required numeric values are available but do not reconcile |
| NOT_EVALUABLE_NOT_ENTERED | Required source values were not entered |
| NOT_EVALUABLE_PATIENT_SUPPRESSED | Required patient counts were intentionally suppressed |
| NOT_EVALUABLE_CONFIDENTIAL | Required confidential values were intentionally suppressed |
| NOT_EVALUABLE_MIXED | Multiple unavailable value conditions are present |
| NOT_EVALUABLE_OTHER | Other unresolved source conditions prevent evaluation |

The revised framework preserves the original numerical reconciliation outcome while identifying the reason for unavailable comparisons.

### 16.4 Reconciliation Instance Definition

A reconciliation instance represents an individual comparison performed for a source organization and a defined validation relationship.

Multiple reconciliation instances may exist for the same organization.

The total reconciliation instance count must not be interpreted as a count of distinct organizations, patients or defective source records.

---

## 17. Reconciliation Results

### 17.1 Overall Reconciliation Inventory

| Profiling Area | Matched | Mismatched | Not Evaluable | Total |
|---|---:|---:|---:|---:|
| Age and sex detail | 1,663 | 0 | 1,049 | 2,712 |
| Cross-worksheet population totals | 1,346 | 0 | 10 | 1,356 |
| Category and subtotal relationships | 43,809 | 0 | 61,959 | 105,768 |
| **Total** | **46,818** | **0** | **63,018** | **109,836** |

No numerical mismatches were detected among the evaluable reconciliation instances.

### 17.2 Reconciliation Coverage

| Validation Indicator | Result |
|---|---:|
| Total reconciliation instances | 109,836 |
| Evaluable reconciliation instances | 46,818 |
| Non-evaluable reconciliation instances | 63,018 |
| Numerical reconciliation pass rate among evaluable instances | 100.00% |
| Numerical reconciliation coverage | 42.63% |
| Non-evaluable reconciliation proportion | 57.37% |
| Detected numerical mismatches | 0 |

The numerical reconciliation pass rate applies only to evaluable comparisons.

It does not establish successful numerical reconciliation of unavailable or intentionally suppressed values.

### 17.3 Non-Evaluable Classification Results

| Classification | Age and Sex | Cross-Worksheet | Category Subtotals | Total |
|---|---:|---:|---:|---:|
| Not entered | 0 | 4 | 15,920 | 15,924 |
| Patient suppressed | 1,029 | 6 | 38,259 | 39,294 |
| Mixed unavailable conditions | 20 | 0 | 7,780 | 7,800 |
| Confidential suppressed | 0 | 0 | 0 | 0 |
| Other | 0 | 0 | 0 | 0 |
| **Total** | **1,049** | **10** | **61,959** | **63,018** |

All non-evaluable reconciliation instances were assigned an identified source availability classification.

### 17.4 Exception Classification Coverage

| Indicator | Result |
|---|---:|
| Non-evaluable reconciliation instances | 63,018 |
| Classified non-evaluable instances | 63,018 |
| Unexplained non-evaluable instances | 0 |
| Exception classification coverage | 100.00% |

Classification resolves the reason for unavailable comparisons.

It does not recover unavailable values or establish numerical agreement for those comparisons.

---

## 18. Cross-Worksheet Patient Population Reconciliation

### 18.1 Population Reconciliation Results

| Validation | Organizations |
|---|---:|
| Organizations evaluated | 1,356 |
| Fully reconciled cross-worksheet population totals | 1,346 |
| Confirmed numerical population mismatches | 0 |
| Non-evaluable insurance population comparisons | 10 |

Full cross-worksheet population reconciliation coverage is 99.26%.

The ten non-evaluable comparisons relate to insurance population availability.

Previously evaluated age and sex, race and ethnicity, and income population totals agreed for these organizations.

### 18.2 Insurance Population Exceptions

| Exception Classification | Organizations |
|---|---:|
| Patient privacy suppression | 6 |
| No data entry | 4 |
| Mixed conditions | 0 |
| Other unexplained conditions | 0 |
| **Total** | **10** |

These organizations remain valid reporting organizations.

Their overall patient population measures remain available even where their complete insurance population distributions cannot be numerically reconciled.

### 18.3 Reporting Implications

Insurance-related metrics must distinguish:

- Availability of the overall reported patient population.
- Availability of the relevant insurance category.
- Completeness of the insurance population distribution.
- Applicable metric denominator requirements.

A complete overall patient population measure does not establish that every component of the insurance distribution is available.

---

## 19. Authoritative Patient Population Measure

### 19.1 Approved Source

Table3A is the approved authoritative source for the annual reported patient population measure.

The measure is derived from two directly reported population total fields.

| Source Field | Business Description |
|---|---|
| T3a_L39_Ca | Total male patients |
| T3a_L39_Cb | Total female patients |

### 19.2 Approved Calculation

TotalReportedPatients = T3a_L39_Ca + T3a_L39_Cb

Both required source values must be available before the measure is calculated.

Unavailable values must not be replaced with zero.

### 19.3 Availability Validation

| Validation Indicator | Result |
|---|---:|
| Reporting organizations | 1,356 |
| Organizations with available authoritative population totals | 1,356 |
| Organizations with unavailable authoritative population totals | 0 |
| Authoritative population availability | 100.00% |

PAT-PROF-010 confirms complete availability of the approved authoritative population measure for the tested 2025 dataset.

### 19.4 Reconciliation Role

Other reported patient population totals remain supporting reconciliation measures.

They must not be added to the authoritative Table3A population total.

### 19.5 Cross-Domain Application

The authoritative population measure may support subsequent metrics such as:

- Patient population distribution percentages.
- Patients per provider FTE.
- Visits per reported patient.
- Cost per reported patient.
- Revenue per reported patient.

Each cross-domain metric requires independent validation of its numerator, denominator, reporting grain and business definition.

The authoritative population measure is not automatically the correct denominator for every clinical quality or population-specific measure.

### 19.6 Population Interpretation

Organization-level patient counts may be aggregated across organizations when the metric is explicitly defined as reported organization patient counts.

Such aggregation does not establish the number of distinct individuals served across the entire health center network.

Patients receiving services from multiple reporting organizations may be represented more than once.

---

## 20. Supplemental Population Assessment

### 20.1 Supplemental Worksheet Inventory

| Supplemental Population | Table3A Records | Table3B Records | Table4 Records |
|---|---:|---:|---:|
| Homeless Population — HP | 251 | 251 | 251 |
| Migratory and Seasonal Agricultural Workers — MSAW | 165 | 165 | 165 |
| Residents of Public Housing — RPH | 104 | 104 | 104 |
| **Total** | **520** | **520** | **520** |

The nine supplemental worksheets contain 1,560 combined source records.

These records represent supplemental worksheet occurrences rather than 1,560 distinct organizations.

### 20.2 Coverage Validation

| Validation | Result |
|---|---:|
| Supplemental worksheets assessed | 9 |
| Supplemental source records | 1,560 |
| Missing identifier records | 0 |
| Duplicate organization identifiers within worksheets | 0 |
| Organizations outside corresponding primary worksheets | 0 |

All supplemental organization identifiers are represented in their corresponding primary reporting populations.

### 20.3 Funding Classification Comparison

| Classification | Foundational Funded Organizations | Supplemental Reporting Organizations per Worksheet | Count Difference |
|---|---:|---:|---:|
| HP | 298 | 251 | 47 |
| MSAW | 174 | 165 | 9 |
| RPH | 106 | 104 | 2 |

The differences represent aggregate count comparisons.

They do not establish identifier-level discrepancies between funded and supplemental reporting populations.

The relationship between funding eligibility and supplemental reporting coverage requires separate assessment if supplemental ingestion is pursued.

### 20.4 Approved Scope Decision

Supplemental population worksheet ingestion remains deferred.

The primary patient worksheets will serve as the initial Patients domain source.

Supplemental populations must not be appended to the primary reporting population without documented population definitions, overlap analysis and aggregation controls.

---

## 21. Profiling Revision and Regression Validation

### 21.1 Revision Objective

The initial profiling execution identified substantial non-evaluable reconciliation coverage.

The workbook Coversheet subsequently established the official reporting token definitions.

Script 004 was revised to:

- Apply explicit source value classifications.
- Recognize all three official reporting tokens.
- Distinguish non-evaluable reconciliation reasons.
- Preserve original numerical reconciliation behavior.
- Validate authoritative patient population availability.
- Withhold comparison values from non-evaluable exception records.
- Preserve original profiling evidence.

### 21.2 Controlled Classification Testing

Predeployment testing included:

| Test Condition | Result |
|---|---|
| Reported numeric and zero handling | PASS |
| No-data-entry classification | PASS |
| Patient suppression classification | PASS |
| Confidential suppression classification | PASS |
| Mixed unavailable conditions | PASS |
| Blank value classification | PASS |
| Unexpected text classification | PASS |

Python syntax validation was also completed before revised local execution.

Controlled testing does not replace full source workbook execution.

### 21.3 Regression Results

| Validation Measure | Original | Revised | Result |
|---|---:|---:|---|
| Primary source records | 4,068 | 4,068 | PASS |
| Profiled fields | 291 | 291 | PASS |
| Numeric values | 285,070 | 285,070 | PASS |
| Nonnumeric values | 109,526 | 109,526 | PASS |
| Matched reconciliations | 46,818 | 46,818 | PASS |
| Numerical mismatches | 0 | 0 | PASS |
| Non-evaluable reconciliations | 63,018 | 63,018 | PASS |
| Total reconciliation instances | 109,836 | 109,836 | PASS |
| Supplemental source records | 1,560 | 1,560 | PASS |

All nine baseline comparisons passed.

The revision preserved the established aggregate profiling outcomes while improving the interpretation of unavailable values.

### 21.4 Exception Output Protection

The revised exception output was assessed for unintended exposure of comparison values.

| Exception Output Field | Populated Records |
|---|---:|
| Calculated | 0 |
| Reported | 0 |
| AgeSexTotal | 0 |
| RaceEthnicityTotal | 0 |
| IncomeTotal | 0 |
| InsuranceTotal | 0 |

The revised exception inventory contains 63,018 non-evaluable reconciliation records.

Comparison value fields remain empty throughout the revised exception inventory.

Organization identifiers, reconciliation references and exception classifications remain available for technical investigation.

This establishes conservative exception output handling within the tested profiling scope.

It does not independently certify downstream disclosure protection.

---

## 22. Implementation and Execution Incidents

### 22.1 Initial Script Indentation Error

| Attribute | Finding |
|---|---|
| Incident Category | Python script execution |
| Affected Script | 004_ProfileUDSPatientData.py |
| Error | IndentationError: unexpected indent |
| Error Location | Line 1 |
| Impact | Initial profiling execution interrupted |
| Resolution | Replaced the local script with a syntax-validated copy |
| Final Status | Resolved |

The initial local script began with an unexpected indented statement.

The observed behavior was consistent with an incomplete or incorrectly transferred script.

The precise cause of the local file condition was not independently established.

The Python environment, virtual environment, working directory and script location were confirmed to be correct.

The replacement script executed successfully.

No database or source workbook modifications occurred during the failed execution.

### 22.2 Source Token Interpretation

| Attribute | Finding |
|---|---|
| Incident Category | Source semantic interpretation |
| Affected Scope | Primary patient worksheets |
| Initial Finding | Single- and double-hyphen source values |
| Additional Finding | Official triple-hyphen confidential suppression convention |
| Resolution | Reviewed workbook Coversheet and revised source classification logic |
| Final Status | Resolved |

The initial script conservatively classified unavailable numerical comparisons without assigning unsupported meanings to the source tokens.

Official source definitions were subsequently established through the workbook Coversheet.

The profiling script was revised and successfully reexecuted.

### 22.3 Reconciliation Coverage Classification

| Attribute | Finding |
|---|---|
| Incident Category | Profiling classification completeness |
| Affected Reconciliation Instances | 63,018 |
| Initial Classification | NOT_EVALUABLE |
| Resolution | Introduced explicit source availability classifications |
| Classification Coverage | 100.00% |
| Final Status | Classified; source limitation accepted |

The revised classifications explain the reasons numerical reconciliation could not be performed.

Unavailable source values remain unavailable.

### 22.4 Operational Lessons

The following practices should be carried forward into subsequent domain implementations:

- Validate downloaded or transferred scripts before execution.
- Confirm source reporting conventions before numeric transformation.
- Preserve original source tokens.
- Distinguish source disclosure restrictions from data defects.
- Preserve initial and revised validation evidence.
- Perform regression validation following profiling logic changes.
- Distinguish reconciliation coverage from reconciliation pass rate.
- Avoid premature physical modeling before source profiling.

---

## 23. Patient Source Findings Register

| Finding ID | Finding | Final Status |
|---|---|---|
| PAT-DQ-001 | Primary worksheet structure and dimensions | Validated |
| PAT-DQ-002 | Organization identifier integrity | Validated |
| PAT-DQ-003 | Organization and grant coverage | Validated |
| PAT-DQ-004 | Numeric count integrity | Validated |
| PAT-DQ-005 | Source reporting token interpretation | Resolved |
| PAT-DQ-006 | Detailed reconciliation coverage | Classified; limitation accepted |
| PAT-DQ-007 | Ten non-evaluable insurance population comparisons | Classified; limitation accepted |
| PAT-DQ-008 | Supplemental reporting coverage differences | Deferred |
| PAT-DQ-009 | Authoritative patient population measure | Approved and validated |

No unexplained source reporting token or reconciliation exception classifications remain within the accepted primary profiling scope.

Deferred findings remain subject to future assessment if the relevant analytical scope is expanded.

---

## 24. Accepted Source and Profiling Limitations

| Limitation | Analytical or Implementation Implication |
|---|---|
| Single reporting year | Historical population trends cannot be established |
| Organization-level reporting grain | Patient measures cannot be attributed to individual sites |
| Aggregated patient counts | Individual patient analysis is not supported |
| Potential cross-organization patient overlap | Network-wide distinct patient counts cannot be established |
| 51,909 unentered source cells | Some required analytical components may be unavailable |
| 57,512 patient-suppressed source cells | Protected counts must remain undisclosed |
| 42.63% numerical reconciliation coverage | Numerical agreement cannot be established for every tested relationship |
| Ten unavailable insurance comparisons | Complete insurance population reconciliation is not possible for all organizations |
| Nested demographic categories | Uncontrolled aggregation may duplicate patient counts |
| Mixed measure types | Patient counts and member months must remain distinct |
| Supplemental population overlap | Supplemental counts must not be appended without separate analysis |
| Funding and supplemental coverage differences | Identifier-level relationships remain unverified |
| No confidential suppression observed | Actual confidential-token behavior remains to be assessed in applicable domains |
| Profiling-only acceptance | Downstream implementation and disclosure protection remain unvalidated |

These limitations are accepted for progression into Patients domain implementation.

Acceptance does not authorize the reconstruction of suppressed values or unsupported analytical conclusions.

---

## 25. Source Profiling Acceptance

### 25.1 Acceptance Criteria

| Acceptance Criterion | Result |
|---|---|
| Primary worksheet structure verified | PASS |
| Organization identifier integrity verified | PASS |
| Organization reference coverage reconciled | PASS |
| Grant number consistency verified | PASS |
| Numeric source values profiled | PASS |
| Official reporting token definitions established | PASS |
| Source value classification framework established | PASS |
| Suppression governance approved | PASS |
| Evaluable numerical reconciliations matched | PASS |
| Non-evaluable reconciliation reasons classified | PASS |
| Authoritative patient population availability validated | PASS |
| Original and revised profiling baselines reconciled | PASS |
| Supplemental population coverage assessed | PASS |
| Source limitations documented | PASS |

### 25.2 Final Acceptance Record

| Attribute | Value |
|---|---|
| Project Phase | 05B.1 — Patients Domain |
| Acceptance Scope | Source profiling and capability assessment |
| Accepted Script Revision | 1.1 |
| Primary Reporting Organizations | 1,356 |
| Primary Source Records | 4,068 |
| Profiled Data Fields | 291 |
| Profiled Source Cells | 394,596 |
| Total Reconciliation Instances | 109,836 |
| Matched Reconciliation Instances | 46,818 |
| Detected Numerical Mismatches | 0 |
| Classified Non-Evaluable Instances | 63,018 |
| Numerical Reconciliation Coverage | 42.63% |
| Evaluable Reconciliation Pass Rate | 100.00% |
| Exception Classification Coverage | 100.00% |
| Authoritative Population Availability | 100.00% |
| Final Profiling Acceptance | PASS — With Documented Limitations |
| Approval Date | December 13, 2026 |

### 25.3 Acceptance Statement

The Patients source profiling assessment satisfies the defined acceptance criteria for progression into analytical domain implementation.

All evaluable numerical reconciliation instances matched.

All non-evaluable reconciliation instances were classified according to identified source availability conditions.

Source disclosure restrictions remain intact.

The approved authoritative patient population measure is available for all 1,356 reporting organizations.

The source profiling scope is complete.

Physical implementation and final Patients domain technical acceptance remain pending.

---

## 26. Evidence Inventory

### 26.1 Structured Profiling Evidence

The original and revised profiling directories contain the primary structured evidence supporting this document.

| Evidence ID | Evidence Artifact |
|---|---|
| PAT-EV-001 | Original source worksheet inventory |
| PAT-EV-002 | Original source column inventory |
| PAT-EV-003 | Original source header configuration |
| PAT-EV-004 | Original PAT_Profile_Summary.csv |
| PAT-EV-005 | Original PAT_Profile_Exceptions.csv |
| PAT-EV-006 | Original PAT_Profile_FieldProfile.csv |
| PAT-EV-007 | Original PAT_Profile_SourceTokens.csv |
| PAT-EV-008 | Original PAT_Profile_SupplementalCoverage.csv |
| PAT-EV-009 | Original PAT_Profile_Headers.csv |
| PAT-EV-010 | SuppressionAware/PAT_Profile_Summary.csv |
| PAT-EV-011 | SuppressionAware/PAT_Profile_Exceptions.csv |
| PAT-EV-012 | SuppressionAware/PAT_Profile_FieldProfile.csv |
| PAT-EV-013 | SuppressionAware/PAT_Profile_SourceTokens.csv |
| PAT-EV-014 | SuppressionAware/PAT_Profile_SupplementalCoverage.csv |
| PAT-EV-015 | SuppressionAware/PAT_Profile_Headers.csv |

### 26.2 Supplemental Execution Evidence

| Evidence ID | Evidence Description |
|---|---|
| PAT-EV-016 | Initial Python indentation error |
| PAT-EV-017 | Successful initial profiling execution |
| PAT-EV-018 | Workbook Coversheet and official reporting token definitions |
| PAT-EV-019 | Successful suppression-aware profiling execution |

### 26.3 Proposed Screenshot Archive Location

`06_Documentation/ValidationEvidence/Phase05B_Patients/`

Evidence identifiers establish a proposed administrative organization structure.

The structured profiling CSV outputs have been generated and reviewed.

Supplemental screenshot archiving remains an administrative activity and is not represented as completed.

---

## 27. Transition to Patients Domain Implementation

### 27.1 Next Implementation Activity

The next activity is Patients domain business metric definition and analytical design.

The approved source profiling findings will inform:

- Business metric definitions.
- Source-to-target field mappings.
- Patient category hierarchies.
- Reporting grain definitions.
- Authoritative measure selection.
- Source reporting status propagation.
- Aggregation and denominator requirements.
- Privacy and disclosure validation requirements.

### 27.2 Subsequent Implementation Lifecycle

| Activity | Status |
|---|---|
| Initial source capability assessment | Complete |
| Full source profiling | Complete |
| Source token interpretation | Complete |
| Suppression governance approval | Complete |
| Suppression-aware profiling revision | Complete |
| Regression validation | Complete |
| Source profiling acceptance | Complete |
| Source profiling documentation | Prepared |
| Business metric definitions | Next |
| Raw table creation and ingestion | Pending |
| Staging and transformation | Pending |
| Dimensional warehouse extension | Pending |
| Analytical reporting implementation | Pending |
| Final Patients domain validation | Pending |
| Final Patients domain technical acceptance | Pending |

### 27.3 Implementation Requirements

Subsequent implementation must:

- Reuse the existing project architecture.
- Preserve original source lineage.
- Retain source reporting status.
- Separate reported totals from detailed categories.
- Preserve measure-specific reporting grains.
- Apply approved suppression governance.
- Avoid unsupported site-level allocation.
- Maintain explicit business metric denominators.
- Validate warehouse and reporting outputs against the accepted source profiling baseline.

### 27.4 Version 1.0 Scope Protection

The Patients domain remains limited to the approved 2025 HRSA UDS source.

Supplemental population ingestion, external data integration, historical expansion and additional unsupported analytical capabilities remain deferred.

The objective is to deliver a complete, validated Version 1.0 product before expanding the approved analytical scope.

---

## 28. Completion Statement

The Patients source profiling assessment established a validated structural and semantic foundation for the next analytical domain of the Healthcare Intelligence Platform.

Three primary source worksheets containing 4,068 source records and 394,596 profiled data cells were assessed.

Organization identifier integrity, organization coverage and grant consistency were validated.

Official source reporting conventions were established through the workbook Coversheet.

A platform-wide source value classification and suppression governance standard was approved.

The profiling script was revised to distinguish unavailable source conditions while preserving the original numerical reconciliation outcomes.

All 46,818 evaluable reconciliation instances matched.

All 63,018 non-evaluable reconciliation instances were classified without reconstructing unavailable source values.

The approved authoritative patient population measure is available for all 1,356 reporting organizations.

Source profiling is accepted with documented disclosure and availability limitations.

The Patients domain is approved to proceed into business metric definition and physical implementation.

---

## 29. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| 1.0 | December 13, 2026 | Beline Vital | Initial Patients source assessment, profiling findings, suppression governance, regression validation and source profiling acceptance |

---

**End of Document**
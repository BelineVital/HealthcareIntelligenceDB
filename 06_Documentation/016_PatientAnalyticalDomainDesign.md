# Healthcare Intelligence Platform
## Patient Analytical Domain Design

---

## 1. Document Control

| Attribute | Value |
|---|---|
| Document ID | HIP-DOC-016 |
| Project | Healthcare Intelligence Platform |
| Project Phase | 05B.1 — Patients Domain |
| Document Category | Analytical and Dimensional Design |
| Author | Beline Vital |
| Version | 1.0 |
| Document Date | December 13, 2026 |
| Source Dataset | HRSA Uniform Data System (UDS) |
| Reporting Year | 2025 |
| Source Workbook | H80-2025.xlsx |
| Architecture Decisions | ADR-021 through ADR-034 |
| Business Metric Inventory | PAT-001 through PAT-046 |
| Aggregation Standards | PAT-AGR-001 through PAT-AGR-012 |
| Design Status | Approved |
| Physical Implementation Status | Pending |

---

## 2. Purpose

This document establishes the approved analytical design for the Patients domain of the Healthcare Intelligence Platform.

The Patients domain extends the existing organizational and service site reporting architecture to support analysis of reported patient populations, demographic composition, economic vulnerability, insurance coverage, special populations and language-related needs.

The design translates validated UDS source capabilities into governed business metrics and reusable analytical structures.

Its objectives are to:

- Establish executive business questions supported by the patient source data.
- Define standardized patient population measures.
- Establish source-to-metric mappings.
- Define appropriate analytical categories and hierarchies.
- Establish metric-specific aggregation and denominator requirements.
- Preserve source reporting status and disclosure restrictions.
- Reuse existing conformed warehouse dimensions.
- Establish a scalable but practical dimensional architecture.
- Support subsequent integration with workforce, services, clinical quality and financial reporting.

The design prioritizes business interpretability, source traceability, analytical integrity and implementation simplicity.

---

## 3. Scope

### 3.1 Included

The approved Patients domain includes:

- Authoritative annual patient population.
- Age and sex distributions.
- Race and ethnicity distributions.
- Limited English proficiency.
- Income and poverty classifications.
- Primary insurance coverage.
- Medicare-Medicaid dual eligibility.
- Special population reporting.
- Source availability and disclosure indicators.
- Governed analytical category mappings.
- Organization-level and reporting-year aggregation.
- Reusable population denominators for subsequent analytical domains.

### 3.2 Deferred

The following remain outside the approved Version 1.0 Patients implementation scope:

- Supplemental population worksheet ingestion.
- External demographic and community datasets.
- Historical reporting-year expansion.
- Individual patient records.
- Site-level patient allocation.
- Patient identity resolution across organizations.
- Community demand forecasting.
- Predictive patient risk models.
- Arbitrary composite vulnerability scores.

Member-month measures will be preserved as a distinct source measure family but remain secondary to the primary Patients dashboard requirements.

### 3.3 Design Acceptance Boundary

Approval of this document establishes acceptance of the analytical design.

It does not establish acceptance of physical warehouse tables, ingestion processes, reporting views, semantic models or downstream disclosure protection.

Those components require separate implementation and validation.

---

## 4. Architectural Dependencies

| Document | Dependency |
|---|---|
| 009_BusinessRequirements.md | Enterprise business requirements and executive decision areas |
| 010_SourceCapabilityAssessment.md | Initial UDS analytical capability assessment |
| 011_DimensionalModelDesign.md | Foundational dimensional architecture |
| 012_DimensionalImplementationAndValidation.md | Validated organization and reporting-year dimensions |
| 013_AnalyticalReportingLayerDesign.md | Reporting contracts and foundational aggregation standards |
| 014_AnalyticalReportingImplementationAndValidation.md | Accepted foundational reporting implementation |
| 015_PatientSourceProfilingAndFindings.md | Patient source profiling, reporting conventions and suppression governance |

The Patients domain extends the existing architectural layers:

1. Raw source preservation.
2. Staging and transformation.
3. Dimensional warehouse.
4. Governed analytical reporting.
5. Power BI semantic model.
6. Executive dashboard presentation.

The existing architecture remains authoritative.

No replacement of the foundational organization or service site model is required.

---

## 5. Source Foundation

### 5.1 Approved Primary Sources

| Worksheet | Business Subject | Organization Records | Non-Identifier Fields |
|---|---|---:|---:|
| Table3A | Age and sex | 1,356 | 78 |
| Table3B | Race, ethnicity and language | 1,356 | 155 |
| Table4 | Selected patient characteristics | 1,356 | 58 |
| **Total** | | **4,068** | **291** |

The primary source inventory contains 297 field occurrences, including six organization identifier field occurrences.

The 291 remaining fields produce 394,596 source observations across the 1,356 reporting organizations.

### 5.2 Source Evidence

The analytical design is supported by:

- H80-2025.xlsx.
- PAT_Profile_Headers.csv.
- PAT_Profile_FieldProfile.csv.
- PAT_Profile_Summary.csv.
- PAT_Profile_Exceptions.csv.
- PAT_Profile_SourceTokens.csv.
- PAT_Profile_SupplementalCoverage.csv.
- Accepted source profiling findings documented in Document 015.

The suppression-aware profiling outputs provide the accepted source interpretation baseline.

### 5.3 Source Reporting Grain

Each primary worksheet contains one record per reporting organization for the reporting year.

The patient source data represents aggregated organization-level reporting.

The source does not contain individual patient identifiers or patient assignments to individual service sites.

### 5.4 Organization Integration

The Patients domain will resolve organization identity using:

- BHCMISID.
- Reporting year.

GrantNumber will remain available as a supporting source reconciliation attribute.

Organization identifiers must preserve their original text representation.

Existing organization and reporting-year dimension keys will be reused.

---

## 6. Executive Business Requirements

### 6.1 Approved Business Questions

| Business Question ID | Executive Business Question | Operational Relevance |
|---|---|---|
| PAT-BQ-001 | How many patients are we serving? | Organizational scale and resource planning |
| PAT-BQ-002 | What is the age and demographic composition of our patient population? | Service portfolio planning |
| PAT-BQ-003 | How economically vulnerable is our patient population? | Affordability and financial assistance |
| PAT-BQ-004 | How are our patients insured? | Financial sustainability and access |
| PAT-BQ-005 | Which special populations are we serving? | Targeted programs and community outreach |
| PAT-BQ-006 | What language-related needs exist within our patient population? | Interpreter services and workforce planning |

### 6.2 Enterprise Decision Alignment

| Enterprise Decision Area | Patients Domain Contribution |
|---|---|
| Strategic investment | Understand reported population composition and organizational scale |
| Healthcare access | Identify reported uninsured and economically vulnerable populations |
| Service expansion | Understand age-related and special population characteristics |
| Workforce investment | Establish population denominators and language assistance needs |
| Operational intervention | Identify population characteristics requiring further operational review |
| Community health | Describe populations currently served |
| Financial sustainability | Understand insurance composition and economic vulnerability |

Patient population characteristics may inform executive decisions.

They do not independently establish resource shortages, unmet demand, clinical risk or the need for a particular investment.

Such conclusions require additional validated operational, workforce, service or financial evidence.

---

## 7. Approved Architecture Decisions

### 7.1 Initial Patients Architecture Decisions

| ADR | Approved Decision |
|---|---|
| ADR-021 | Separate authoritative population totals from detailed patient categories |
| ADR-022 | Adopt category-based analytical structures for patient distributions |
| ADR-023 | Preserve original UDS categories and introduce governed analytical groupings |
| ADR-024 | Implement explicit metric-specific denominator definitions |
| ADR-025 | Preserve measure-specific availability and suppression status |
| ADR-026 | Prevent aggregation across overlapping categories and hierarchy levels |
| ADR-027 | Separate patient counts from member-month measures |
| ADR-028 | Prohibit unsupported site-level patient allocation |

### 7.2 Refined Patients Architecture Decisions

| ADR | Approved Decision |
|---|---|
| ADR-029 | Consolidate patient category observations into a governed observation fact |
| ADR-030 | Centralize source field metadata and hierarchy definitions in a measure dimension |
| ADR-031 | Separate reporting applicability from source value status |
| ADR-032 | Require aligned eligible populations for partial percentage calculations |
| ADR-033 | Distinguish complete, partial and unavailable metric results |
| ADR-034 | Preserve UDS primary insurance hierarchy and dual-eligible subset classification |

### 7.3 Architectural Rationale

The approved architecture separates the authoritative patient population from detailed patient observations.

A governed observation structure provides flexibility across demographic and patient characteristic categories without requiring separate physical fact tables for every analytical subject.

Centralized measure metadata will establish source field identity, category membership, hierarchy role, reporting applicability and aggregation behavior.

This design reduces unnecessary physical table proliferation while maintaining explicit analytical controls.

### 7.4 Architectural Trade-Off

The observation fact contains measures that are not universally additive.

Unrestricted aggregation could combine:

- Detail categories and reported totals.
- Overlapping patient populations.
- Patient counts and member months.
- Multiple demographic classification axes.

Consequently, the observation fact must be consumed through governed reporting interfaces and explicitly defined semantic measures.

---

## 8. Business Metric Documentation Standard

The Patients metric dictionary extends the standards established in Document 013.

Each business metric must maintain the following attributes.

| Attribute | Requirement |
|---|---|
| MetricID | Permanent business metric identifier |
| BusinessName | Approved user-facing metric name |
| BusinessDefinition | Description of the business meaning |
| SourceWorksheet | Original source worksheet |
| SourceFieldCode | Required source field or field set |
| Calculation | Direct value or derived expression |
| ReportingGrain | Organization, reporting year and applicable category |
| UnitOfMeasure | Patients, organizations, percentages or observations |
| AggregationRule | Permitted aggregation behavior |
| Denominator | Applicable population for ratio calculations |
| AvailabilityRule | Required numeric inputs and eligibility conditions |
| SuppressionRule | Applicable disclosure protections |
| ValidationReference | Supporting profiling or implementation validation |

The business metric dictionary is independent of SQL and Power BI implementation.

The same business definition must remain consistent across reporting technologies.

---

## 9. Metric Calculation Conventions

The following notation is used throughout this document.

| Symbol | Definition |
|---|---|
| P | Authoritative total reported patients, PAT-001 |
| M | Reported male patients, PAT-002 |
| F | Reported female patients, PAT-003 |
| K | Patients with known income |
| N | Applicable metric numerator |
| D | Applicable metric denominator |
| E | Eligible organization-year population for a calculation |
| A | Applicable organization-year population for a calculation |

Unless otherwise specified, patient count metrics originate at the organization-year grain.

Category-based metrics additionally include their applicable analytical category.

Percentage metrics are expressed on a 0–100 scale.

Derived metrics must satisfy the approved availability, aggregation and disclosure requirements before being presented as complete.

---

## 10. Group A — Foundational Patient Population

### 10.1 Authoritative Population Source

Table3A is the approved authoritative source for annual reported patient population.

| Source Field | Business Meaning |
|---|---|
| T3a_L39_Ca | Total reported male patients |
| T3a_L39_Cb | Total reported female patients |

The authoritative population is calculated as:

`P = T3a_L39_Ca + T3a_L39_Cb`

Both required source values must be available.

### 10.2 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-001 | Total Reported Patients | T3a_L39_Ca + T3a_L39_Cb | Patients |
| PAT-002 | Reported Male Patients | T3a_L39_Ca | Patients |
| PAT-003 | Reported Female Patients | T3a_L39_Cb | Patients |
| PAT-004 | Reporting Organizations with Available Patient Totals | Count distinct organization-year records with PAT-001 available | Organizations |
| PAT-005 | Average Reported Patients per Organization | Sum of available PAT-001 values divided by PAT-004 | Patients per organization |

### 10.3 Aggregation Requirements

PAT-001 through PAT-003 are conditionally additive across organizations within a reporting year.

Cross-organization aggregation represents reported organization patient counts rather than deduplicated individuals across the health center network.

PAT-005 must use the same eligible organization population in its numerator and denominator.

### 10.4 Availability Baseline

| Validation | Result |
|---|---:|
| Reporting organizations | 1,356 |
| Available male population totals | 1,356 |
| Available female population totals | 1,356 |
| Available authoritative population totals | 1,356 |
| Authoritative population availability | 100.00% |

Validation reference: PAT-PROF-010.

### 10.5 Cross-Domain Application

PAT-001 may support subsequent measures such as:

- Patients per provider FTE.
- Visits per reported patient.
- Cost per reported patient.
- Revenue per reported patient.

Each cross-domain measure requires independent numerator, denominator, population and grain validation.

PAT-001 is not automatically an appropriate denominator for every clinical or operational metric.

---

## 11. Group B — Age and Sex

### 11.1 Source Field Structure

Table3A contains 38 original age categories, each with two reported sex-specific patient count fields.

| Source Pattern | Meaning |
|---|---|
| T3a_L1_Ca through T3a_L38_Ca | Male age-category counts |
| T3a_L1_Cb through T3a_L38_Cb | Female age-category counts |
| T3a_L39_Ca | Reported male population total |
| T3a_L39_Cb | Reported female population total |

The original 76 detailed age and sex fields must remain distinct from the two reported population totals.

### 11.2 Approved Analytical Age Hierarchy

| Sort Order | Analytical Age Group | Source Lines | Original Categories |
|---:|---|---|---:|
| 1 | Under 1 | 1 | 1 |
| 2 | 1–4 | 2–5 | 4 |
| 3 | 5–12 | 6–13 | 8 |
| 4 | 13–17 | 14–18 | 5 |
| 5 | 18–24 | 19–25 | 7 |
| 6 | 25–44 | 26–29 | 4 |
| 7 | 45–64 | 30–33 | 4 |
| 8 | 65+ | 34–38 | 5 |
| **Total** | | | **38** |

The approved analytical age groups are project-defined groupings.

They preserve the original UDS age categories without splitting source age bands.

The original source age descriptions and source field codes must remain available in the measure metadata.

### 11.3 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-006 | Reported Patients by Age Group | Sum required Table3A age and sex fields within the selected age group | Patients |
| PAT-007 | Patient Age Group Percentage | PAT-006 divided by aligned PAT-001, multiplied by 100 | Percentage |
| PAT-008 | Reported Patients by Sex | Select PAT-002 or PAT-003 | Patients |
| PAT-009 | Patient Sex Percentage | PAT-008 divided by aligned PAT-001, multiplied by 100 | Percentage |

### 11.4 Supporting Analytical Groups

The approved age hierarchy supports additional rollups without requiring new permanent metric identifiers.

| Analytical Group | Source Lines |
|---|---|
| Pediatric population, under 18 | 1–18 |
| Adult population, 18 and older | 19–38 |
| Older adult population, 65 and older | 34–38 |

These supporting groups must be calculated from approved source mappings.

They must not be combined with their component age groups in an unrestricted aggregate.

### 11.5 Availability Requirements

A complete derived age-group count requires all necessary source components to be available.

Suppressed age-category values must not be reconstructed from reported sex totals or complementary age categories.

A directly reported sex total may remain available even where its detailed age distribution is incomplete.

Validation reference: PAT-PROF-006.

---

## 12. Group C — Race, Ethnicity and Language

### 12.1 Source Hierarchy

Table3B contains multiple related demographic classification axes.

The source includes:

- Race categories.
- Detailed racial subgroups.
- Ethnicity categories.
- Detailed Hispanic origin categories.
- Reported demographic subtotals.
- Overall population totals.
- Limited English proficiency.

Race and ethnicity are separate classification axes.

They must not be combined into a single additive population distribution without an explicitly defined intersection or hierarchy.

### 12.2 Primary Race Mapping

| Race Category | Source Field |
|---|---|
| Asian | T3b_L1_Cd |
| Native Hawaiian or Other Pacific Islander | T3b_L2_Cd |
| Black or African American | T3b_L3_Cd |
| American Indian or Alaska Native | T3b_L4_Cd |
| White | T3b_L5_Cd |
| More than one race | T3b_L6_Cd |
| Unreported or chose not to disclose race | T3b_L7_Cd |
| Reported population total | T3b_L8_Cd |

### 12.3 Detailed Race Hierarchy

| Parent Category | Child Source Lines |
|---|---|
| Asian — Line 1 | Lines 1a–1g |
| Native Hawaiian or Other Pacific Islander — Line 2 | Lines 2a–2d |

Detailed subgroup labels must be preserved from the original source header inventory.

The parent category and its child categories must not participate in the same additive distribution total.

### 12.4 Ethnicity Mapping

| Ethnicity Category | Source Field |
|---|---|
| Mexican, Mexican American, Chicano/a | T3b_L8_Ca1 |
| Puerto Rican | T3b_L8_Ca2 |
| Cuban | T3b_L8_Ca3 |
| Another Hispanic, Latino/a, or Spanish Origin | T3b_L8_Ca4 |
| Hispanic, Latino/a, Spanish Origin, Combined | T3b_L8_Ca5 |
| Total Hispanic, Latino/a, or Spanish Origin | T3b_L8_Ca |
| Not Hispanic, Latino/a, or Spanish Origin | T3b_L8_Cb |
| Unreported or chose not to disclose ethnicity | T3b_L8_Cc |

The detailed Hispanic origin categories remain subordinate to the reported Hispanic population subtotal.

### 12.5 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-010 | Reported Patients by Race | Selected race category from column Cd | Patients |
| PAT-011 | Patient Race Percentage | PAT-010 divided by aligned PAT-001, multiplied by 100 | Percentage |
| PAT-012 | Reported Patients by Ethnicity | Selected ethnicity category from line 8 | Patients |
| PAT-013 | Patient Ethnicity Percentage | PAT-012 divided by aligned PAT-001, multiplied by 100 | Percentage |
| PAT-014 | Patients with Unreported Race | T3b_L7_Cd | Patients |
| PAT-015 | Patients with Unreported Ethnicity | T3b_L8_Cc | Patients |
| PAT-016 | Patients with Limited English Proficiency | T3b_L12_Ca | Patients |
| PAT-017 | Limited English Proficiency Percentage | PAT-016 divided by aligned PAT-001, multiplied by 100 | Percentage |

### 12.6 Unknown Category Interpretation

A reported numeric count of patients with unreported race or ethnicity is a valid business observation.

It is not equivalent to an unavailable numeric value.

For example:

- A reported unknown-race count of 50 is a disclosed patient count.
- A suppressed unknown-race count remains unavailable.
- A reported unknown-race count of zero is a valid reported zero.

Source reporting status and demographic category meaning must remain distinct.

### 12.7 Language Interpretation

Limited English proficiency represents the reported source population characteristic.

It may inform interpreter services and communication resource planning.

It does not independently establish interpreter utilization, preferred language distribution or the number of additional interpreters required.

---

## 13. Group D — Income and Poverty

### 13.1 Source Category Mapping

| Source Field | Poverty-Level Category |
|---|---|
| T4_L1_Ca | 100% of Federal Poverty Level and below |
| T4_L2_Ca | 101–150% |
| T4_L3_Ca | 151–200% |
| T4_L4_Ca | Over 200% |
| T4_L5_Ca | Unknown |
| T4_L6_Ca | Reported total |

### 13.2 Supporting Known-Income Population

The known-income population is defined as:

`K = T4_L1_Ca + T4_L2_Ca + T4_L3_Ca + T4_L4_Ca`

All required source components must be available before K is presented as complete.

K is a supporting calculation rather than a separately numbered business metric.

The reported income total on line 6 remains available for reconciliation.

It does not replace the authoritative Table3A population.

### 13.3 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-018 | Reported Patients by Poverty-Level Category | Selected Table4 income category, lines 1–5 | Patients |
| PAT-019 | Patients at or Below 100% FPL | T4_L1_Ca | Patients |
| PAT-020 | Patients at or Below 200% FPL | T4_L1_Ca + T4_L2_Ca + T4_L3_Ca | Patients |
| PAT-021 | Patients with Unknown Income | T4_L5_Ca | Patients |
| PAT-022 | Income Reporting Coverage | K divided by aligned PAT-001, multiplied by 100 | Percentage |
| PAT-023 | Percentage at or Below 100% FPL — Known Income | PAT-019 divided by K, multiplied by 100 | Percentage |
| PAT-024 | Percentage at or Below 200% FPL — Known Income | PAT-020 divided by K, multiplied by 100 | Percentage |

### 13.4 Approved Denominator Decision

Poverty distribution percentages use the known-income population as their denominator.

Income reporting coverage must accompany these percentages.

This distinguishes the prevalence of economic vulnerability among patients with known income from the proportion of the overall patient population for which income information is available.

### 13.5 Illustrative Calculation

| Measure | Hypothetical Value |
|---|---:|
| Total reported patients | 10,000 |
| Known-income patients | 8,000 |
| Unknown-income patients | 2,000 |
| Patients at or below 100% FPL | 5,000 |

The resulting metrics are:

- Income reporting coverage: 80.00%.
- Poverty percentage among patients with known income: 62.50%.
- Poverty count as a proportion of all reported patients: 50.00%.

The approved PAT-023 definition uses 62.50% in this example.

The example is illustrative and does not represent actual UDS data.

### 13.6 Suppression Protection

Known-income population must not be reconstructed through subtraction when doing so would circumvent source suppression.

The availability of a reported overall population total does not authorize reconstruction of unavailable income categories.

---

## 14. Group E — Insurance Coverage

### 14.1 Source Age Classification

Table4 insurance fields contain two age-specific reporting columns.

| Source Column | Population |
|---|---|
| Ca | Ages 0–17 |
| Cb | Ages 18 and older |

These columns represent age categories, not the sex categories used in Table3A.

The measure metadata must interpret source column identifiers within their worksheet and field context.

### 14.2 Approved Insurance Hierarchy

| UDS Line | Insurance Category | Hierarchy Role |
|---|---|---|
| 7 | None or uninsured | Primary category |
| 8a | Medicaid Title XIX | Detail |
| 8b | CHIP Medicaid | Detail |
| 8 | Total Medicaid | Primary category |
| 9a | Dually eligible | Subset of Medicare |
| 9 | Medicare, inclusive of dual eligibility | Primary category |
| 10a | Other public insurance, non-CHIP | Detail |
| 10b | Other public insurance, CHIP | Detail |
| 10 | Total public insurance | Primary category |
| 11 | Private insurance | Primary category |
| 12 | Reported insurance population total | Total |

Each line is represented by the corresponding Table4 source field codes.

For example:

- T4_L7_Ca.
- T4_L7_Cb.
- T4_L9a_Ca.
- T4_L9a_Cb.

### 14.3 Insurance Line Total Convention

For insurance line L, the all-age count is defined as:

`InsuranceLineTotal(L) = T4_L{L}_Ca + T4_L{L}_Cb`

Both age-specific source values must be available for the result to be classified as complete.

Age-specific reporting may use the corresponding directly reported source field.

### 14.4 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-025 | Reported Patients by Primary Insurance Category | Selected insurance line 7, 8, 9, 10 or 11 | Patients |
| PAT-026 | Uninsured Patients | Insurance line 7 | Patients |
| PAT-027 | Uninsured Patient Percentage | PAT-026 divided by aligned PAT-001, multiplied by 100 | Percentage |
| PAT-028 | Total Medicaid — UDS Primary Insurance Classification | Insurance line 8 | Patients |
| PAT-029 | Medicare-Covered Patients | Insurance line 9 | Patients |
| PAT-030 | Other Publicly Insured Patients | Insurance line 10 | Patients |
| PAT-031 | Privately Insured Patients | Insurance line 11 | Patients |
| PAT-032 | Medicare-Medicaid Dual-Eligible Patients | Insurance line 9a | Patients |
| PAT-033 | Patient Insurance Distribution Percentage | Selected primary insurance category divided by aligned patient population, multiplied by 100 | Percentage |
| PAT-034 | Insurance Distribution Availability | Evaluate required category availability and population reconciliation | Classification |

### 14.5 Primary Insurance Distribution

The five mutually exclusive primary insurance categories used for distribution reconciliation are:

- Uninsured.
- Total Medicaid.
- Medicare.
- Other public insurance.
- Private insurance.

Detail categories must not be added independently to their parent categories.

### 14.6 Dual Eligibility

The reported Medicare category includes dual-eligible patients.

PAT-032 represents a subset of PAT-029.

Dual-eligible patients must not be added independently to the primary insurance population total.

The Total Medicaid metric reflects the UDS primary insurance classification and must not be interpreted as every patient with any Medicaid coverage.

### 14.7 Insurance Denominator Requirements

For all-age insurance percentages, the approved denominator is the aligned authoritative Table3A patient population.

For age-specific insurance percentages, the denominator must represent the corresponding age-specific patient population.

The all-age patient population must not be used as the denominator for an age-specific insurance percentage.

The availability and disclosure suitability of age-specific denominators require implementation validation.

### 14.8 Insurance Distribution Availability

| Classification | Definition |
|---|---|
| COMPLETE | Required insurance categories and reconciliation inputs are available and reconcile |
| INCOMPLETE | At least one required source component is unavailable |
| INCONSISTENT | Required source components are available but do not reconcile |
| NOT_APPLICABLE | No applicable population exists under the approved metric definition |

An independently available insurance category may support its corresponding business metric even when the complete insurance distribution is unavailable.

The complete distribution must not be presented as complete when required categories are unavailable.

### 14.9 Source Reconciliation Baseline

| Validation | Organizations |
|---|---:|
| Reporting organizations | 1,356 |
| Fully reconciled cross-worksheet population comparisons | 1,346 |
| Non-evaluable insurance population comparisons | 10 |
| Detected numerical mismatches | 0 |

Of the ten non-evaluable insurance comparisons:

- Six relate to patient privacy suppression.
- Four relate to no data entry.

These source profiling results do not establish that 1,346 organizations have complete availability for every individual insurance category.

Detailed joint category availability remains subject to implementation validation.

---

## 15. Group F — Special Populations

### 15.1 Business Metric Definitions

| Metric ID | Business Metric | Source or Calculation | Unit |
|---|---|---|---|
| PAT-035 | Reported Homeless Patients | T4_L23_Ca | Patients |
| PAT-036 | Reported Migratory and Seasonal Agricultural Workers and Family Members | T4_L16_Ca | Patients |
| PAT-037 | Reported Veteran Patients | T4_L25_Ca | Patients |
| PAT-038 | Reported Public Housing Residents | T4_L26_Ca | Patients |
| PAT-039 | Reported School-Based Service Site Patients | T4_L24_Ca | Patients |
| PAT-040 | Special Population Percentage | Selected special population count divided by aligned PAT-001, multiplied by 100 | Percentage |

### 15.2 Reporting Applicability

| Source Lines | Reporting Applicability |
|---|---|
| 14–15 | 330g awardees only |
| 17–22, including 21a | 330h awardees only |
| 16 and 23–26 | All health centers |

Award-specific detail categories must preserve their original reporting applicability requirements.

Reporting applicability must not be inferred solely from the presence of a hyphen or another unavailable source token.

### 15.3 Overlapping Populations

Special population categories are not necessarily mutually exclusive.

An individual patient may belong to multiple special populations.

The platform must not add special population counts together and present the result as a distinct patient population.

Each special population percentage represents its individual reported category.

### 15.4 Supplemental Population Boundary

The approved special population metrics originate from the primary Table4 worksheet.

Supplemental HP, MSAW and RPH worksheet ingestion remains deferred.

The primary and supplemental population datasets must not be appended together without separate population and overlap analysis.

---

## 16. Group G — Availability and Disclosure

### 16.1 Business Metric Definitions

| Metric ID | Business Metric | Calculation | Unit |
|---|---|---|---|
| PAT-041 | Reported Numeric Value Count | Count observations with REPORTED status | Observations |
| PAT-042 | Not Entered Value Count | Count observations with NOT_ENTERED status | Observations |
| PAT-043 | Patient-Suppressed Value Count | Count observations with PATIENT_SUPPRESSED status | Observations |
| PAT-044 | Confidential-Suppressed Value Count | Count observations with CONFIDENTIAL_SUPPRESSED status | Observations |
| PAT-045 | Numeric Value Availability Percentage | Reported numeric observations divided by expected numeric observations, multiplied by 100 | Percentage |
| PAT-046 | Metric-Specific Organization Coverage | Organizations with an available metric divided by applicable organizations, multiplied by 100 | Percentage |

### 16.2 Observation-Level Availability

Observation-level availability measures the availability of source numeric observations.

It does not measure the number of patients represented by those observations.

It also does not establish organizational reporting compliance.

### 16.3 Metric-Level Coverage

Metric-level coverage must be calculated using the requirements of the selected business metric.

A derived metric requiring multiple source fields is available only when its required inputs satisfy the applicable calculation rules.

Individual field availability percentages cannot be multiplied or averaged to establish exact joint metric coverage.

### 16.4 Denominator Qualification

Legitimate descriptive observations must be excluded from numeric availability denominators.

The accepted profiling baseline uses the observed source value classification inventory.

The physical implementation must additionally distinguish fields expected to be numeric from fields expected to be descriptive, including unavailable values within descriptive fields.

Applicability-adjusted availability measures must remain distinguishable from the original profiling baseline.

### 16.5 Reporting Purpose

Availability and disclosure metrics support interpretation and transparency.

Patient privacy suppression is an intentional source reporting protection.

Suppression counts must not be presented as evidence of poor clinical performance or organizational reporting failure.

---

## 17. Consolidated Metric Inventory

| Analytical Group | Metric Range | Metric Count |
|---|---|---:|
| A — Patient population | PAT-001–PAT-005 | 5 |
| B — Age and sex | PAT-006–PAT-009 | 4 |
| C — Race, ethnicity and language | PAT-010–PAT-017 | 8 |
| D — Income and poverty | PAT-018–PAT-024 | 7 |
| E — Insurance coverage | PAT-025–PAT-034 | 10 |
| F — Special populations | PAT-035–PAT-040 | 6 |
| G — Availability and disclosure | PAT-041–PAT-046 | 6 |
| **Total** | **PAT-001–PAT-046** | **46** |

The 46 approved business metric definitions do not require 46 separate physical columns or dashboard visuals.

Reusable category-based calculations may support multiple analytical presentations.

---

## 18. Source Availability Assessment

### 18.1 Accepted Observation Baseline

| Source Value Classification | Observations |
|---|---:|
| REPORTED | 285,070 |
| NOT_ENTERED | 51,909 |
| PATIENT_SUPPRESSED | 57,512 |
| CONFIDENTIAL_SUPPRESSED | 0 |
| BLANK | 0 |
| INVALID | 0 |
| DESCRIPTIVE | 105 |
| **Total** | **394,596** |

The accepted profiling baseline contains 394,491 observations after excluding the 105 observations classified as descriptive.

Numeric availability under this profiling convention is approximately 72.26%.

This baseline is not necessarily equivalent to an applicability-adjusted numeric availability measure.

### 18.2 Availability by Worksheet

| Worksheet | Reported Numeric Values | Profiled Observations Excluding Descriptive Values | Numeric Availability |
|---|---:|---:|---:|
| Table3A | 96,965 | 105,768 | 91.68% |
| Table3B | 131,848 | 210,180 | 62.73% |
| Table4 | 56,257 | 78,543 | 71.63% |
| **Total** | **285,070** | **394,491** | **72.26%** |

Percentages are rounded independently.

### 18.3 Selected Executive Metric Availability

| Business Measure | Available Organizations | Unavailable Organizations |
|---|---:|---:|
| Authoritative patient population | 1,356 | 0 |
| Patients at or below 100% FPL | 1,353 | 3 |
| Patients with unknown income | 1,337 | 19 |
| Patients with unreported race | 1,333 | 23 |
| Public housing residents | 1,258 | 98 |
| School-based service site patients | 1,251 | 105 |
| Patients with unreported ethnicity | 1,250 | 106 |
| Veteran patients | 1,248 | 108 |
| Limited English proficiency | 1,233 | 123 |
| Homeless patients | 1,224 | 132 |
| Agricultural workers and family members | 1,092 | 264 |

The field-level availability assessment establishes numeric source availability.

It does not independently establish that every available value can be published under all filtering and aggregation conditions.

### 18.4 Insurance Field Availability

| Insurance Category | Ages 0–17 | Ages 18 and Older |
|---|---:|---:|
| Uninsured | 95.35% | 99.63% |
| Medicaid | 98.53% | 99.63% |
| Medicare | 46.53% | 99.12% |
| Other public insurance | 76.92% | 73.23% |
| Private insurance | 95.28% | 99.26% |
| Dual eligibility | 58.11% | 97.64% |

The individual insurance field availability results demonstrate that all-age and complete-distribution calculations require explicit availability evaluation.

### 18.5 Joint Availability Limitation

The field profile provides individual source field availability counts.

It does not provide organization-level combinations of available fields.

Exact joint availability remains pending for derived measures including:

- Broader age-group totals.
- Known-income population.
- Patients at or below 200% FPL.
- All-age insurance category totals.
- Complete insurance distributions.
- Derived age-specific insurance denominators.

Joint metric coverage will be established during implementation.

No additional exploratory profiling script is required.

---

## 19. Approved Patient Aggregation Standards

| Rule ID | Requirement |
|---|---|
| PAT-AGR-001 | Aggregate patient measures at their approved organization-year grain |
| PAT-AGR-002 | Use directly reported totals where appropriate |
| PAT-AGR-003 | Do not aggregate parent totals together with detail categories |
| PAT-AGR-004 | Do not aggregate overlapping population categories as distinct patients |
| PAT-AGR-005 | Require all necessary numeric inputs for complete derived counts |
| PAT-AGR-006 | Recalculate percentages from aligned aggregate numerators and denominators |
| PAT-AGR-007 | Return NULL for unavailable or zero denominators |
| PAT-AGR-008 | Preserve explicitly reported numeric zeros |
| PAT-AGR-009 | Disclose metric-specific reporting coverage |
| PAT-AGR-010 | Prevent reconstruction of suppressed values |
| PAT-AGR-011 | Prohibit unsupported site-level patient allocations |
| PAT-AGR-012 | Maintain separation between patient counts and member months |

These standards extend the foundational reporting aggregation requirements established in Document 013.

They remain subject to the suppression governance standards established in Document 015.

### 19.1 Ratio Aggregation

Organization-level percentages must not be averaged to calculate an overall patient percentage.

The approved calculation is:

`Aggregate Percentage = SUM(Eligible Numerators) / SUM(Aligned Eligible Denominators) × 100`

The numerator and denominator must represent the same eligible organization population.

### 19.2 Reporting-Year Aggregation

Patient population measures must remain associated with their reporting year.

Summing annual patient counts across multiple reporting years would not establish a distinct multi-year patient population.

Historical reporting remains outside the current Version 1.0 scope.

### 19.3 Cross-Domain Aggregation

Organization-level patient measures must be aggregated independently before integration with facts at different grains.

Patient population values must not be duplicated through joins to multiple service site, workforce, service or financial records.

---

## 20. Metric Result Classification

### 20.1 Approved Result Classes

| Metric Result | Definition |
|---|---|
| COMPLETE | All required applicable inputs are available, the reporting populations align and the result satisfies disclosure requirements |
| PARTIAL | The result represents an explicitly identified eligible subset and is permitted under disclosure governance |
| UNAVAILABLE | Required inputs are unavailable, inconsistent, unsuitable or prohibited from publication |

Metric result classification is distinct from the original source value status.

A metric derived from multiple source observations may have a different availability classification from any individual source field.

### 20.2 Complete Results

A complete metric represents the full applicable reporting population defined by the metric.

All required components must satisfy the approved calculation and disclosure requirements.

A complete result may legitimately equal zero.

### 20.3 Partial Results

Partial results may be presented only when:

- The reporting contract explicitly permits partial reporting.
- The eligible reporting population is defined.
- The numerator and denominator represent the same eligible population.
- Reporting coverage is disclosed.
- The calculation does not reconstruct or expose protected source information.

A partial result must not be labeled as the complete population total.

### 20.4 Unavailable Results

Unavailable results must remain NULL or otherwise explicitly represented as unavailable.

Unavailable values must not be converted to zero for dashboard convenience.

The reporting interface must communicate the applicable reason where appropriate.

### 20.5 Illustrative Partial Aggregation

| Organization | Total Reported Patients | Reported Homeless Patients |
|---|---:|---:|
| A | 10,000 | 500 |
| B | 5,000 | 250 |
| C | 3,000 | Suppressed |

The complete homeless population is unavailable.

If disclosure governance permits partial reporting, the eligible-population calculation is:

`750 / 15,000 × 100 = 5.00%`

The result represents:

- Two of three reporting organizations.
- 66.67% organization coverage.
- 83.33% patient population coverage.

The calculation `750 / 18,000` would produce an unaligned denominator and must not be presented as the complete homeless patient percentage.

The example is hypothetical.

---

## 21. Source Value and Applicability Governance

### 21.1 Source Value Status

The approved source value classifications established in Document 015 remain authoritative.

| ValueStatus | Interpretation |
|---|---|
| REPORTED | Valid numeric source value |
| NOT_ENTERED | No data entry by the health center |
| PATIENT_SUPPRESSED | Patient count intentionally suppressed |
| CONFIDENTIAL_SUPPRESSED | Confidential health center information suppressed |
| BLANK | Blank source value |
| INVALID | Unexpected or invalid value |
| DESCRIPTIVE | Legitimate descriptive information |

### 21.2 Official Source Tokens

| Original Token | Interpretation |
|---|---|
| - | No data entry |
| -- | Patient privacy suppression |
| --- | Confidential health center suppression |

The original source token must remain traceable.

The typed numeric value must remain NULL when the source value is unavailable.

### 21.3 Reporting Applicability

Reporting applicability describes whether a source measure is applicable to the reporting organization under the relevant reporting requirements.

The implementation must distinguish at least:

- Applicable.
- Not applicable.
- Applicability unknown.

Exact physical status codes remain subject to implementation specification.

### 21.4 Independent Status Concepts

The following concepts must remain independently identifiable:

| Concept | Purpose |
|---|---|
| SourceValueStatus | Describes the original reported source value |
| ReportingApplicability | Describes whether the reporting requirement applies |
| MetricResultStatus | Describes the availability and publication suitability of a calculated result |

An unavailable source value does not independently establish that the reporting requirement was applicable.

---

## 22. Suppression and Disclosure Requirements

### 22.1 Governing Standards

The Patients domain adopts SUP-001 through SUP-008 as established in Document 015.

| Rule ID | Requirement |
|---|---|
| SUP-001 | Preserve original suppression tokens |
| SUP-002 | Never convert suppressed values to zero |
| SUP-003 | Distinguish unavailable data from intentional suppression |
| SUP-004 | Never reconstruct suppressed values |
| SUP-005 | Never present partial aggregates as complete totals |
| SUP-006 | Use directly reported totals where appropriate |
| SUP-007 | Preserve disclosure protections across calculations, filters, drilldowns and exports |
| SUP-008 | Distinguish source disclosure completeness from data quality |

### 22.2 Disclosure Risk Considerations

The simultaneous presentation of totals and detailed categories may create disclosure risks.

Potential risks include:

- Complementary category subtraction.
- Parent-child hierarchy calculations.
- Comparison of filtered and unfiltered totals.
- Cross-organization aggregate differences.
- Cross-domain measure combinations.
- Export of otherwise restricted supporting observations.

The implementation must evaluate these risks before publication.

### 22.3 Semantic Model Requirements

The Power BI semantic model must not expose unrestricted aggregation of patient observation values.

Approved semantic measures must enforce the applicable:

- Measure family.
- Unit of measure.
- Category hierarchy.
- Reporting population.
- Denominator.
- Availability requirements.
- Disclosure requirements.

Raw source observations and technical lineage should not be exposed as unrestricted self-service reporting fields.

### 22.4 Acceptance Boundary

The approved design establishes disclosure protection requirements.

It does not certify that the eventual reporting views or Power BI model satisfy those requirements.

Downstream disclosure validation remains mandatory.

---

## 23. Approved Logical Dimensional Architecture

### 23.1 Warehouse Component Inventory

| Logical Component | Component Type | Status |
|---|---|---|
| dw.DimHealthCenter | Conformed dimension | Existing |
| dw.DimReportingYear | Conformed dimension | Existing |
| dw.DimPatientMeasure | Governed measure dimension | Approved logical addition |
| dw.FactPatientPopulation | Annual population fact | Approved logical addition |
| dw.FactPatientObservation | Source observation fact | Approved logical addition |

The Patients domain introduces two logical fact structures and one governed measure dimension.

The existing organization and reporting-year dimensions will be reused.

Final physical names, column specifications, constraints and indexes will be established during physical design.

### 23.2 Logical Relationships

```mermaid
erDiagram
    DimHealthCenter ||--o{ FactPatientPopulation : identifies
    DimReportingYear ||--o{ FactPatientPopulation : identifies
    DimHealthCenter ||--o{ FactPatientObservation : identifies
    DimReportingYear ||--o{ FactPatientObservation : identifies
    DimPatientMeasure ||--o{ FactPatientObservation : defines
```

The two patient fact structures share conformed dimensions.

They must not be joined directly at their unrestricted physical grains for analytical aggregation.

### 23.3 Fact Boundaries

The annual population fact provides a stable authoritative population interface.

The observation fact preserves detailed patient source measures and their associated reporting conditions.

The measure dimension defines the analytical meaning and permitted behavior of individual observations.

---

## 24. FactPatientPopulation — Logical Design

### 24.1 Business Purpose

FactPatientPopulation provides authoritative annual patient population measures for each reporting organization.

It supports the Patients domain and subsequent cross-domain reporting.

### 24.2 Declared Grain

One record per reporting organization per reporting year.

### 24.3 Logical Business Attributes

| Attribute | Purpose |
|---|---|
| HealthCenterKey | Existing organization dimension reference |
| ReportingYearKey | Existing reporting-year dimension reference |
| ReportedMalePatients | Authoritative reported male population |
| ReportedFemalePatients | Authoritative reported female population |
| TotalReportedPatients | Authoritative annual patient population |
| PopulationReportingStatus | Availability of the authoritative population |
| Source lineage | Traceability to the supporting Table3A source record |

These are logical attributes rather than finalized physical column specifications.

The physical design will determine whether the total population is persisted, computed or exposed through a governed reporting interface.

### 24.4 Expected Initial Population

| Attribute | Expected Result |
|---|---:|
| Reporting year | 2025 |
| Reporting organizations | 1,356 |
| Expected organization-year fact records | 1,356 |
| Organizations with available population totals | 1,356 |

### 24.5 Integrity Requirements

The implementation must enforce:

- Unique organization-year grain.
- Valid organization dimension relationships.
- Valid reporting-year relationships.
- Source lineage.
- Nonnegative patient counts.
- Consistent authoritative population calculations.
- Explicit population availability.

---

## 25. FactPatientObservation — Logical Design

### 25.1 Business Purpose

FactPatientObservation provides a reusable structure for detailed patient source observations.

It accommodates demographic categories, patient characteristics, reported totals and supporting source measures without requiring a separate fact table for each subject.

### 25.2 Declared Grain

One record per reporting organization, reporting year and governed source measure.

### 25.3 Logical Attributes

| Attribute | Purpose |
|---|---|
| HealthCenterKey | Organization dimension reference |
| ReportingYearKey | Reporting-year dimension reference |
| PatientMeasureKey | Governed source measure reference |
| NumericValue | Typed numeric source observation |
| OriginalSourceValue or token reference | Original source representation |
| ValueStatus | Original source reporting condition |
| ReportingApplicability | Applicability of the source measure |
| Source lineage | Traceability to source worksheet, record and field |

The physical implementation will establish the final storage strategy for descriptive source values and source lineage.

### 25.4 Source Observation Coverage

The accepted primary source inventory contains:

- 291 non-identifier source fields.
- 1,356 reporting organizations.
- 394,596 source observations.

These counts establish the source-to-target reconciliation baseline.

The exact expected physical observation fact row count will depend on the approved treatment of descriptive fields and the final source measure inventory.

All source observations must remain accounted for, whether represented in the observation fact or another explicitly documented source-preserving structure.

### 25.5 Observation Integrity

The implementation must prevent:

- Duplicate organization-year-measure records.
- Unresolved organization or reporting-year keys.
- Unresolved source measure references.
- Loss of source field identity.
- Loss of source reporting status.
- Conversion of unavailable values to zero.
- Aggregation across incompatible measure families.

### 25.6 Reported Total Preservation

Reported totals and detailed source observations may coexist within the observation structure.

Their hierarchy roles must remain distinguishable.

Where authoritative population totals are represented in both patient fact structures, the reporting architecture must establish one authoritative business interface and validate consistency between representations.

---

## 26. DimPatientMeasure — Logical Design

### 26.1 Business Purpose

DimPatientMeasure centralizes source measure identity, semantic interpretation and analytical hierarchy metadata.

It enables governed category-based reporting without embedding every source category directly into individual reporting calculations.

### 26.2 Logical Metadata Attributes

| Attribute | Purpose |
|---|---|
| PatientMeasureKey | Surrogate measure identifier |
| SourceWorksheet | Original UDS worksheet |
| SourceFieldCode | Original UDS field code |
| SourceDescription | Original UDS field description |
| MeasureFamily | Primary analytical subject |
| MeasureCategory | Governed business category |
| MeasureSubcategory | Detailed analytical category |
| SourceAgeCategory | Original reported age category |
| AnalyticalAgeGroup | Approved analytical age grouping |
| SexCategory | Applicable reported sex classification |
| InsuranceAgeCategory | Applicable insurance age population |
| UnitOfMeasure | Patients, member months or descriptive information |
| HierarchyRole | Detail, subtotal, total or subset |
| AggregationGroup | Approved compatible aggregation family |
| ReportingApplicability | Source reporting requirement |
| SortOrder | Business presentation order |

Additional physical metadata may be introduced where necessary to enforce approved hierarchy and aggregation behavior.

### 26.3 Source Measure Identity

Source field identity must include its worksheet context.

Source column suffixes must not be interpreted independently of the source worksheet and field description.

The physical design must establish a unique measure identity and account for future source definition changes without requiring historical expansion in Version 1.0.

### 26.4 Hierarchy Metadata

The measure dimension must distinguish:

- Mutually exclusive detail categories.
- Reported subtotals.
- Reported totals.
- Nested subsets.
- Overlapping population categories.
- Independent classification axes.

Hierarchy metadata must support approved reporting paths rather than unrestricted summation.

### 26.5 Source Measure Versus Business Metric

A source measure represents an original UDS field.

A business metric represents an approved analytical definition.

The two concepts are not interchangeable.

One business metric may require multiple source measures, and one source measure may support multiple business metrics.

The 46 business metric definitions must remain governed through the centralized metric dictionary.

---

## 27. Member-Month Measure Treatment

### 27.1 Source Capability

Table4 includes member-month measures associated with reported payment arrangements.

These observations represent member months rather than individual patient counts.

### 27.2 Approved Treatment

Member-month measures will remain source-preserved and semantically distinct.

They are not included in the authoritative patient population calculation.

They are not primary Patients dashboard metrics.

### 27.3 Aggregation Protection

Member-month observations must not be aggregated with patient counts.

The measure dimension must distinguish their unit of measure and compatible aggregation family.

Future financial or operational use requires an independently defined business metric.

---

## 28. Analytical Reporting Design

### 28.1 Reporting Interface

The Patients domain will extend the existing dedicated reporting schema.

The reporting interface will expose curated business measures rather than unrestricted warehouse observations.

Final reporting view names, contract identifiers, field inventories and physical implementations remain pending.

### 28.2 Required Reporting Capabilities

| Reporting Capability | Required Grain |
|---|---|
| Authoritative patient population | Organization-year |
| Patient demographic distribution | Organization-year-category |
| Income and poverty distribution | Organization-year-category |
| Insurance distribution | Organization-year-category and applicable age group |
| Special population reporting | Organization-year-population category |
| Metric availability reporting | Organization-year-metric or source measure |
| Executive population summary | Reporting year and approved organization filters |

### 28.3 Reporting Contract Requirements

Each reporting contract must establish:

- Declared reporting grain.
- Business metric identifiers.
- Approved field inventory.
- Source dependencies.
- Aggregation behavior.
- Availability requirements.
- Denominator requirements.
- Disclosure protections.
- Validation criteria.

### 28.4 Geographic Reporting

Patient measures may be grouped by approved organization geography attributes.

Organization geography represents the reporting organization's recorded location.

It does not establish patient residence, patient travel patterns or service site utilization.

Geographic labels must communicate this distinction.

### 28.5 Site-Level Reporting Restriction

Patient counts must not be distributed across associated service sites.

Joining an organization patient population to multiple service site records would duplicate organization-level patient measures.

Site-level patient reporting requires independently supported source data.

---

## 29. Executive Dashboard Analytical Design

### 29.1 Approved Dashboard Position

The Patients domain will occupy the Patients analytical section within the approved platform navigation.

The overall dashboard structure remains:

- Executive Overview.
- Organizations.
- Sites.
- Patients.
- Staff.
- Quality.
- Finance.

### 29.2 Proposed Primary KPI Presentation

| KPI | Supporting Metric |
|---|---|
| Total Reported Patients | PAT-001 |
| Patients Under 18 | PAT-006 with approved pediatric grouping |
| Uninsured Patients | PAT-026 |
| Patients at or Below 100% FPL | PAT-019 |

KPI publication remains subject to metric availability and disclosure validation.

An unavailable or partial KPI must not be presented as a complete count.

### 29.3 Approved Analytical Sections

| Analytical Section | Supporting Metrics |
|---|---|
| Population overview | PAT-001–PAT-005 |
| Age and sex distribution | PAT-006–PAT-009 |
| Race and ethnicity | PAT-010–PAT-015 |
| Language-related needs | PAT-016–PAT-017 |
| Economic vulnerability | PAT-018–PAT-024 |
| Insurance coverage | PAT-025–PAT-034 |
| Special populations | PAT-035–PAT-040 |
| Availability and disclosure | PAT-041–PAT-046 |

### 29.4 Visual Presentation Principles

The dashboard should support:

- Clear distinction between counts and percentages.
- Chronological age category ordering.
- Governed demographic hierarchies.
- Explicit unknown demographic categories.
- Income coverage alongside poverty percentages.
- Insurance distribution availability.
- Separate special population measures.
- Transparent partial-result and suppression indicators.

The dashboard must not imply that unavailable source values equal zero.

### 29.5 Filtering Requirements

Approved filter concepts include:

- Reporting year.
- Reporting organization.
- Organization geography.
- Funding program.
- Applicable analytical categories.

Funding program classifications may overlap.

Funding program filter selections must not duplicate organization patient populations.

Filtering must preserve disclosure requirements.

### 29.6 Design Boundary

The approved dashboard analytical sections establish business presentation requirements.

Final visual styling, layout dimensions, interactions and Power BI implementation remain subject to subsequent semantic model and dashboard development.

---

## 30. Executive Review Indicators

| Review Indicator | Business Purpose | Supporting Metrics |
|---|---|---|
| Economic vulnerability | Inform affordability and financial assistance planning | PAT-019–PAT-024 |
| Uninsured population | Inform enrollment and access support planning | PAT-026–PAT-027 |
| Pediatric population | Inform pediatric and school-based service planning | PAT-006–PAT-007 |
| Older adult population | Inform age-related service planning | PAT-006–PAT-007 |
| Language assistance needs | Inform interpreter and communication planning | PAT-016–PAT-017 |
| Special population composition | Inform targeted program planning | PAT-035–PAT-040 |
| Availability and disclosure limitations | Communicate analytical interpretation boundaries | PAT-041–PAT-046 |

These indicators are descriptive.

The Patients domain does not establish arbitrary high-risk or low-risk classifications.

Population characteristics may support further operational review when integrated with validated workforce, service and financial information.

---

## 31. Physical Implementation Requirements

### 31.1 Raw Layer

The raw layer must preserve:

- Original source worksheet identity.
- Original organization identifiers.
- Original source field codes.
- Original source values.
- Original source row references.
- Reporting year.
- Load batch lineage.

The raw layer must not replace source suppression tokens with typed numeric values.

### 31.2 Staging Layer

The staging layer must establish:

- Valid organization identity.
- Source field metadata.
- Typed numeric values.
- Descriptive field handling.
- Source value status.
- Reporting applicability.
- Source-to-target lineage.
- Source observation uniqueness.

Transformation rules must preserve the distinction between reported zero and unavailable source values.

### 31.3 Dimensional Warehouse

The warehouse implementation must:

- Reuse existing conformed dimensions.
- Enforce approved fact grains.
- Establish governed measure metadata.
- Preserve source reporting status.
- Maintain authoritative patient population consistency.
- Preserve compatible units and hierarchy roles.
- Support repeat execution without unintended duplicate records.

### 31.4 Reporting Layer

The reporting layer must:

- Implement approved business metric definitions.
- Enforce aligned denominator calculations.
- Distinguish complete, partial and unavailable results.
- Prevent aggregation across incompatible source measures.
- Preserve disclosure protections.
- Reconcile reporting outputs to validated warehouse measures.

---

## 32. Planned Validation Framework

### 32.1 Structural Validation

| Validation Area | Required Outcome |
|---|---|
| Primary worksheet ingestion | All 4,068 source records accounted for |
| Source field inventory | All 291 non-identifier fields accounted for |
| Source observation inventory | All 394,596 observations accounted for |
| Organization integration | No unresolved valid organization references |
| Reporting-year integration | No unresolved reporting-year references |
| Fact grain | No duplicate approved business keys |
| Measure metadata | No unresolved source measure references |
| Source lineage | No unexplained source-to-target lineage discrepancies |

### 32.2 Source Value Validation

| Validation Area | Required Outcome |
|---|---|
| Reported numeric values | Reconcile to accepted source baseline |
| Explicit zeros | Preserve all valid reported zeros |
| Unentered values | Preserve original source interpretation |
| Patient suppression | Preserve original source interpretation |
| Confidential suppression | Correctly classify applicable source tokens |
| Descriptive values | Preserve according to expected source field type |
| Invalid numeric values | Identify and govern without silent conversion |

### 32.3 Business Metric Validation

Validation must establish:

- Authoritative population calculation consistency.
- Complete age-group calculation requirements.
- Race and ethnicity hierarchy integrity.
- Known-income denominator correctness.
- Poverty percentage calculation correctness.
- Insurance primary category integrity.
- Dual-eligible subset protection.
- Special population metric correctness.
- Metric-specific organization coverage.
- Complete, partial and unavailable result classification.

### 32.4 Joint Availability Validation

Implementation validation must establish exact organization-level availability for derived metrics requiring multiple source components.

The accepted field-level availability assessment will serve as a supporting baseline.

It will not be treated as evidence of joint metric availability.

### 32.5 Controlled Business Rule Scenarios

The implementation should include controlled scenarios covering:

| Scenario | Expected Behavior |
|---|---|
| All required values reported | Complete result, subject to disclosure requirements |
| Explicitly reported zero | Preserve numeric zero |
| Required value not entered | Complete result unavailable |
| Required patient count suppressed | Complete result unavailable; no reconstruction |
| Confidential value suppressed | Complete result unavailable; preserve protection |
| Mixed unavailable conditions | Preserve applicable reporting classifications |
| Zero denominator | Percentage unavailable |
| Parent and child categories selected | Prevent duplicate aggregation |
| Overlapping special populations selected | Prevent unsupported distinct patient total |
| Dual-eligible and Medicare categories selected | Prevent duplicate insurance population count |
| Partial reporting population | Use aligned eligible numerator and denominator |
| Incompatible measure units selected | Prevent invalid aggregation |
| Organization associated with multiple sites | Prevent patient population duplication |
| Non-applicable source measure | Preserve applicability independently of source value status |

The exact formal validation check identifiers will be established during implementation.

### 32.6 Disclosure Validation

Disclosure validation must assess:

- Direct suppression preservation.
- Complementary category calculations.
- Parent-child hierarchy exposure.
- Filter-based reconstruction.
- Partial aggregate publication.
- Drilldown and drillthrough behavior.
- Export behavior.

SQL-level validation alone does not establish complete Power BI disclosure protection.

### 32.7 Repeat Execution Validation

Subsequent implementation must validate:

- Repeat ingestion behavior.
- Repeat transformation behavior.
- Warehouse key and record stability.
- Reporting deployment stability.
- Absence of unintended duplicate records.
- Consistent results when source inputs remain unchanged.

---

## 33. Accepted Analytical Limitations

| Limitation | Design Implication |
|---|---|
| Single reporting year | Historical population trends remain unsupported |
| Organization-level reporting | Site-level patient allocation is prohibited |
| Aggregated source counts | Individual patient analysis is unsupported |
| Potential cross-organization overlap | Network-wide distinct patient counts cannot be established |
| Incomplete numeric source availability | Derived metrics require explicit availability evaluation |
| Patient privacy suppression | Protected values must remain undisclosed |
| Nested demographic hierarchies | Parent and child categories must not be combined indiscriminately |
| Overlapping special populations | Combined distinct special population counts are unsupported |
| Mixed measure units | Patient counts and member months must remain separate |
| Award-specific reporting | Applicability must be evaluated independently |
| Organization geography | Patient residence and service area coverage cannot be inferred |
| Field-level profiling | Exact joint metric availability remains pending |
| Supplemental population sources | Ingestion remains deferred |
| No external community data | Unmet community demand cannot be established |
| Design-stage disclosure governance | Downstream disclosure protection remains unvalidated |

These limitations are accepted for progression into physical implementation.

---

## 34. Design Decisions and Approval Register

| Decision Area | Status |
|---|---|
| Six executive business questions | Approved |
| Seven analytical metric groups | Approved |
| Forty-six business metric definitions | Approved |
| Source-to-metric mappings | Approved |
| Eight analytical age groups | Approved |
| Race and ethnicity hierarchies | Approved |
| Income and poverty hierarchy | Approved |
| Insurance hierarchy and dual eligibility treatment | Approved |
| Known-income denominator requirements | Approved |
| Authoritative patient population denominator requirements | Approved |
| PAT-AGR-001 through PAT-AGR-012 | Approved |
| Complete, partial and unavailable metric classifications | Approved |
| Two-fact dimensional architecture | Approved |
| Governed patient measure dimension | Approved |
| ADR-021 through ADR-034 | Approved |
| Member-month reporting as secondary scope | Approved |
| Supplemental population ingestion deferral | Approved |
| Joint metric coverage validation during implementation | Approved |
| Dashboard analytical sections | Approved |

Approval date: December 13, 2026.

---

## 35. Design Acceptance

### 35.1 Acceptance Criteria

| Design Acceptance Criterion | Result |
|---|---|
| Source profiling foundation accepted | PASS |
| Executive business questions established | PASS |
| Business metric inventory defined | PASS |
| Source-to-metric mappings established | PASS |
| Authoritative population measure established | PASS |
| Analytical category hierarchies established | PASS |
| Denominator requirements established | PASS |
| Aggregation requirements established | PASS |
| Source availability limitations assessed | PASS |
| Suppression governance incorporated | PASS |
| Logical dimensional architecture established | PASS |
| Architectural decisions approved | PASS |
| Physical implementation boundaries established | PASS |
| Accepted limitations documented | PASS |

### 35.2 Final Design Acceptance Record

| Attribute | Value |
|---|---|
| Domain | Patients |
| Reporting Year | 2025 |
| Executive Business Questions | 6 |
| Analytical Metric Groups | 7 |
| Business Metric Definitions | 46 |
| Analytical Age Groups | 8 |
| Patient Aggregation Standards | 12 |
| Patients Architecture Decisions | 14 |
| Logical Fact Additions | 2 |
| Logical Dimension Additions | 1 |
| Final Analytical Design Acceptance | APPROVED |
| Physical Implementation Acceptance | Pending |

### 35.3 Acceptance Statement

The Patients analytical domain design satisfies the established design requirements for progression into physical implementation.

The approved design preserves the original UDS source semantics, establishes governed business metric definitions and provides a reusable dimensional architecture.

Physical implementation, metric coverage validation and downstream disclosure protection remain pending.

---

## 36. Transition to Physical Implementation

### 36.1 Next Implementation Activity

The next activity is raw layer physical design and ingestion preparation for the three approved primary patient worksheets.

The physical design must establish:

- Raw table inventory.
- Source column preservation strategy.
- SQL data types.
- Technical metadata and lineage requirements.
- Ingestion batch behavior.
- Repeat execution requirements.
- Raw load validation criteria.

No additional exploratory source profiling is required within the approved scope.

### 36.2 Implementation Lifecycle

| Activity | Status |
|---|---|
| Source capability assessment | Complete |
| Source profiling | Complete |
| Source profiling documentation | Complete |
| Executive business requirements | Approved |
| Business metric inventory | Approved |
| Source-to-metric mapping | Approved |
| Logical dimensional architecture | Approved |
| Analytical domain design documentation | Prepared |
| Raw physical design | Next |
| Raw ingestion | Pending |
| Raw validation | Pending |
| Staging and transformation | Pending |
| Dimensional warehouse extension | Pending |
| Reporting contract design and implementation | Pending |
| Final Patients domain validation | Pending |
| Patients implementation documentation | Pending |

### 36.3 Scope Protection

Implementation must remain focused on delivering the approved Version 1.0 Patients domain.

Additional source datasets, supplemental population ingestion, historical expansion and unsupported analytical capabilities remain deferred.

Physical implementation decisions must prioritize the minimum practical architecture required to satisfy the approved business requirements.

---

## 37. Completion Statement

The Patients analytical domain design establishes the business, semantic and architectural foundation for the first UDS analytical domain expansion.

Six executive business questions and 46 business metric definitions have been approved.

The original UDS source fields have been mapped to governed analytical categories, population measures and supporting calculations.

Eight analytical age groups, demographic hierarchies, income classifications and primary insurance categories have been established.

The design incorporates 12 patient aggregation standards and 14 approved architectural decisions.

A simplified dimensional architecture consisting of two patient fact structures and one governed measure dimension has been approved.

Existing organization and reporting-year dimensions will be reused.

Source reporting conventions, privacy suppression, reporting applicability and metric-specific availability remain integral to the design.

The Patients domain is approved to proceed into physical implementation.

---

## 38. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| 1.0 | December 13, 2026 | Beline Vital | Initial approved Patients analytical design, business metric dictionary, source mappings, category hierarchies, aggregation standards, disclosure requirements and logical dimensional architecture |

---

**End of Document**
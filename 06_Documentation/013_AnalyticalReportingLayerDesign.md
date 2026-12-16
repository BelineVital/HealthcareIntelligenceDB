# Healthcare Intelligence Platform
## Analytical Reporting Layer Design

---

## 1. Document Control

| Attribute | Value |
|---|---|
| Document ID | HIP-DOC-013 |
| Document Name | Analytical Reporting Layer Design |
| Project | Healthcare Intelligence Platform |
| Author | Beline Vital |
| Created Date | December 12, 2026 |
| Version | 1.0 |
| Project Phase | Phase 05 — Analytical Reporting Layer |
| Product Version | 1.0 |
| Design Status | Approved |
| Implementation Status | Pending |
| Data Source | HRSA Uniform Data System (UDS) |
| Reporting Year | 2025 |
| Database | HealthcareIntelligenceDB |
| Database Platform | Microsoft SQL Server |
| Reporting Schema | rpt |

---

## 2. Purpose

This document establishes the analytical reporting architecture, reporting view contracts, business metric definitions, aggregation standards and validation requirements for the Healthcare Intelligence Platform.

The analytical reporting layer serves as a governed interface between the dimensional warehouse and downstream analytical applications.

Its primary purpose is to translate technically structured warehouse data into consistent, reusable and business-oriented reporting datasets that support healthcare operational analysis and executive decision-making.

The design establishes foundational reporting capabilities for Organizations and Sites while providing reusable standards for the subsequent implementation of Patients, Staff, Services, Quality and Finance.

---

## 3. Product Vision

### 3.1 Mission Statement

Enable healthcare leaders to make informed, evidence-based decisions about resource allocation, operational performance, healthcare accessibility and community impact through integrated organizational, operational, clinical, financial and population-level intelligence.

### 3.2 Product Objectives

The Healthcare Intelligence Platform is intended to:

- Provide a consolidated view of the reported healthcare network.
- Support strategic investment and resource allocation decisions.
- Identify organizational performance and reporting concerns.
- Evaluate healthcare service delivery infrastructure.
- Support workforce and service planning.
- Evaluate reported clinical quality and population health outcomes.
- Assess organizational financial sustainability.
- Establish consistent and defensible business metric definitions.
- Deliver a completed, documented and demonstrable portfolio product.

The platform supports leadership decision-making through transparent analytical evidence. It does not independently prescribe operational, clinical or investment decisions.

---

## 4. Version 1.0 Scope

### 4.1 Approved Product Scope

Version 1.0 scope was approved on December 12, 2026.

The approved scope includes:

1. Use the existing 2025 HRSA UDS workbook as the exclusive source of data.
2. Support seven executive decision areas where source data permits.
3. Deliver an Executive Overview and six supporting analytical sections.
4. Preserve organization-level, site-level and other applicable analytical grains.
5. Implement transparent and documented executive review indicators.
6. Complete ingestion, transformation, modeling, reporting and validation for required UDS analytical domains.
7. Defer external data integration and historical trend expansion.
8. Publish a completed and documented portfolio product.

### 4.2 In-Scope Analytical Domains

| Domain | Analytical Focus |
|---|---|
| Organizations | Organizational footprint, funding classifications and organizational characteristics |
| Sites | Geographic distribution, service delivery infrastructure and operational availability |
| Patients | Reported patient populations, demographics and population characteristics |
| Staff | Workforce composition, staffing levels, service delivery and productivity |
| Quality | Clinical quality measures, preventive care and reported health outcomes |
| Finance | Revenue, expenses, costs and financial sustainability |

Service delivery and utilization measures will be incorporated into the applicable Staff, Patients and Quality analytical sections.

### 4.3 Out-of-Scope Capabilities

The following capabilities are deferred until after Version 1.0 publication:

- External Census and American Community Survey integration.
- External population growth projections.
- External healthcare shortage and underserved area datasets.
- Transportation network and patient travel time analysis.
- External competitor and healthcare market intelligence.
- Clinical and operational system integration.
- Historical reporting year expansion.
- Predictive demand forecasting.
- Automated strategic investment recommendations.
- Facility-level clinical or financial attribution unsupported by source data.
- Composite executive risk scoring without validated methodology.

The existence of additional source data or potential analytical capabilities does not automatically expand the approved product scope.

### 4.4 Scope Management

Proposed enhancements must be evaluated against the approved Version 1.0 business requirements.

Enhancements that do not contribute to the approved product deliverables will be deferred to a subsequent product version.

The objective of scope management is to deliver a complete and usable product before introducing additional data sources or analytical capabilities.

---

## 5. Executive Decision Framework

The platform will support seven executive decision areas.

These decision areas establish the business purpose of the analytical domains and guide the selection of required source data, reporting metrics and executive review indicators.

### 5.1 Executive Decision Area Inventory

| Decision ID | Decision Area | Executive Question |
|---|---|---|
| ED-001 | Strategic Investment | Where should leadership investigate opening, expanding, modernizing or adding services? |
| ED-002 | Healthcare Access | Where might reported service availability indicate potential access concerns? |
| ED-003 | Service Line Strategy | Which reported service lines warrant expansion or further evaluation? |
| ED-004 | Workforce Investment | Where should workforce resources and recruitment efforts be evaluated? |
| ED-005 | Executive Intervention | Which reporting organizations meet defined executive review criteria? |
| ED-006 | Community Health | What do reported clinical outcomes indicate about the health of populations served? |
| ED-007 | Network Sustainability | Which reporting organizations warrant further financial or operational sustainability review? |

### 5.2 Decision Area Data Dependencies

| Decision Area | Organizations | Sites | Patients | Staff and Services | Quality | Finance |
|---|---|---|---|---|---|---|
| ED-001 | Yes | Yes | Yes | Yes | Yes | Yes |
| ED-002 | — | Yes | Yes | Yes | — | — |
| ED-003 | — | Yes | Yes | Yes | Yes | — |
| ED-004 | — | Yes | Yes | Yes | — | — |
| ED-005 | Yes | Yes | — | Yes | Yes | Yes |
| ED-006 | — | — | Yes | Yes | Yes | — |
| ED-007 | Yes | Yes | — | Yes | — | Yes |

The dependency matrix represents conceptual analytical relationships. It does not establish that every desired decision indicator is available within the source workbook.

### 5.3 Source-Constrained Decision Support

Executive decision indicators must reflect the analytical grain and availability of the underlying UDS data.

| Desired Analytical Capability | Version 1.0 Interpretation |
|---|---|
| Facility utilization | Organization-level utilization unless site-level activity is explicitly available |
| Community growth | Historical growth unavailable within a single reporting year |
| Unmet demand | Potential demand indicators rather than directly measured unmet need |
| Provider shortages | Reported workforce characteristics and ratios evaluated against documented criteria |
| Missing services | Services not reported by an organization |
| Healthcare access gaps | Potential service availability and geographic coverage concerns |
| Facility financial vulnerability | Organization-level financial vulnerability |
| Improving health outcomes | Current reporting year performance and peer comparisons |
| Community impact | Reported patient reach and clinical outcomes |
| Investment returns | Reported financial performance unless investment-specific information is available |

Organization-level measures must not be attributed to individual service sites without a validated source relationship.

The platform must distinguish observed conditions, analytical indicators and potential areas requiring further investigation.

---

## 6. Product Navigation Architecture

Version 1.0 will contain one executive landing page and six supporting analytical sections.

### 6.1 Executive Overview

The Executive Overview will consolidate applicable cross-domain indicators and identify reporting organizations meeting documented executive review criteria.

Its purpose is to provide leadership with a high-level understanding of the healthcare network and areas warranting further investigation.

### 6.2 Analytical Sections

| Section | Primary Business Question |
|---|---|
| Organizations | What does the reported healthcare network look like? |
| Sites | Where and how is care reportedly delivered? |
| Patients | Who are the populations being served? |
| Staff | What workforce and service delivery capabilities are reported? |
| Quality | How effectively is care being delivered according to reported measures? |
| Finance | What does reported financial performance indicate about organizational sustainability? |

The seven executive decision areas do not require seven independent decision-specific dashboards.

The analytical sections provide supporting evidence for the executive decision framework.

Detailed dashboard layouts, visual standards, navigation behavior and semantic model implementation will be addressed during subsequent project phases.

---

## 7. Revised Project Delivery Roadmap

The project roadmap has been revised to support delivery of the complete UDS-based Version 1.0 product.

Previously completed technical implementation and documentation remain valid.

### 7.1 Project Phases

| Phase | Description | Status |
|---|---|---|
| 01 | Foundation and Environment Setup | Complete |
| 02 | Raw Ingestion and Source Profiling — Organizations and Sites | Complete |
| 03 | Staging and Transformation — Organizations and Sites | Complete |
| 04 | Dimensional Modeling — Organizations and Sites | Technically Complete |
| 05 | Analytical Reporting Architecture and Foundational Views | In Progress |
| 05B | Remaining UDS Analytical Domain Implementation | Pending |
| 06 | Integrated Power BI Semantic Model | Pending |
| 07 | Executive Dashboard and Analytical Sections | Pending |
| 08 | Documentation and Portfolio Publication | Pending |

Phase 05B was approved as an additional implementation milestone to preserve existing phase numbering and completed documentation.

### 7.2 Phase 05B Implementation Lifecycle

Each remaining required UDS analytical module will follow the established engineering lifecycle:

1. Source profiling.
2. Raw ingestion.
3. Staging and transformation.
4. Dimensional modeling.
5. Analytical reporting.
6. Validation and reconciliation.
7. Documentation and acceptance.

### 7.3 Preliminary UDS Implementation Inventory

| Module | Candidate Worksheets |
|---|---|
| Organizations | HealthCenterInfo |
| Sites | HealthCenterSiteInfo |
| Patient Demographics | Table3A, Table3B, Table4 |
| Patient Geography | HealthCenterZipCodes |
| Staffing and Utilization | Table5, Workforce |
| Services and Diagnoses | Table6A |
| Clinical Quality | Table6B, Table6BClinicalmeasures |
| Clinical Outcomes | Table7_1, Table7_2, Table7Clinicalmeasures |
| Financial Costs | Table8A |
| Financial Revenue | Table9D, Table9E |

The worksheet inventory represents preliminary implementation candidates.

Final worksheet selection requires verification of source fields, reporting grains, measure definitions, overlapping populations and business requirement alignment.

Special population worksheets and other supporting worksheets will be evaluated only where required to support approved business requirements.

Not all worksheets contained in the source workbook are required for Version 1.0.

---

## 8. Architectural Decisions

The following architectural decisions were approved on December 12, 2026.

### ADR-014 — Dedicated Reporting Schema

**Decision:** Establish a dedicated SQL Server schema named `rpt`.

**Rationale:** Separate business-facing reporting objects from raw ingestion, staging, audit and dimensional warehouse structures.

**Implication:** Reporting consumers will access governed analytical datasets through explicitly defined reporting interfaces.

**Status:** Approved.

### ADR-015 — View-Based Reporting Interface

**Decision:** Implement the initial analytical reporting layer using SQL views.

**Rationale:** Provide reusable reporting interfaces without introducing unnecessary materialized data structures or additional data synchronization processes.

**Implication:** Reporting results will reflect the underlying warehouse state at query execution time.

Performance optimization and materialization may be evaluated if demonstrated requirements justify them.

**Status:** Approved.

### ADR-016 — Explicit Reporting Grains

**Decision:** Define and document the analytical grain of every reporting view.

**Rationale:** Prevent ambiguous record interpretation, incorrect joins and duplicated measures.

**Implication:** Every reporting view must have an approved contract specifying what one record represents.

**Status:** Approved.

### ADR-017 — Grain-Safe Cross-Domain Aggregation

**Decision:** Aggregate separate business processes to a compatible analytical grain before combining their measures.

**Rationale:** Prevent fact-to-fact fanout, duplicated measures and incorrect analytical results.

**Implication:** Organization-level and site-level measures must not be combined through uncontrolled detail-level joins.

**Status:** Approved.

### ADR-018 — Centralized Business Metric Dictionary

**Decision:** Maintain a centralized business metric dictionary across all analytical domains.

**Rationale:** Establish consistent metric definitions, calculations, aggregation behavior and interpretation.

**Implication:** SQL and Power BI implementations must conform to approved business metric definitions.

**Status:** Approved.

### ADR-019 — Transparent Executive Review Indicators

**Decision:** Implement independently defined and documented executive review indicators rather than arbitrary composite risk scores.

**Rationale:** Improve analytical transparency, reproducibility and executive confidence.

**Implication:** Every executive review indicator must have documented source dependencies, calculation logic, evaluation criteria and limitations.

**Status:** Approved.

### ADR-020 — Explicit Missing and Zero-Value Handling

**Decision:** Preserve distinctions between reported zero values, missing values, unknown classifications and not-applicable conditions.

**Rationale:** Prevent misleading analytical interpretations and incorrect reporting completeness calculations.

**Implication:** Reporting transformations must not indiscriminately replace missing measures with zero.

**Status:** Approved.

### ADR-021 — UDS-Only Version 1.0 Scope

**Decision:** Use the existing 2025 HRSA UDS workbook as the exclusive Version 1.0 data source.

**Rationale:** Establish a controlled product scope and prioritize completion before external data expansion.

**Implication:** Unsupported analytical capabilities must be documented as limitations or deferred enhancements.

**Status:** Approved.

---

## 9. Analytical Reporting Architecture

### 9.1 Database Layer Responsibilities

| Schema | Responsibility |
|---|---|
| raw | Preserve original source records and ingestion metadata |
| stg | Standardize, transform and validate source records |
| audit | Preserve documented audit decisions and exclusion records |
| dw | Maintain dimensional analytical structures |
| rpt | Expose governed business-facing analytical datasets |

The analytical reporting layer will consume validated dimensional warehouse objects.

Business-facing reporting views will not bypass the dimensional warehouse to retrieve unvalidated raw or staging records.

### 9.2 Logical Data Flow

```text
HRSA UDS Source Workbook
            |
            v
       Raw Layer
            |
            v
      Staging Layer <----> Audit Controls
            |
            v
  Dimensional Warehouse
            |
            v
 Analytical Reporting Layer
            |
            v
  Power BI Semantic Model
            |
            v
Healthcare Intelligence Platform
```

### 9.3 Foundational Reporting Dependencies

```text
dw.FactHealthCenterAnnual
dw.DimHealthCenter
dw.DimReportingYear
            |
            v
RPT-001: vw_HealthCenterAnnual


dw.FactSiteOperations
dw.DimServiceSite
dw.DimHealthCenter
dw.DimReportingYear
            |
            v
RPT-002: vw_SiteOperations


RPT-001                 RPT-002
   |                       |
   |                Site Aggregation
   |               Organization / Year
   |                       |
   +------- LEFT JOIN -----+
               |
               v
RPT-003: vw_HealthCenterOperationsSummary
               |
               v
RPT-004: vw_ReportingYearSummary
```

### 9.4 SQL and Semantic Model Responsibilities

| Responsibility | SQL Reporting Layer | Power BI Semantic Model |
|---|---|---|
| Validated dimension joins | Yes | — |
| Business-oriented field names | Yes | — |
| Standardized classifications | Yes | — |
| Reusable reporting datasets | Yes | — |
| Grain-safe pre-aggregation | Yes | — |
| Data completeness indicators | Yes | — |
| Model relationships | — | Yes |
| Filter-responsive calculations | — | Yes |
| Interactive ratios and percentages | — | Yes |
| Dynamic peer comparisons | — | Yes |
| Dashboard presentation | — | Yes |

The centralized metric dictionary governs calculation definitions across both implementation layers.

---

## 10. Reporting View Contract Standards

Each reporting view must have a documented contract containing:

- Reporting View ID.
- SQL object name.
- Business purpose.
- Analytical grain.
- Source dependencies.
- Join strategy.
- Field inventory.
- Supported business metrics.
- Aggregation rules.
- Null-handling requirements.
- Validation criteria.
- Known limitations.
- Intended consumers.

### 10.1 Reporting View Inventory

| View ID | View Name | Grain | Expected 2025 Records | Proposed Fields |
|---|---|---|---:|---:|
| RPT-001 | rpt.vw_HealthCenterAnnual | Organization/year | 1,356 | 17 |
| RPT-002 | rpt.vw_SiteOperations | Retained site record | 16,661 | 25 |
| RPT-003 | rpt.vw_HealthCenterOperationsSummary | Organization/year | 1,356 | 29 |
| RPT-004 | rpt.vw_ReportingYearSummary | Reporting year | 1 | 15 |

Field inventories represent approved logical reporting contracts.

Physical source column mappings, data types and precision requirements must be verified against the implemented warehouse before SQL deployment.

---

## 11. RPT-001 — Health Center Annual

### 11.1 Contract Overview

| Attribute | Definition |
|---|---|
| Reporting View ID | RPT-001 |
| SQL Object | rpt.vw_HealthCenterAnnual |
| View Classification | Detail |
| Analytical Grain | One reporting organization per reporting year |
| Expected 2025 Records | 1,356 |
| Proposed Field Count | 17 |
| Contract Status | Approved |

### 11.2 Business Purpose

Provide a standardized organization-level reporting dataset describing reporting health center organizations, headquarters geography, funding classifications and organizational characteristics.

### 11.3 Source Dependencies

- dw.FactHealthCenterAnnual
- dw.DimHealthCenter
- dw.DimReportingYear

### 11.4 Join Strategy

The annual health center fact will serve as the driving dataset.

Applicable dimensions will be joined using warehouse surrogate keys.

Dimension joins must preserve all validated annual organization records without introducing duplicates.

### 11.5 Field Inventory

| Field | Classification |
|---|---|
| HealthCenterKey | Model relationship |
| ReportingYearKey | Model relationship |
| ReportingYear | Time |
| BHCMISID | Business identifier |
| GrantNumber | Business identifier |
| HealthCenterName | Organization |
| HealthCenterStreetAddress | Geography |
| HealthCenterOtherAddress | Geography |
| HealthCenterCity | Geography |
| HealthCenterState | Geography |
| HealthCenterZIPCode | Geography |
| UrbanRuralFlag | Classification |
| FundingCHC | Funding indicator |
| FundingMSAW | Funding indicator |
| FundingHP | Funding indicator |
| FundingRPH | Funding indicator |
| HealthCenterCount | Additive measure |

### 11.6 Supported Metrics

- MET-001 — Reporting Organization Count.
- MET-005 — CHC-Funded Organization Count.
- MET-006 — MSAW-Funded Organization Count.
- MET-007 — HP-Funded Organization Count.
- MET-008 — RPH-Funded Organization Count.

### 11.7 Contract Rules

- Each organization/year combination must appear exactly once.
- HealthCenterCount must represent one reporting organization record.
- Funding indicators must preserve their source meaning.
- Unknown funding classifications must not be converted to confirmed negative classifications.
- Funding categories may overlap.
- Headquarters geography must remain distinguishable from site geography.

### 11.8 Excluded Fields

Project director contact information and administrative contact fields are excluded from the initial reporting contract because they do not support the approved analytical requirements.

### 11.9 Validation Requirements

- Expected 2025 record count: 1,356.
- No duplicate organization/year records.
- No records lost through dimension joins.
- Organization counts reconcile to the annual warehouse fact.
- Funding classification totals reconcile to validated warehouse results.
- Reporting attributes reconcile to their applicable dimensions.

### 11.10 Known Limitations

The view describes reporting organizations rather than individual healthcare facilities.

Funding indicators do not establish funding amounts or financial performance.

### 11.11 Intended Consumers

- Organizations analytical section.
- Executive Overview.
- Organization-level reporting modules.
- RPT-003 organization operations summary.

---

## 12. RPT-002 — Site Operations

### 12.1 Contract Overview

| Attribute | Definition |
|---|---|
| Reporting View ID | RPT-002 |
| SQL Object | rpt.vw_SiteOperations |
| View Classification | Detail |
| Analytical Grain | One retained site reporting record |
| Expected 2025 Records | 16,661 |
| Proposed Field Count | 25 |
| Contract Status | Approved |

### 12.2 Business Purpose

Provide a standardized reporting dataset describing reported service site locations, operational characteristics, operating schedules and reporting completeness.

### 12.3 Source Dependencies

- dw.FactSiteOperations
- dw.DimServiceSite
- dw.DimHealthCenter
- dw.DimReportingYear

### 12.4 Join Strategy

The site operations fact will serve as the driving dataset.

Applicable dimensions will be joined using warehouse surrogate keys.

The parent organization and reporting year relationships must remain consistent with validated warehouse relationships.

### 12.5 Field Inventory

| Field | Classification |
|---|---|
| SiteOperationsKey | Reporting record identifier |
| ServiceSiteKey | Model relationship |
| HealthCenterKey | Model relationship |
| ReportingYearKey | Model relationship |
| ReportingYear | Time |
| BHCMISID | Parent organization identifier |
| HealthCenterName | Parent organization |
| SiteName | Site description |
| SiteType | Classification |
| SiteStatus | Classification |
| LocationType | Classification |
| LocationSetting | Classification |
| OperationalSchedule | Classification |
| CalendarSchedule | Classification |
| ServiceAreaPopulation | Classification |
| SiteOperatedBy | Classification |
| SiteStreetAddress | Geography |
| SiteCity | Geography |
| SiteState | Geography |
| SiteZIPCode | Geography |
| TotalWeeklyHoursOfOperation | Operational measure |
| SiteRecordCount | Additive measure |
| ReportedHoursCount | Additive indicator |
| MissingHoursCount | Additive indicator |
| DataAsof | Source reporting timestamp |

ReportedHoursCount and MissingHoursCount are logical reporting aliases. Their physical warehouse mappings or equivalent derivations will be verified during implementation.

### 12.6 Supported Metrics

- MET-002 — Reported Site Count.
- MET-009 — Total Reported Weekly Operating Hours.
- MET-010 — Average Reported Weekly Operating Hours.
- MET-011 — Site Records With Reported Operating Hours.
- MET-012 — Site Records Missing Operating Hours.
- MET-013 — Operating Hours Reporting Completeness.
- MET-017 — Site Records Missing State Information.

### 12.7 Contract Rules

- Each retained site reporting record must appear exactly once.
- SiteRecordCount must represent one retained reporting record.
- Excluded duplicate source records must not be reintroduced.
- Reported zero operating hours must remain distinguishable from missing operating hours.
- Site status must remain available for analytical filtering.
- No implicit operational status exclusions are permitted.
- Source reporting timestamps must preserve their documented meaning.

### 12.8 Excluded Fields

Mailing addresses and Medicaid administrative identifiers are excluded from the initial reporting contract because they do not currently support approved analytical requirements.

### 12.9 Validation Requirements

- Expected 2025 record count: 16,661.
- No duplicate SiteOperationsKey values.
- No unresolved dimension relationships.
- No reintroduced excluded source duplicates.
- Total reported weekly operating hours: 645,721.29.
- Site records with reported hours: 16,658.
- Site records missing hours: 3.
- Invalid operating hours: 0.

### 12.10 Known Limitations

A retained site reporting record does not necessarily represent a uniquely identifiable physical facility.

Persistent site identity across reporting years has not been established.

Reported operating hours do not establish appointment availability, patient utilization, staffing capacity or actual hours worked.

### 12.11 Intended Consumers

- Sites analytical section.
- Geographic distribution analysis.
- Operational availability analysis.
- RPT-003 organization operations summary.

---

## 13. RPT-003 — Health Center Operations Summary

### 13.1 Contract Overview

| Attribute | Definition |
|---|---|
| Reporting View ID | RPT-003 |
| SQL Object | rpt.vw_HealthCenterOperationsSummary |
| View Classification | Summary |
| Analytical Grain | One reporting organization per reporting year |
| Expected 2025 Records | 1,356 |
| Proposed Field Count | 29 |
| Contract Status | Approved |

### 13.2 Business Purpose

Provide an integrated organization-level reporting dataset describing organizational footprint, associated site records, geographic distribution, reported operating hours and reporting completeness.

### 13.3 Source Dependencies

- rpt.vw_HealthCenterAnnual
- rpt.vw_SiteOperations

### 13.4 Join Strategy

Site reporting records must first be aggregated by:

- HealthCenterKey.
- ReportingYearKey.

The aggregated site measures will then be left joined to the annual organization reporting dataset using the corresponding keys.

The annual organization reporting dataset must remain the driving dataset.

This strategy prevents organization-level measure duplication and preserves organizations without associated site records.

### 13.5 Field Inventory

RPT-003 retains all 17 fields defined in RPT-001 and introduces the following 12 fields.

| Field | Definition |
|---|---|
| ReportedSiteCount | Number of associated retained site records |
| HasAssociatedSites | Indicator for one or more associated site records |
| HasNoAssociatedSites | Indicator for no associated site records |
| DistinctSiteStateCount | Number of distinct nonmissing reported site state codes |
| IsMultiStateOrganization | Confirmed multi-state classification |
| MissingSiteStateCount | Number of associated site records missing state information |
| TotalReportedWeeklyHours | Sum of reported weekly operating hours |
| AverageReportedWeeklyHours | Average among site records with reported hours |
| ReportedHoursCount | Number of associated site records with reported hours |
| MissingHoursCount | Number of associated site records missing hours |
| HoursReportingCompletenessPct | Percentage of associated site records with reported hours |
| HasMissingOperatingHours | Indicator for one or more associated site records missing hours |

### 13.6 Supported Metrics

RPT-003 supports MET-001 through MET-017 at their applicable analytical grains and aggregation levels.

### 13.7 Organization Association Rules

HasAssociatedSites is defined as:

- 1 when ReportedSiteCount is greater than zero.
- 0 when ReportedSiteCount equals zero.

HasNoAssociatedSites is defined as:

- 1 when ReportedSiteCount equals zero.
- 0 when ReportedSiteCount is greater than zero.

These indicators are mutually exclusive for each reporting organization/year record.

### 13.8 Operating Hours Null-Handling Rules

| Reporting Condition | Site Count | Reported Hours Count | Missing Hours Count | Total Hours | Average Hours | Completeness |
|---|---:|---:|---:|---|---|---|
| All hours reported | Greater than 0 | Site count | 0 | Reported sum | Calculated | 100% |
| Some hours missing | Greater than 0 | Greater than 0 | Greater than 0 | Reported sum | Calculated | Between 0% and 100% |
| All hours missing | Greater than 0 | 0 | Site count | NULL | NULL | 0% |
| No associated sites | 0 | 0 | 0 | NULL | NULL | NULL |
| All reported hours equal zero | Greater than 0 | Site count | 0 | 0 | 0 | 100% |

Organizations without associated site records must not be classified as having missing site operating hours.

HasMissingOperatingHours equals 1 when MissingHoursCount is greater than zero and 0 otherwise.

### 13.9 Geographic Classification Rules

DistinctSiteStateCount represents the number of distinct nonmissing site state codes associated with an organization/year.

MissingSiteStateCount represents the number of associated site records without a reported state code.

IsMultiStateOrganization must follow the following evaluation rules in the stated order.

| Condition | Indicator | Interpretation |
|---|---|---|
| No associated site records | NULL | Not applicable |
| Two or more distinct known state codes | 1 | Confirmed multi-state footprint |
| Fewer than two known state codes and one or more missing state values | NULL | Unknown |
| Exactly one known state code and no missing state values | 0 | Confirmed single-state footprint |
| No known state codes | NULL | Unknown |

The classification reflects reported state or jurisdiction codes rather than independently verified geographic boundaries.

### 13.10 Validation Requirements

- Expected 2025 record count: 1,356.
- No duplicate organization/year records.
- Organizations with associated site records: 1,352.
- Organizations without associated site records: 4.
- Total associated site records: 16,661.
- Funding classification totals remain unchanged.
- Operating hours totals and counts reconcile to RPT-002.
- Missing and not-applicable conditions conform to the approved contract.
- Geographic indicators reconcile to independently calculated source results.

### 13.11 Known Limitations

The summary describes reported organizational footprint and operational availability.

It does not establish actual service areas, market penetration, patient demand, clinical capacity or facility-level utilization.

### 13.12 Intended Consumers

- Organizations analytical section.
- Executive Overview.
- Organization-level footprint comparisons.
- Future cross-domain executive indicators.
- RPT-004 annual reporting summary.

---

## 14. RPT-004 — Reporting Year Summary

### 14.1 Contract Overview

| Attribute | Definition |
|---|---|
| Reporting View ID | RPT-004 |
| SQL Object | rpt.vw_ReportingYearSummary |
| View Classification | Summary |
| Analytical Grain | One record per reporting year represented in RPT-003 |
| Expected 2025 Records | 1 |
| Proposed Field Count | 15 |
| Contract Status | Approved |

### 14.2 Business Purpose

Provide a consolidated annual reporting baseline for executive reporting, reconciliation and reporting layer quality assurance.

### 14.3 Source Dependency

- rpt.vw_HealthCenterOperationsSummary

### 14.4 Field Inventory

| Field | Expected 2025 Value |
|---|---:|
| ReportingYearKey | Warehouse surrogate key |
| ReportingYear | 2025 |
| ReportingOrganizationCount | 1,356 |
| OrganizationsWithSitesCount | 1,352 |
| OrganizationsWithoutSitesCount | 4 |
| CHCFundedOrganizationCount | 1,290 |
| MSAWFundedOrganizationCount | 174 |
| HPFundedOrganizationCount | 298 |
| RPHFundedOrganizationCount | 106 |
| ReportedSiteCount | 16,661 |
| TotalReportedWeeklyHours | 645,721.29 |
| AverageReportedWeeklyHours | 38.763434 |
| ReportedHoursCount | 16,658 |
| MissingHoursCount | 3 |
| HoursReportingCompletenessPct | 99.982% |

### 14.5 Supported Metrics

RPT-004 supports MET-001 through MET-013.

### 14.6 Aggregation Rules

The annual summary must aggregate additive metric components and recalculate non-additive measures.

AverageReportedWeeklyHours must be calculated using total reported weekly operating hours divided by the total number of site records with reported hours.

HoursReportingCompletenessPct must be calculated using the total number of site records with reported hours divided by the total number of reported site records, multiplied by 100.

Organization-level averages and percentages must not be directly averaged to produce network-level results.

### 14.7 Validation Requirements

- One record for reporting year 2025.
- All organization counts reconcile to RPT-001 and RPT-003.
- All site counts reconcile to RPT-002 and RPT-003.
- Funding classification totals reconcile to validated warehouse results.
- Operating hours totals reconcile to validated warehouse results.
- Average and percentage measures are independently recalculated.

### 14.8 Known Limitations

The annual reporting summary does not contain organization-level or site-level analytical detail.

It cannot independently support dynamic organization, site, funding or geographic filtering.

Its final role within the Power BI semantic model will be determined during Phase 06.

### 14.9 Intended Consumers

- Annual executive reporting baseline.
- SQL reconciliation.
- Reporting layer validation.
- Portfolio demonstration and documentation.

---

## 15. Reporting Field Standards

### 15.1 Naming Conventions

| Field Category | Convention | Example |
|---|---|---|
| Surrogate keys | Key suffix | HealthCenterKey |
| Business identifiers | Recognizable source identifier | BHCMISID |
| Counts | Count suffix | ReportedSiteCount |
| Boolean indicators | Is or Has prefix | HasAssociatedSites |
| Total measures | Total prefix | TotalReportedWeeklyHours |
| Average measures | Average prefix | AverageReportedWeeklyHours |
| Percentages | Pct suffix | HoursReportingCompletenessPct |
| Source timestamps | Preserve source meaning | DataAsof |

Established source field names may be retained where they are recognizable and consistent with approved reporting contracts.

### 15.2 Percentage Representation

SQL reporting fields ending in Pct will represent percentages on a scale of 0 through 100.

Power BI measures may use decimal ratios with native percentage formatting.

Percentage conversions must be applied consistently to prevent double scaling.

### 15.3 Technical Field Exposure

Technical keys required for reporting relationships will remain available in applicable reporting views.

These keys should be hidden from ordinary business users within the semantic model where appropriate.

Raw record identifiers, ingestion batch identifiers and other technical ingestion metadata will remain accessible through the underlying warehouse and audit structures.

### 15.4 Data Type and Precision Standards

Reporting fields must preserve appropriate source precision and analytical meaning.

- Business identifiers must retain significant leading zeros.
- Counts must use appropriate integer data types.
- Financial and operational decimal measures must retain appropriate precision.
- Ratios and percentages must use explicit decimal calculations.
- Division by zero must be handled explicitly.
- Intermediate calculations must not introduce unnecessary rounding.
- Source timestamps must preserve applicable temporal information.

Physical data types and numeric precision will be finalized during implementation.

---

## 16. Business Metric Governance

### 16.1 Metric Documentation Standard

Each governed business metric must include:

- Metric ID.
- Business name.
- Business definition.
- Business purpose.
- Authoritative source.
- Calculation logic.
- Analytical grain.
- Unit of measurement.
- Aggregation behavior.
- Null-handling requirements.
- Applicable reporting views.
- Validation baseline.
- Known limitations.

Metric identifiers will be assigned sequentially across the platform.

Existing metric identifiers must not be reassigned to unrelated metrics.

### 16.2 Aggregation Classifications

**Additive Metrics**

Measures that may be summed across compatible, nonoverlapping reporting records within their supported analytical scope.

**Non-Additive Metrics**

Measures that must be recalculated from underlying components or distinct observations.

Examples include averages, ratios, percentages and distinct geographic counts.

**Semi-Additive Metrics**

Measures that may be aggregated across certain dimensions but not others.

Annual organization counts, site snapshot counts and reported weekly operating hours must not be aggregated across reporting years as though they represent unique entities or cumulative annual activity.

### 16.3 Baseline Status Definitions

| Status | Definition |
|---|---|
| Established | Supported by completed warehouse validation or a direct calculation from validated warehouse results |
| Pending | Requires independent calculation and validation during reporting implementation |
| Validated | Reporting layer implementation has passed the applicable acceptance checks |

Established warehouse baselines do not represent completed reporting layer validation.

---

## 17. Foundational Business Metric Dictionary

### MET-001 — Reporting Organization Count

| Attribute | Definition |
|---|---|
| Business Definition | Number of reporting health center organizations within the selected reporting year |
| Business Purpose | Establish organizational footprint |
| Source | dw.FactHealthCenterAnnual |
| Calculation | SUM(HealthCenterCount) |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within reporting year; semi-additive across time |
| Null Handling | Required count indicator |
| Reporting Views | RPT-001, RPT-003, RPT-004 |
| 2025 Baseline | 1,356 |
| Baseline Status | Established |
| Limitation | Counts reporting organizations rather than individual healthcare facilities |

### MET-002 — Reported Site Count

| Attribute | Definition |
|---|---|
| Business Definition | Number of retained site reporting records after validated duplicate exclusions |
| Business Purpose | Establish reported service delivery footprint |
| Source | dw.FactSiteOperations |
| Calculation | SUM(SiteRecordCount) or equivalent aggregated site count |
| Grain | Retained site reporting record |
| Unit | Site record count |
| Aggregation | Additive within reporting year; semi-additive across time |
| Null Handling | Required count indicator |
| Reporting Views | RPT-002, RPT-003, RPT-004 |
| 2025 Baseline | 16,661 |
| Baseline Status | Established |
| Limitation | Does not establish the number of uniquely identifiable physical facilities |

### MET-003 — Organizations With Associated Sites

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with at least one associated retained site record |
| Business Purpose | Evaluate reported organization-to-site coverage |
| Source | Annual organization and site operations facts |
| Calculation | SUM(HasAssociatedSites) |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within reporting year |
| Null Handling | Organizations without associated sites contribute zero |
| Reporting Views | RPT-003, RPT-004 |
| 2025 Baseline | 1,352 |
| Baseline Status | Established — Derived |
| Limitation | Does not establish whether all organizational locations were reported |

### MET-004 — Organizations Without Associated Sites

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations without associated retained site records |
| Business Purpose | Identify organization-to-site reporting gaps |
| Source | Annual organization and site operations facts |
| Calculation | SUM(HasNoAssociatedSites) |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within reporting year |
| Null Handling | Organizations with associated sites contribute zero |
| Reporting Views | RPT-003, RPT-004 |
| 2025 Baseline | 4 |
| Baseline Status | Established |
| Limitation | Does not establish that an organization has no facilities or delivers no care |

### MET-005 — CHC-Funded Organization Count

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with confirmed Community Health Center funding classification |
| Business Purpose | Evaluate CHC program representation |
| Source | dw.FactHealthCenterAnnual |
| Calculation | Count organization records where FundingCHC equals 1 |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within classification and reporting year |
| Null Handling | Count confirmed positive indicators only |
| Reporting Views | RPT-001, RPT-003, RPT-004 |
| 2025 Baseline | 1,290 |
| Baseline Status | Established |
| Limitation | Funding classification does not establish funding amount |

### MET-006 — MSAW-Funded Organization Count

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with confirmed Migrant and Seasonal Agricultural Workers funding classification |
| Business Purpose | Evaluate MSAW program representation |
| Source | dw.FactHealthCenterAnnual |
| Calculation | Count organization records where FundingMSAW equals 1 |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within classification and reporting year |
| Null Handling | Count confirmed positive indicators only |
| Reporting Views | RPT-001, RPT-003, RPT-004 |
| 2025 Baseline | 174 |
| Baseline Status | Established |
| Limitation | Funding classification does not establish funding amount or exclusive population served |

### MET-007 — HP-Funded Organization Count

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with confirmed Health Care for the Homeless funding classification |
| Business Purpose | Evaluate HP program representation |
| Source | dw.FactHealthCenterAnnual |
| Calculation | Count organization records where FundingHP equals 1 |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within classification and reporting year |
| Null Handling | Count confirmed positive indicators only |
| Reporting Views | RPT-001, RPT-003, RPT-004 |
| 2025 Baseline | 298 |
| Baseline Status | Established |
| Limitation | Funding classification does not establish funding amount or exclusive population served |

### MET-008 — RPH-Funded Organization Count

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with confirmed Public Housing funding classification |
| Business Purpose | Evaluate RPH program representation |
| Source | dw.FactHealthCenterAnnual |
| Calculation | Count organization records where FundingRPH equals 1 |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within classification and reporting year |
| Null Handling | Count confirmed positive indicators only |
| Reporting Views | RPT-001, RPT-003, RPT-004 |
| 2025 Baseline | 106 |
| Baseline Status | Established |
| Limitation | Funding classification does not establish funding amount or exclusive population served |

### MET-009 — Total Reported Weekly Operating Hours

| Attribute | Definition |
|---|---|
| Business Definition | Combined reported weekly operating hours across selected retained site records |
| Business Purpose | Evaluate reported operational availability |
| Source | dw.FactSiteOperations |
| Calculation | SUM(TotalWeeklyHoursOfOperation) |
| Grain | Retained site reporting record |
| Unit | Hours per week |
| Aggregation | Additive across nonoverlapping site records within reporting year |
| Null Handling | Exclude missing observations; return NULL when no reported observations exist; preserve reported zeros |
| Reporting Views | RPT-002, RPT-003, RPT-004 |
| 2025 Baseline | 645,721.29 |
| Baseline Status | Established |
| Limitation | Does not measure provider hours, appointment capacity or annual operating hours |

### MET-010 — Average Reported Weekly Operating Hours

| Attribute | Definition |
|---|---|
| Business Definition | Average weekly operating hours among site records with reported hours |
| Business Purpose | Compare reported operational availability |
| Source | dw.FactSiteOperations |
| Calculation | Total reported weekly hours divided by ReportedHoursCount |
| Grain | Retained site reporting record, aggregated to selected scope |
| Unit | Weekly hours per site record |
| Aggregation | Non-additive |
| Null Handling | Return NULL when denominator equals zero; include reported zero-hour observations |
| Reporting Views | RPT-002, RPT-003, RPT-004 |
| 2025 Baseline | Approximately 38.763434 |
| Baseline Status | Established |
| Limitation | Does not measure utilization, appointment availability or productivity |

### MET-011 — Site Records With Reported Operating Hours

| Attribute | Definition |
|---|---|
| Business Definition | Retained site records containing a valid reported operating hours value |
| Business Purpose | Establish the reported operating hours observation count |
| Source | dw.FactSiteOperations |
| Calculation | SUM(ReportedHoursCount) |
| Grain | Retained site reporting record |
| Unit | Site record count |
| Aggregation | Additive within reporting year |
| Null Handling | Nonmissing validated values, including zero, qualify as reported |
| Reporting Views | RPT-002, RPT-003, RPT-004 |
| 2025 Baseline | 16,658 |
| Baseline Status | Established |
| Limitation | Reporting completeness does not establish source accuracy |

### MET-012 — Site Records Missing Operating Hours

| Attribute | Definition |
|---|---|
| Business Definition | Retained site records without a reported operating hours value |
| Business Purpose | Identify incomplete operational reporting |
| Source | dw.FactSiteOperations |
| Calculation | SUM(MissingHoursCount) |
| Grain | Retained site reporting record |
| Unit | Site record count |
| Aggregation | Additive within reporting year |
| Null Handling | NULL operating hours qualify as missing; organizations without sites contribute zero missing site records |
| Reporting Views | RPT-002, RPT-003, RPT-004 |
| 2025 Baseline | 3 |
| Baseline Status | Established |
| Limitation | Missing operating hours do not imply site closure |

### MET-013 — Operating Hours Reporting Completeness

| Attribute | Definition |
|---|---|
| Business Definition | Percentage of retained site records containing reported operating hours |
| Business Purpose | Evaluate operational reporting completeness |
| Source | dw.FactSiteOperations |
| Calculation | ReportedHoursCount divided by ReportedSiteCount, multiplied by 100 |
| Grain | Retained site reporting record, aggregated to selected scope |
| Unit | Percentage |
| Aggregation | Non-additive |
| Null Handling | Return NULL when no site records exist |
| Reporting Views | RPT-002 components; RPT-003 and RPT-004 calculated values |
| 2025 Baseline | Approximately 99.982% |
| Baseline Status | Established |
| Limitation | Measures reporting completeness rather than operational performance |

### MET-014 — Organizations With Missing Operating Hours

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with at least one associated site record missing operating hours |
| Business Purpose | Identify organizations requiring operational reporting completeness review |
| Source | dw.FactSiteOperations summarized by organization/year |
| Calculation | SUM(HasMissingOperatingHours) |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within reporting year |
| Null Handling | Organizations without associated site records contribute zero to this indicator |
| Reporting Views | RPT-003 |
| 2025 Baseline | Pending |
| Baseline Status | Pending |
| Limitation | Indicates incomplete reporting rather than inadequate operating schedules |

### MET-015 — Distinct Reported Site States

| Attribute | Definition |
|---|---|
| Business Definition | Number of distinct nonmissing site state codes associated with an organization |
| Business Purpose | Evaluate reported geographic footprint |
| Source | dw.DimServiceSite and dw.FactSiteOperations |
| Calculation | COUNT DISTINCT of nonmissing SiteState values by organization/year |
| Grain | Organization/year |
| Unit | Distinct state or jurisdiction code count |
| Aggregation | Non-additive |
| Null Handling | Exclude missing state codes; return zero when no known state codes exist |
| Reporting Views | RPT-003 |
| 2025 Baseline | Pending — Organization-level distribution |
| Baseline Status | Pending |
| Limitation | Observed state codes may include territories or other reported jurisdictions |

### MET-016 — Organizations With Multi-State Footprints

| Attribute | Definition |
|---|---|
| Business Definition | Reporting organizations with confirmed associated site records in two or more distinct state codes |
| Business Purpose | Identify organizations with geographically distributed reported footprints |
| Source | dw.DimServiceSite and dw.FactSiteOperations |
| Calculation | Count organization/year records where IsMultiStateOrganization equals 1 |
| Grain | Organization/year |
| Unit | Organization count |
| Aggregation | Additive within reporting year |
| Null Handling | Count confirmed positive classifications only; preserve unknown classifications |
| Reporting Views | RPT-003 |
| 2025 Baseline | Pending |
| Baseline Status | Pending |
| Limitation | Does not establish actual service areas, market penetration or cross-state patient travel |

### MET-017 — Site Records Missing State Information

| Attribute | Definition |
|---|---|
| Business Definition | Retained site records without a reported state code |
| Business Purpose | Evaluate geographic reporting completeness |
| Source | dw.DimServiceSite and dw.FactSiteOperations |
| Calculation | Count site records with missing SiteState values or SUM(MissingSiteStateCount) |
| Grain | Retained site reporting record |
| Unit | Site record count |
| Aggregation | Additive within reporting year |
| Null Handling | Count missing state values; organizations without site records contribute zero |
| Reporting Views | RPT-002 derived; RPT-003 aggregated |
| 2025 Baseline | Pending |
| Baseline Status | Pending |
| Limitation | Does not establish the accuracy of nonmissing geographic information |

---

## 18. Aggregation and Filtering Standards

The following governance rules apply to all analytical reporting modules.

| Rule ID | Governance Standard |
|---|---|
| AGR-001 | Preserve the documented grain of each metric. |
| AGR-002 | Aggregate separate business processes to a compatible grain before combining their measures. |
| AGR-003 | Recalculate averages using underlying totals and denominators. |
| AGR-004 | Recalculate percentages within the applicable filter context. |
| AGR-005 | Never sum overlapping funding classifications to obtain unique organization counts. |
| AGR-006 | Never sum organization-level distinct state counts to obtain network-wide distinct state counts. |
| AGR-007 | Preserve distinctions between zero, missing, unknown and not applicable. |
| AGR-008 | Do not silently exclude records based on operational status or classification. |
| AGR-009 | Distinguish headquarters geography from site geography. |
| AGR-010 | Do not aggregate annual snapshot metrics across reporting years as though they represent unique entities. |
| AGR-011 | Do not expose duplicate representations of the same metric as independently additive measures. |
| AGR-012 | Round for presentation rather than during intermediate calculations. |

### 18.1 Filter Context

Metrics must be evaluated within the analytical scope supported by their source grain.

Organization-level metrics must not automatically inherit site-level filters unless the semantic model implements an explicit and validated organization-selection relationship.

Organization summaries containing pre-aggregated site measures cannot independently respond to detailed site-level filters.

Detailed site reporting views must be used when evaluating site-level characteristics, operating schedules or site geography.

### 18.2 Funding Classification Aggregation

Funding classifications are overlapping indicators.

The combined total of individual funding classifications may exceed the number of reporting organizations.

The sum of funding classification counts must not be interpreted as a distinct organization count.

### 18.3 Weighted Average Calculation

Average reported weekly operating hours must be calculated as:

```text
Total Reported Weekly Operating Hours
------------------------------------
Site Records With Reported Hours
```

Previously calculated organization averages must not be averaged directly to calculate the network average.

### 18.4 Reporting Completeness Calculation

Operating hours reporting completeness must be calculated as:

```text
Site Records With Reported Hours
-------------------------------- x 100
      Total Reported Sites
```

The denominator includes all applicable retained site records, including records missing operating hours.

---

## 19. Established Analytical Baseline

The following values were established through Phase 04 warehouse validation or derived directly from validated results.

| Metric ID | Business Metric | 2025 Baseline |
|---|---|---:|
| MET-001 | Reporting organizations | 1,356 |
| MET-002 | Reported site records | 16,661 |
| MET-003 | Organizations with associated sites | 1,352 |
| MET-004 | Organizations without associated sites | 4 |
| MET-005 | CHC-funded organizations | 1,290 |
| MET-006 | MSAW-funded organizations | 174 |
| MET-007 | HP-funded organizations | 298 |
| MET-008 | RPH-funded organizations | 106 |
| MET-009 | Total reported weekly operating hours | 645,721.29 |
| MET-010 | Average reported weekly operating hours | 38.763434 |
| MET-011 | Site records with reported operating hours | 16,658 |
| MET-012 | Site records missing operating hours | 3 |
| MET-013 | Operating hours reporting completeness | 99.982% |
| MET-014 | Organizations with missing operating hours | Pending |
| MET-015 | Distinct reported site states | Pending |
| MET-016 | Organizations with multi-state footprints | Pending |
| MET-017 | Site records missing state information | Pending |

### 19.1 Baseline Inventory

| Classification | Count |
|---|---:|
| Governed foundational metrics | 17 |
| Established baselines | 13 |
| Pending baselines | 4 |

The established baselines will serve as acceptance references during reporting layer validation.

### 19.2 Organization Reconciliation

```text
Organizations With Associated Sites       1,352
Organizations Without Associated Sites        4
                                         -----
Total Reporting Organizations             1,356
```

### 19.3 Operating Hours Reconciliation

```text
Site Records With Reported Hours         16,658
Site Records Missing Hours                    3
                                         ------
Total Reported Site Records              16,661
```

### 19.4 Funding Classification Reconciliation

```text
CHC Funding Classification                1,290
MSAW Funding Classification                 174
HP Funding Classification                   298
RPH Funding Classification                  106
                                          -----
Total Funding Classification Assignments  1,868
```

The combined funding classification total exceeds the organization count because funding classifications may overlap.

### 19.5 Average Operating Hours Reconciliation

```text
645,721.29 / 16,658 = 38.763434 approximately
```

### 19.6 Operating Hours Completeness Reconciliation

```text
(16,658 / 16,661) x 100 = 99.982% approximately
```

---

## 20. Executive Review Indicator Standards

Executive review indicators will identify reporting organizations meeting explicitly defined analytical review criteria.

These indicators will be implemented after the applicable UDS analytical domains have been validated.

### 20.1 Indicator Requirements

Each executive review indicator must document:

- Unique indicator identifier.
- Business purpose.
- Applicable reporting grain.
- Source dependencies.
- Evaluation criteria.
- Threshold or comparison methodology.
- Missing-data handling.
- Supporting business metrics.
- Interpretation.
- Known limitations.
- Validation requirements.

### 20.2 Potential Review Categories

| Category | Intended Analytical Focus |
|---|---|
| Operational Availability | Reported operational characteristics warranting investigation |
| Workforce | Reported staffing and workforce indicators |
| Clinical Quality | Reported clinical performance concerns |
| Financial Sustainability | Reported financial performance concerns |
| Reporting Completeness | Missing or incomplete analytical information |

The categories are conceptual. Specific thresholds and indicator definitions have not yet been established.

### 20.3 Interpretation Standards

An executive review indicator represents a condition warranting further evaluation.

It does not independently establish operational failure, clinical deficiency, financial distress or inadequate community impact.

Data quality indicators must remain distinguishable from operational performance indicators.

Organizations may meet multiple executive review criteria.

The number of organizations meeting any review criterion must be calculated as a distinct organization count rather than the sum of overlapping indicator categories.

### 20.4 Implementation Dependency

The integrated executive review reporting interface is deferred until Phase 05B has established the required patient, workforce, service, quality and financial analytical datasets.

---

## 21. Reporting Layer Validation Strategy

### 21.1 Validation Objectives

Reporting layer validation will establish that:

- Reporting views preserve approved analytical grains.
- Reporting outputs reconcile to validated warehouse records.
- Dimension joins do not introduce record loss or duplication.
- Summary views preserve required organization records.
- Metric calculations conform to approved definitions.
- Missing and not-applicable conditions are represented correctly.
- Reporting results remain consistent across repeated execution against unchanged warehouse data.

### 21.2 Acceptance Categories

| Category | Acceptance Requirement |
|---|---|
| Physical deployment | Reporting schema and all four views are created successfully |
| Contract compliance | Reporting fields conform to approved logical contracts |
| Record counts | All reporting views match expected 2025 record counts |
| Grain integrity | No unexpected duplicate reporting records |
| Referential integrity | No reporting records lost through dimension joins |
| Attribute reconciliation | Exposed reporting attributes match their authoritative warehouse values |
| Organization preservation | All four organizations without associated sites remain represented |
| Funding reconciliation | All four funding classification totals match validated warehouse results |
| Operating hours reconciliation | Totals, averages and counts match validated warehouse results |
| Missing-data handling | Zero, missing, unknown and not-applicable conditions remain distinguishable |
| Geographic indicators | New geographic metrics reconcile to independently calculated results |
| Cross-view reconciliation | Detail and summary views produce consistent metric totals |
| Deployment repeatability | Repeated deployment does not introduce unintended structural changes |
| Reporting consistency | Unchanged warehouse data produces consistent reporting results |

### 21.3 Independent Validation

Reporting metrics must be validated against independently calculated warehouse results where practical.

A summary view must not be considered correct solely because it agrees with another view that uses the same potentially incorrect calculation.

Validation must include direct warehouse reconciliation, record-level checks and applicable mathematical consistency checks.

### 21.4 Null-Handling Validation

Validation must evaluate the following reporting conditions:

- Organizations without associated site records.
- Site records with missing operating hours.
- Reported zero operating hours.
- Organizations with all operating hours missing.
- Organizations with partially missing operating hours.
- Organizations with incomplete site geography.
- Organizations with confirmed multi-state footprints.
- Organizations with confirmed single-state footprints.

Where a condition is not represented in the actual 2025 dataset, its absence must be documented.

Controlled, nonpersistent test cases may be used to validate the applicable business rule without modifying authoritative warehouse records.

### 21.5 Pending Metric Baselines

The following metrics require independent baseline establishment:

- MET-014 — Organizations With Missing Operating Hours.
- MET-015 — Distinct Reported Site States.
- MET-016 — Organizations With Multi-State Footprints.
- MET-017 — Site Records Missing State Information.

MET-015 requires validation of organization-level distinct state counts rather than a single summed network total.

### 21.6 Repeatability Requirements

Because reporting objects are implemented as SQL views, warehouse insert-idempotency testing is not applicable to the reporting views themselves.

Reporting layer repeatability testing will evaluate:

- Successful repeated deployment.
- Consistent reporting object definitions.
- Consistent record counts.
- Consistent metric results.
- No unintended changes to underlying warehouse data.

### 21.7 Formal Acceptance Evidence

Formal reporting validation identifiers, execution results and supporting evidence will be established during implementation.

Design approval does not constitute technical implementation acceptance.

---

## 22. Implementation Plan

Phase 05 implementation will proceed in the following sequence.

| Step | Implementation Activity | Status |
|---|---|---|
| 01 | Approve Version 1.0 product scope | Complete |
| 02 | Define executive decision areas | Complete |
| 03 | Approve product navigation | Complete |
| 04 | Approve revised project roadmap | Complete |
| 05 | Approve reporting architectural decisions | Complete |
| 06 | Approve reporting view contracts | Complete |
| 07 | Approve foundational business metric dictionary | Complete |
| 08 | Finalize analytical reporting layer design documentation | Pending File Save |
| 09 | Verify physical warehouse metadata | Pending |
| 10 | Establish reporting schema | Pending |
| 11 | Implement organization and site detail views | Pending |
| 12 | Implement organization operations summary | Pending |
| 13 | Implement annual reporting summary | Pending |
| 14 | Establish outstanding metric baselines | Pending |
| 15 | Execute reporting layer validation | Pending |
| 16 | Document implementation and validation results | Pending |
| 17 | Complete Phase 05 closeout | Pending |

### 22.1 Implementation Prerequisites

Before SQL implementation begins, the following must be verified:

- Physical warehouse table and column names.
- Applicable surrogate key relationships.
- Source data types and nullability.
- Physical funding indicator mappings.
- Physical operating hours indicator mappings.
- Geographic field completeness and representation.
- Required decimal precision for calculated reporting measures.

### 22.2 SQL Implementation Standards

Reporting implementation scripts must:

- Use explicitly qualified database object names.
- Define reporting fields explicitly.
- Avoid SELECT * in production reporting view definitions.
- Preserve approved analytical grains.
- Use explicit join conditions.
- Implement documented null-handling rules.
- Prevent integer division in ratio calculations.
- Avoid unnecessary intermediate rounding.
- Support repeatable deployment.
- Include descriptive documentation headers.
- Avoid modifying underlying warehouse records.

### 22.3 Phase 05 Completion Criteria

Phase 05 will be considered technically complete when:

1. The reporting schema has been implemented.
2. All four foundational reporting views have been deployed.
3. Reporting view contracts have been satisfied.
4. All 17 foundational metrics have established validation results.
5. Reporting outputs reconcile to the validated dimensional warehouse.
6. Applicable repeatability checks have passed.
7. Implementation and validation documentation has been completed.

Administrative closure additionally requires completion or explicit deferral of applicable evidence archiving and project documentation updates.

---

## 23. Known Limitations and Outstanding Items

| Reference | Description | Disposition |
|---|---|---|
| LIM-001 | Version 1.0 contains one reporting year | Historical expansion deferred |
| LIM-002 | Persistent physical site identity has not been established | Retain site reporting record terminology |
| LIM-003 | Four reporting organizations have no associated site records | Preserve and disclose |
| LIM-004 | Three retained site records have missing operating hours | Preserve NULL values and completeness indicators |
| LIM-005 | Reported operating hours do not establish operational capacity or utilization | Restrict metric interpretation |
| LIM-006 | Funding classifications do not establish funding amounts | Financial reporting deferred to applicable UDS modules |
| LIM-007 | Organization-level measures cannot automatically be attributed to individual sites | Enforce grain-safe reporting |
| LIM-008 | Four foundational metric baselines remain pending | Establish during reporting implementation |
| LIM-009 | Physical reporting column mappings require verification | Complete before SQL deployment |
| LIM-010 | Remaining UDS analytical domains have not been fully implemented | Address during Phase 05B |
| LIM-011 | Executive review thresholds have not been established | Define after applicable domain validation |
| LIM-012 | Phase 04 validation evidence archiving remains outstanding | Carry forward as an administrative action |
| LIM-013 | Formal staging flagging of unresolved site conflicts remains outstanding | Retain as a documented data quality enhancement |
| LIM-014 | Geographic jurisdiction codes require profiling | Validate during reporting implementation |
| LIM-015 | Phase 04 administrative closure remains pending | Complete or explicitly defer outstanding actions |

These limitations must remain visible throughout subsequent reporting and semantic model development.

No unresolved source limitation is considered corrected solely because a reporting view has been implemented.

---

## 24. Related Documentation

| Document | Relationship |
|---|---|
| 004_RawDataProfilingFindings.md | Source profiling findings and identified source limitations |
| 008_StagingAndTransformation.md | Staging architecture, transformation rules and data quality controls |
| 009_BusinessRequirements.md | Foundational business requirements |
| 010_SourceCapabilityAssessment.md | Preliminary UDS source capability assessment |
| 011_DimensionalModelDesign.md | Approved dimensional warehouse architecture |
| 012_DimensionalImplementationAndValidation.md | Physical warehouse implementation and validation results |
| 013_AnalyticalReportingLayerDesign.md | Reporting architecture, contracts and governed metric definitions |

This document establishes the revised Version 1.0 delivery scope and reporting architecture while preserving previously completed technical documentation.

---

## 25. Phase Transition

Following completion of the foundational analytical reporting layer, the project will transition to Phase 05B.

Phase 05B will implement the remaining UDS analytical domains required to support the approved Version 1.0 product.

Each additional domain must conform to:

- Existing source preservation standards.
- Established ingestion and transformation controls.
- Approved dimensional modeling principles.
- Reporting view contract standards.
- Centralized business metric governance.
- Grain-safe aggregation requirements.
- Documented validation and acceptance criteria.
- Approved Version 1.0 scope restrictions.

The integrated Power BI semantic model will be developed after the required analytical domains have been implemented and validated.

External data expansion will remain deferred until Version 1.0 publication.

---

## 26. Design Acceptance

The following design components were approved on December 12, 2026.

| Design Component | Status |
|---|---|
| Version 1.0 product scope | Approved |
| Seven executive decision areas | Approved |
| Executive Overview and six analytical sections | Approved |
| Revised project roadmap including Phase 05B | Approved |
| ADR-014 through ADR-021 | Approved |
| RPT-001 through RPT-004 | Approved |
| Reporting field naming standards | Approved |
| Percentage representation standards | Approved |
| Geographic classification logic | Approved |
| MET-001 through MET-017 | Approved |
| AGR-001 through AGR-012 | Approved |
| Missing and not-applicable handling | Approved |
| Centralized business metric dictionary | Approved |
| Physical SQL implementation | Pending |
| Reporting layer technical validation | Pending |

Design acceptance authorizes progression to reporting layer implementation.

Technical acceptance will be documented separately following successful implementation and validation.

---

## 27. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| 1.0 | December 12, 2026 | Beline Vital | Initial analytical reporting layer design, approved Version 1.0 scope, revised delivery roadmap, architectural decisions, reporting view contracts, foundational metric dictionary and validation strategy |

---

**End of Document**
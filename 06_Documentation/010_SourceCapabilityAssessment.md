# Source Capability Assessment and Enterprise Analytical Roadmap

## 1. Assessment Overview

- **Project:** Healthcare Intelligence Platform
- **Database:** HealthcareIntelligenceDB
- **Source:** H80-2025.xlsx
- **Reporting Year:** 2025
- **Assessment Date:** December 12, 2026
- **Development Phase:** Phase 4 — Dimensional Modeling
- **Version:** 1.0
- **Status:** Preliminary source capability assessment

### Supporting Documentation

- [004_RawDataProfilingFindings.md](004_RawDataProfilingFindings.md)
- [008_StagingAndTransformation.md](008_StagingAndTransformation.md)
- [009_BusinessRequirements.md](009_BusinessRequirements.md)
- H80-2025_WorksheetInventory.csv
- H80-2025_ColumnInventory.csv
- H80-2025_HeaderConfiguration.csv

## 2. Assessment Objectives

The source capability assessment was conducted to:

- Evaluate available source data against documented business requirements.
- Identify candidate analytical subject areas and business processes.
- Establish preliminary reporting grains.
- Identify potential conformed dimensions.
- Evaluate opportunities for metadata-driven transformation.
- Identify source integration risks and analytical limitations.
- Establish an incremental implementation roadmap.
- Define the initial dimensional modeling scope.

The assessment is based on worksheet inventories, column metadata, sample values and previously validated staging data.

Additional worksheets have not undergone complete record-level profiling or transformation validation.

## 3. Source Inventory

### 3.1 Workbook Overview

| Inventory Metric | Count |
|---|---:|
| Available worksheets | 38 |
| Column inventory entries | 4,002 |
| Validated staging tables | 2 |
| Remaining worksheets requiring assessment or integration | 36 |
| Validated health center records | 1,356 |
| Validated retained site records | 16,661 |

Worksheet inventory counts may include headers, metadata and non-data rows. These counts must not be interpreted as validated business record populations.

### 3.2 Primary Analytical Sources

| Worksheet | Candidate Subject Area |
|---|---|
| HealthCenterInfo | Healthcare organization characteristics |
| HealthCenterSiteInfo | Service delivery sites and operating characteristics |
| Table3A | Patient age and sex distribution |
| Table3B | Patient demographic characteristics |
| Table4 | Selected patient characteristics |
| Table5 | Staffing and service utilization |
| Table6A | Diagnoses and services |
| Table6B | Clinical quality |
| Table6BClinicalmeasures | Clinical quality measures |
| Table7_1 | Health outcomes |
| Table7_2 | Health outcomes |
| Table7Clinicalmeasures | Clinical outcomes and demographic breakdowns |
| Table8A | Financial costs |
| Table9D | Patient-related revenue |
| Table9E | Other revenue |
| HealthCenterZipCodes | Patient geographic distribution and insurance categories |
| Workforce | Workforce development and organizational practices |
| HITInformation | Health information technology and digital engagement |
| OtherDataElements | Supplemental operational and telemedicine information |

### 3.3 Supporting Metadata and Governance Sources

| Worksheet | Candidate Architectural Role |
|---|---|
| Coversheet | Source reporting metadata and population controls |
| UIIDInfo | Reporting field dictionary and transformation metadata |
| Edits | Source reporting validation and quality findings |
| Crosswalk 2024-2025 | Reporting definition change management |

### 3.4 Funding-Population Variants

The workbook contains additional reporting worksheets associated with HP, RPH and MSAW funding populations.

These worksheets require independent assessment to establish:

- Reporting population definitions.
- Relationships to the primary reporting worksheets.
- Potential population overlap.
- Applicable reporting grains.
- Appropriate aggregation and comparison rules.

Funding-population variants must not be appended to primary reporting populations without establishing their business meaning and aggregation behavior.

## 4. Business Requirement Coverage

The source inventory was evaluated against the eight business intelligence domains established in 009_BusinessRequirements.md.

| Domain ID | Business Domain | Candidate Sources | Potential Analytical Capability |
|---|---|---|---|
| BR-001 | Facilities and Infrastructure | HealthCenterInfo, HealthCenterSiteInfo | Organization and site characteristics, operating status and service footprint |
| BR-002 | Geographic Coverage | HealthCenterSiteInfo, HealthCenterZipCodes | Facility distribution and reported patient geography |
| BR-003 | Capacity and Throughput | HealthCenterSiteInfo, Table5, Table6A | Operating hours, staffing, visits and reported services |
| BR-004 | Patient Population | Table3A, Table3B, Table4, HealthCenterZipCodes, HITInformation | Demographics, patient characteristics, insurance and community needs |
| BR-005 | Workforce and Staffing | Table5, Workforce | Staffing FTEs, utilization and workforce development practices |
| BR-006 | Clinical Quality and Outcomes | Table6A, Table6B, Table7 and clinical measure worksheets | Diagnoses, clinical measures and reported health outcomes |
| BR-007 | Financial Performance | HealthCenterInfo, Table8A, Table9D, Table9E | Funding classifications, costs and revenue |
| BR-008 | Patient Experience and Access | HITInformation, OtherDataElements, Table5 | Digital engagement, telemedicine and selected access-related indicators |

All eight business domains have identifiable candidate source coverage.

Candidate coverage does not establish complete satisfaction of business requirements.

## 5. Significant Source Discoveries

### 5.1 Reporting Metadata and UIID Definitions

The UIIDInfo worksheet contains reporting metadata associated with source reporting fields.

Identified metadata includes:

- Unique reporting field identifiers.
- Reporting table names.
- Reporting row numbers.
- Reporting row titles.
- Reporting column numbers.
- Reporting column titles.

For example, the reporting field identifier T3a_L1_Ca represents a patient demographic reporting element associated with a specific reporting row and column.

This metadata provides a potential foundation for reusable, metadata-driven transformations of wide reporting worksheets.

Before implementation, the following must be validated:

- Identifier uniqueness.
- Dictionary completeness.
- Mapping coverage across reporting worksheets.
- Reporting year applicability.
- Funding-population applicability.
- Reporting hierarchy and subtotal relationships.
- Measure data types and aggregation behavior.

The reporting dictionary must not be assumed to contain every definition required for analytical interpretation.

### 5.2 Patient Geographic Distribution

The HealthCenterZipCodes worksheet contains health center identifiers, reporting year, ZIP code information and reported patient counts by insurance category.

Potential analytical capabilities include:

- Patient distribution by reported ZIP code.
- Geographic reach of reporting health centers.
- Insurance distribution by geography.
- Geographic concentration of reported patient populations.

Patient ZIP code data must not be interpreted as an individual patient address or used to establish individual patient travel patterns.

Additional geographic and population data will be required to assess travel accessibility, population coverage and unmet healthcare demand.

### 5.3 Staffing and Workforce Intelligence

Table5 contains candidate staffing and utilization measures, including:

- Full-time equivalent staffing.
- Staffing categories.
- Clinic visits.
- Virtual visits.

The Workforce worksheet provides complementary information concerning workforce development, professional education, training and organizational practices.

The two worksheets represent different analytical subject areas and must not be treated as interchangeable.

Reported satisfaction survey practices do not establish actual employee satisfaction scores.

### 5.4 Clinical Measures and Outcomes

The clinical measure worksheets provide candidate sources for clinical quality and health outcome analysis.

Table7Clinicalmeasures includes demographic classifications and reported clinical outcome measures.

Observed source samples include estimated patient counts represented by fractional numeric values.

Transformation logic must distinguish between:

- Actual reported counts.
- Estimated counts.
- Numerators.
- Denominators.
- Reported percentages.
- Calculated analytical rates.

Clinical percentages must not be summed or averaged without evaluating their denominator definitions and aggregation requirements.

Source placeholders, including hyphens and double hyphens, require field-specific interpretation before conversion.

### 5.5 Health Information Technology and Digital Access

HITInformation and OtherDataElements provide candidate information concerning:

- Electronic health record adoption.
- Technology platforms and organizational practices.
- Electronic information exchange.
- Digital patient engagement.
- Screening for health-related needs.
- Telemedicine adoption and services.
- Technology and broadband access barriers.

These sources support expansion into healthcare technology intelligence and selected patient accessibility requirements.

They do not establish actual patient satisfaction, appointment wait times or individual patient experience outcomes.

## 6. Candidate Business Processes and Reporting Grains

The following business processes represent preliminary candidates for enterprise dimensional modeling.

| Process ID | Business Process | Candidate Source | Proposed Analytical Grain |
|---|---|---|---|
| BP-001 | Organization reporting | HealthCenterInfo | Health center × reporting year |
| BP-002 | Site operations | HealthCenterSiteInfo | Retained site record × reporting year |
| BP-003 | Patient demographics | Table3A, Table3B | Health center × year × demographic category |
| BP-004 | Patient characteristics | Table4 | Health center × year × characteristic |
| BP-005 | Patient geographic distribution | HealthCenterZipCodes | Health center × year × ZIP code and classification |
| BP-006 | Staffing and utilization | Table5 | Health center × year × staffing category |
| BP-007 | Diagnoses and services | Table6A | Health center × year × diagnosis or service category |
| BP-008 | Clinical quality | Table6B, Table6BClinicalmeasures | Health center × year × quality measure |
| BP-009 | Clinical outcomes | Table7 worksheets | Health center × year × demographic group × measure |
| BP-010 | Financial costs | Table8A | Health center × year × cost category |
| BP-011 | Patient-related revenue | Table9D | Health center × year × payer and revenue category |
| BP-012 | Other revenue | Table9E | Health center × year × revenue category |
| BP-013 | Workforce development | Workforce | Health center × year × workforce development attribute |
| BP-014 | Technology adoption | HITInformation | Health center × year × technology attribute |
| BP-015 | Supplemental operations | OtherDataElements | Health center × year × reported element |

These grains represent conceptual analytical structures rather than validated source primary keys or finalized fact table definitions.

Additional distinguishing attributes may be required following source profiling.

The number of candidate business processes does not establish the required number of physical fact tables.

## 7. Preliminary Enterprise Dimensional Bus Matrix

The enterprise dimensional bus matrix identifies potential shared analytical dimensions across candidate business processes.

### 7.1 Candidate Dimension Groups

| Identifier | Dimension Group |
|---|---|
| HC | Health Center |
| RP | Reporting Period |
| ST | Service Site |
| GE | Geography |
| PG | Population and Demographic Classification |
| WC | Workforce Classification |
| MC | Measure and Reporting Classification |
| PY | Payer Classification |

### 7.2 Dimension Applicability

| Business Process | HC | RP | ST | GE | PG | WC | MC | PY |
|---|---|---|---|---|---|---|---|---|
| BP-001 Organization reporting | X | X | | X | | | | |
| BP-002 Site operations | X | X | X | X | | | | |
| BP-003 Patient demographics | X | X | | | X | | | |
| BP-004 Patient characteristics | X | X | | | X | | X | X |
| BP-005 Patient geography | X | X | | X | | | | X |
| BP-006 Staffing and utilization | X | X | | | | X | | |
| BP-007 Diagnoses and services | X | X | | | | | X | |
| BP-008 Clinical quality | X | X | | | | | X | |
| BP-009 Clinical outcomes | X | X | | | X | | X | |
| BP-010 Financial costs | X | X | | | | | X | |
| BP-011 Patient-related revenue | X | X | | | | | X | X |
| BP-012 Other revenue | X | X | | | | | X | |
| BP-013 Workforce development | X | X | | | | X | X | |
| BP-014 Technology adoption | X | X | | | | | X | |
| BP-015 Supplemental operations | X | X | | | | | X | |

X indicates proposed dimension applicability.

Blank cells indicate that a direct analytical relationship has not been established.

Dimension groups may be separated into more specific dimensions during detailed modeling.

### 7.3 Foundational Conformed Dimensions

Health Center and Reporting Period are the strongest initial candidates for shared dimensions across analytical subject areas.

Conformance must be established through consistent:

- Business definitions.
- Identifier mappings.
- Reporting period definitions.
- Attribute interpretation.
- Historical tracking strategies.
- Relationship validation.

The Service Site dimension must not be assigned to organization-level reporting facts without a supported source relationship.

## 8. Architectural and Integration Risks

| Risk ID | Architectural Risk | Proposed Mitigation |
|---|---|---|
| ARC-001 | Organization-level measures duplicated across service sites | Preserve fact grain and prevent unsupported site-level relationships |
| ARC-002 | Overlapping funding populations | Validate reporting population definitions before integration |
| ARC-003 | Wide reporting structures | Evaluate metadata-driven normalization and unpivoting |
| ARC-004 | Changes in reporting definitions across years | Assess source crosswalks and maintain versioned definitions |
| ARC-005 | Missing persistent site identifiers | Establish a source-supported site identity strategy |
| ARC-006 | Incorrect aggregation of percentages and rates | Preserve numerators, denominators and aggregation rules |
| ARC-007 | Double counting reported totals and component categories | Identify reporting hierarchies and subtotal relationships |
| ARC-008 | Incorrect interpretation of missing or suppressed values | Establish field-specific missing-value rules |
| ARC-009 | Incomplete metadata mappings | Validate dictionary coverage and maintain exception reporting |
| ARC-010 | Unsupported clinical or operational comparisons | Document measure eligibility and analytical limitations |
| ARC-011 | Exposure of sensitive source attributes | Review public reporting scope and apply appropriate exclusions |
| ARC-012 | Unresolved conflicting site records | Carry forward STG-005 and establish formal conflict flagging |

### 8.1 Reporting Grain Protection

Organization-level measures must not be replicated across associated service sites and subsequently aggregated as site-level measures.

Shared organizational dimensions may support comparison between business processes, but do not establish that all measures are available at the same level of detail.

### 8.2 Reporting Hierarchy Protection

Source reporting structures may contain detailed categories, subtotals and overall totals.

Transformation and semantic models must prevent overlapping reporting categories from being aggregated together without appropriate controls.

### 8.3 Historical Comparability

The current validated implementation contains one reporting year.

Additional reporting years require assessment of identifier consistency, reporting definition changes, population comparability and historical attribute behavior.

## 9. Target-State Enterprise Architecture

The proposed platform architecture consists of the following layers.

| Layer | Responsibility |
|---|---|
| Source | HRSA reporting datasets and future approved external sources |
| Raw | Original source records and ingestion metadata |
| Metadata and Audit | Reporting definitions, transformation rules, lineage and quality findings |
| Staging | Typed, standardized and validated source representations |
| Dimensional Warehouse | Conformed dimensions and business process facts |
| Analytical Reporting | Governed business measures and reporting views |
| Semantic Model | Analytical relationships, calculations and aggregation behavior |
| Presentation | Executive dashboards and operational decision support |

The architecture will be implemented incrementally.

Future metadata-driven transformation capabilities will be evaluated independently from the initial dimensional implementation.

## 10. Incremental Implementation Roadmap

### Release 1 — Healthcare Organization and Site Intelligence

**Scope:**

- Healthcare organization characteristics.
- Service delivery site characteristics.
- Geographic footprint.
- Reported operating schedules and hours.
- Funding classifications.
- Foundational conformed dimensions.

**Source Foundation:** HealthCenterInfo and HealthCenterSiteInfo.

**Status:** Validated staging foundation available.

### Release 2 — Population and Community Intelligence

**Scope:**

- Patient demographic distributions.
- Selected patient characteristics.
- Patient geographic reach.
- Insurance distribution.

**Candidate Sources:** Table3A, Table3B, Table4 and HealthCenterZipCodes.

### Release 3 — Workforce and Operational Intelligence

**Scope:**

- Staffing FTEs.
- Staffing classifications.
- Clinic and virtual visits.
- Reported diagnoses and services.
- Workforce development practices.
- Supported productivity measures.

**Candidate Sources:** Table5, Table6A and Workforce.

### Release 4 — Clinical Performance Intelligence

**Scope:**

- Clinical quality measures.
- Health outcome measures.
- Demographic outcome comparisons.
- Clinical performance reporting.

**Candidate Sources:** Table6B, Table7 and clinical measure worksheets.

### Release 5 — Financial Intelligence

**Scope:**

- Reported financial costs.
- Patient-related revenue.
- Other revenue.
- Funding and financial performance context.

**Candidate Sources:** Table8A, Table9D and Table9E.

### Release 6 — Integrated Executive Intelligence

**Scope:**

- Cross-domain executive reporting.
- Integrated operational and strategic analysis.
- Healthcare technology intelligence.
- Digital engagement and access-related reporting.
- Supported strategic investment indicators.

**Candidate Sources:** Previously integrated analytical subject areas, HITInformation, OtherDataElements and approved external datasets where required.

### 10.1 Release Governance

Implementation releases represent incremental analytical capabilities and do not replace the established project development phases.

Each additional source integration will require appropriate:

- Source assessment.
- Raw ingestion.
- Data profiling.
- Staging transformation.
- Dimensional modeling.
- Analytical validation.
- Documentation.

Release sequencing remains subject to refinement as source feasibility and business priorities are established.

## 11. Release 1 — Initial Dimensional Modeling Scope

### 11.1 Included Sources

| Staging Table | Validated Record Count |
|---|---:|
| stg.HealthCenterInfo | 1,356 |
| stg.HealthCenterSiteInfo | 16,661 |

The initial dimensional model will use the existing validated staging population.

No additional worksheet ingestion is required for Release 1 dimensional development.

### 11.2 Supported Business Requirements

| Domain ID | Initial Scope |
|---|---|
| BR-001 | Organization and service site characteristics |
| BR-002 | Geographic service footprint |
| BR-003 | Reported operating characteristics |
| BR-007 | Funding classifications only |

### 11.3 Candidate Analytical Capabilities

- Reporting health center counts.
- Retained site record counts.
- Site distribution by health center.
- Site classification and operational status distribution.
- Geographic distribution by available location attributes.
- Urban and rural organization classifications.
- Reported operating schedules.
- Reported weekly operating hours.
- Funding classification distribution.
- Health centers without associated site records.
- Visibility into accepted source limitations.

### 11.4 Scope Exclusions

Release 1 will not introduce unsupported measures of:

- Patient volume.
- Facility utilization.
- Actual patient-serving capacity.
- Staffing sufficiency.
- Clinical performance.
- Financial sustainability.
- Patient satisfaction.
- Longitudinal trends.

### 11.5 Release 1 Design Requirements

The dimensional model must:

- Preserve validated source lineage.
- Declare the grain of each analytical structure.
- Retain all 1,356 health centers, including the four without associated sites.
- Preserve the 16,661 retained site records.
- Prevent organization-level double counting.
- Preserve missing weekly operating hours as NULL.
- Avoid unsupported persistent site identification.
- Accommodate future organization-level reporting facts.
- Document metric definitions and aggregation behavior.
- Address or explicitly document unresolved site conflict flagging.

## 12. Architectural Decisions

| Decision ID | Decision | Status |
|---|---|---|
| ADR-001 | Adopt an incremental enterprise dimensional architecture | Proposed baseline |
| ADR-002 | Use Health Center and Reporting Period as foundational conformed dimension candidates | Proposed baseline |
| ADR-003 | Preserve distinct business process grains | Design requirement |
| ADR-004 | Limit Release 1 to validated organization and site data | Initial scope baseline |
| ADR-005 | Evaluate metadata-driven transformations using UIIDInfo | Future assessment |
| ADR-006 | Assess funding-population variants independently | Design requirement |
| ADR-007 | Preserve source reporting quality and pipeline quality as distinct governance concerns | Proposed baseline |
| ADR-008 | Defer persistent cross-year site identification until supported by source evidence | Outstanding design consideration |

Detailed physical table structures, key strategies and historical tracking methods will be established during subsequent dimensional design.

## 13. Outstanding Considerations

- Complete record-level profiling of additional source worksheets.
- Validate candidate reporting grains and business identifiers.
- Establish reporting dictionary completeness.
- Assess reporting hierarchies and overlapping categories.
- Validate funding-population relationships.
- Evaluate clinical measure definitions and aggregation rules.
- Assess geographic enrichment requirements.
- Establish historical reporting comparability.
- Resolve STG-005 conflict flagging.
- Establish persistent site identity where supported.
- Evaluate source privacy and publication requirements.

## 14. Conclusion

The source capability assessment identified candidate analytical coverage across all eight documented business intelligence domains.

The available HRSA workbook supports a broader enterprise analytical vision than the currently implemented organization and site staging tables.

The platform will adopt an incremental development strategy, beginning with Healthcare Organization and Site Intelligence while preserving architectural flexibility for future population, workforce, clinical, financial and technology-related subject areas.

Release 1 dimensional development will proceed using the existing validated staging foundation.

Additional source integration will be conducted through independently documented and validated development cycles.
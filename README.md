# HealthcareIntelligenceDB

A healthcare intelligence and data engineering portfolio project
designed to transform publicly available healthcare data into
governed, validated, analytics-ready information.

## Project Overview

HealthcareIntelligenceDB is an independently designed relational
data warehouse and analytical reporting platform built using
Microsoft SQL Server, Python, and publicly available Health
Resources and Services Administration (HRSA) Uniform Data
System (UDS) data.

The project demonstrates an end-to-end approach to healthcare
data management, from source assessment and controlled ingestion
through dimensional modeling, analytical reporting, and
systematic data quality validation.

The architecture prioritizes data integrity, traceability,
reproducibility, analytical consistency, and extensibility.

## Business Objectives

The platform is designed to establish an analytical foundation
for healthcare operational and strategic decision-making,
including:

- Healthcare service availability and geographic access
- Organizational and service delivery site operations
- Healthcare resource allocation and capacity planning
- Patient population characteristics
- Workforce and service delivery analysis
- Identification of potential healthcare access gaps
- Consistent and governed healthcare performance reporting

These objectives guide the broader platform design. Not all
analytical capabilities are implemented in the current release.

## Technology Stack

| Technology | Application |
|---|---|
| Microsoft SQL Server | Relational database and dimensional warehouse |
| T-SQL | Data transformation, validation, and analytical reporting |
| Python | Source profiling, validation, and ingestion |
| pandas | Structured data processing |
| openpyxl | Excel source workbook processing |
| pyodbc | SQL Server database connectivity |
| Markdown | Technical documentation and design traceability |
| Git / GitHub | Version control and portfolio publication |

## Data Architecture

The platform separates source ingestion, transformation,
dimensional storage, and analytical consumption into
distinct database schemas.

```mermaid
flowchart TD
    A[HRSA UDS Source Workbook] --> B[Python Profiling and Ingestion]
    B --> C[raw - Source-Aligned Storage]
    B --> D[audit - Ingestion Controls]
    C --> E[stg - Validation and Transformation]
    D -. Lineage and Controls .-> E
    E --> F[dw - Dimensional Warehouse]
    F --> G[rpt - Analytical Reporting]
    G --> H[Business Intelligence and Decision Support]
```

| Schema | Responsibility |
|---|---|
| raw | Source-aligned data persistence |
| audit | Ingestion tracking and operational lineage |
| stg | Data cleansing, standardization, and transformation |
| dw | Dimensional models and analytical facts |
| rpt | Governed analytical reporting structures |

## Implemented Capabilities

### Data Engineering

- Source workbook profiling and structural assessment
- Controlled ingestion with batch-level audit tracking
- Source-to-target reconciliation
- Data cleansing and standardization
- Duplicate identification and resolution
- Dimensional warehouse implementation
- Source lineage preservation
- Repeat-execution validation

### Analytical Engineering

- Organization-level annual reporting
- Service delivery site operational reporting
- Governed analytical reporting views
- Documented metric definitions
- Explicit analytical grain and aggregation rules
- Patient demographic and observation modeling
- Suppression-aware patient data handling
- Patient reporting and metric definition foundation

### Data Governance and Quality Assurance

- Documented business and analytical requirements
- Source capability and limitation assessment
- Architecture decision traceability
- Explicit data quality acceptance criteria
- Referential integrity validation
- Source population reconciliation
- Analytical consistency checks
- Controlled handling of unavailable and suppressed values

## Development Validation Highlights

The following results were recorded during development
using the 2025 HRSA UDS source workbook.

| Measure | Result |
|---|---:|
| Source organization records | 1,356 |
| Source service delivery site records | 16,675 |
| Final service delivery site records | 16,661 |
| Organization and site reporting views | 4 |
| Organization and site reporting QA checks passed | 69 of 69 |
| Patient source records | 4,068 |
| Patient observations | 394,596 |
| Patient measure definitions | 291 |
| Patient metric foundation definitions | 46 |

These figures represent historical development results,
not independent verification of the publication package.

## Repository Structure

```text
HealthcareIntelligenceDB/
|
|-- README.md
|-- DEPLOYMENT.md
|-- requirements.txt
|-- requirements-lock.txt
|-- .gitignore
|
|-- 02_SQL/
|   Database initialization, ingestion structures,
|   transformations, warehouse implementation,
|   reporting structures, and validation scripts.
|
|-- 03_Python/
|   Source profiling, validation, and ingestion utilities.
|
|-- 06_Documentation/
    Business requirements, architectural designs,
    implementation documentation, and validation findings.
```

## Documentation

The technical documentation preserves the original
development chronology and provides insight into the
design decisions, implementation approach, and
validation methodology.

- [Technical Documentation Index](06_Documentation/README.md)
- [Business Requirements](06_Documentation/009_BusinessRequirements.md)
- [Source Capability Assessment](06_Documentation/010_SourceCapabilityAssessment.md)
- [Dimensional Model Design](06_Documentation/011_DimensionalModelDesign.md)
- [Analytical Reporting Layer Design](06_Documentation/013_AnalyticalReportingLayerDesign.md)
- [Patient Analytical Domain Design](06_Documentation/016_PatientAnalyticalDomainDesign.md)

## Deployment

See the [Deployment Guide](DEPLOYMENT.md) for environment
requirements, source data acquisition, configuration,
execution sequence, and known deployment limitations.

## Data Source

This project uses publicly available 2025 Uniform Data
System data published by the Health Resources and
Services Administration (HRSA).

Official source:

https://data.hrsa.gov/

The source workbook and generated profiling artifacts
are not distributed with this repository.

The patient analytical domain uses reported aggregate
patient statistics rather than individual patient-level
clinical records.

## Release Status

This portfolio release includes SQL Scripts 000 through
026 and the associated Python ingestion utilities and
technical documentation.

The organization and site analytical reporting layer
was implemented and validated in the development
environment.

The patient analytical domain includes source ingestion,
staging, dimensional warehouse implementation, and the
reporting and metric definition foundation. Subsequent
patient metric evaluation and analytical implementation
are outside the current release scope.

Publication-specific configuration and batch resolution
changes have undergone targeted static verification.
SQL compilation, runtime verification of those changes,
and clean-environment deployment remain outstanding.

## Author

**Beline Vital**

Healthcare data engineering, business intelligence,
enterprise analytics, and operational decision support.

This independent portfolio project demonstrates the
application of data engineering, analytical architecture,
data governance, and quality assurance principles to
public healthcare reporting data.

The project is not affiliated with or endorsed by HRSA.

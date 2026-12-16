# Deployment Guide

## 1. Purpose

This document describes the intended deployment procedure
for the HealthcareIntelligenceDB portfolio release.

The repository contains the database implementation,
Python utilities, validation scripts, and associated
technical documentation.

A complete clean-environment deployment has not yet
been performed against this publication package.

## 2. Environment Requirements

- Microsoft SQL Server
- SQL Server Management Studio (SSMS) or an equivalent
  SQL execution environment supporting GO batch separators
- Python 3
- Microsoft ODBC Driver compatible with the Python
  ingestion utilities
- Windows integrated authentication
- Access to the publicly available HRSA UDS source workbook
- Database permissions sufficient to create the database,
  schemas, tables, views, and associated objects

The development environment uses a local SQL Server
installation with Windows integrated authentication.

## 3. Python Environment

From the repository root, create an isolated Python
virtual environment.

```powershell
python -m venv .venv
```

Install the recorded dependencies.

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-lock.txt
```

The requirements.txt file identifies the primary
project dependencies. The requirements-lock.txt file
records the dependency versions captured for publication.

## 4. Source Data Acquisition

The project uses the 2025 HRSA Uniform Data System
source workbook.

Official source:

https://data.hrsa.gov/

Expected source filename:

H80-2025.xlsx

The source workbook is not distributed with this
repository and must be obtained separately.

Review the source workbook paths, worksheet selections,
and generated output paths configured in the Python
utilities before execution.

Create any required local input and output directories
identified by those utilities.

The current implementation is designed around the
2025 source structure and reporting population.
Other reporting years require additional source
assessment and validation.

## 5. Database Connection Configuration

The Python ingestion utilities support environment
variables for database connection configuration.

| Variable | Default |
|---|---|
| HIDB_SERVER | localhost |
| HIDB_DATABASE | HealthcareIntelligenceDB |
| HIDB_TRUST_SERVER_CERTIFICATE | no |

Example PowerShell configuration:

```powershell
$env:HIDB_SERVER = "localhost"
$env:HIDB_DATABASE = "HealthcareIntelligenceDB"
$env:HIDB_TRUST_SERVER_CERTIFICATE = "no"
```

The ingestion utilities use Windows integrated
authentication and encrypted database connections.

The SQL Server environment must support the configured
authentication and certificate requirements.

The SQL scripts reference HealthcareIntelligenceDB
as the database name. Retain this database name unless
the SQL references are deliberately updated.

## 6. Database Initialization

Execute the following SQL script first:

02_SQL/000_InitializeDatabase.sql

The initialization script establishes the database
and the required logical schemas:

- raw
- audit
- stg
- dw
- rpt

Review database permissions and initialization results
before continuing.

Use a dedicated development or evaluation database.
Do not execute these scripts against an existing
production database.

## 7. Intended Execution Sequence

SQL and Python scripts are interdependent and must
not be executed solely according to their individual
directory numbering.

### Phase A - Source Assessment and Raw Ingestion

| Order | Script |
|---:|---|
| 1 | SQL 000 - InitializeDatabase |
| 2 | Python 001 - ProfileSourceWorkbook |
| 3 | Python 002 - ValidateHealthCenterData |
| 4 | SQL 001 - CreateRawHealthCenterTables |
| 5 | SQL 002 - CreateIngestionAuditTable |
| 6 | Python 003 - IngestHealthCenterData |
| 7 | SQL 003 - ValidateRawHealthCenterLoad |
| 8 | SQL 004 - ProfileRawHealthCenterData |
| 9 | SQL 005 - ValidateDatabaseSchemas |

### Phase B - Staging and Transformation

| Order | Script |
|---:|---|
| 10 | SQL 006 - CreateStagingHealthCenterTables |
| 11 | SQL 007 - LoadStagingHealthCenterData |
| 12 | SQL 008 - LoadStagingHealthCenterSiteData |

### Phase C - Dimensional Warehouse

| Order | Script |
|---:|---|
| 13 | SQL 009 - CreateDimensionalWarehouseTables |
| 14 | SQL 010 - LoadWarehouseDimensions |
| 15 | SQL 011 - LoadWarehouseFacts |
| 16 | SQL 012 - ValidateDimensionalWarehouse |
| 17 | SQL 013 - ValidateWarehouseRepeatExecution |

### Phase D - Analytical Reporting

| Order | Script |
|---:|---|
| 18 | SQL 014 - CreateAnalyticalReportingViews |
| 19 | SQL 015 - ValidateAnalyticalReportingViews |

### Phase E - Patient Source Ingestion and Staging

| Order | Script |
|---:|---|
| 20 | Python 004 - ProfileUDSPatientData |
| 21 | SQL 016 - CreateRawPatientTables |
| 22 | Python 005 - IngestUDSPatientData |
| 23 | SQL 017 - ValidateRawPatientLoad |
| 24 | SQL 018 - CreateStagingPatientTables |
| 25 | SQL 019 - LoadStagingPatientData |
| 26 | SQL 020 - ValidateStagingPatientData |

### Phase F - Patient Dimensional Warehouse

| Order | Script |
|---:|---|
| 27 | SQL 021 - CreatePatientWarehouseTables |
| 28 | SQL 022 - LoadPatientWarehouseDimensions |
| 29 | SQL 023 - LoadPatientWarehouseFacts |
| 30 | SQL 024 - ValidatePatientWarehouse |
| 31 | SQL 025 - ValidatePatientWarehouseRepeatExecution |

### Phase G - Patient Reporting Foundation

| Order | Script |
|---:|---|
| 32 | SQL 026 - CreatePatientReportingFoundation |

The current publication scope ends at SQL Script 026.

Patient metric evaluation and subsequent analytical
implementation are not included.

## 8. Validation and Execution Controls

Review the output of each ingestion, transformation,
and validation stage before proceeding.

Do not continue after an unresolved validation failure.

The validation scripts assess controls including:

- Source population reconciliation
- Ingestion completeness
- Source-to-target lineage
- Referential integrity
- Duplicate detection
- Dimensional consistency
- Analytical aggregation consistency
- Repeat-execution behavior

SQL Scripts 013, 015, and 025 include validation
procedures that require review of their internal
execution instructions.

These scripts may require coordinated execution,
repeated operations, or separate SQL sessions.
They should not be treated as unattended,
single-pass deployment steps.

## 9. Patient Ingestion Batch Resolution

SQL Scripts 017, 019, and 020 dynamically resolve
the accepted patient ingestion batch using the
audit.IngestionLog table.

The resolver requires exactly one qualifying batch
containing completed ingestion records for:

- PatientTable3A
- PatientTable3B
- PatientTable4

Each source population must reconcile to 1,356 records
for reporting year 2025.

The resolver intentionally rejects missing or ambiguous
qualifying batches rather than selecting an arbitrary
batch.

Multiple completed ingestion batches may therefore
require controlled environment reconciliation before
validation or staging can proceed.

## 10. Repeat Execution and Recovery

Selected warehouse and reporting operations were
designed and tested for repeat execution during
development.

This does not establish that the entire deployment
sequence is universally repeat-safe.

In particular, initial database object creation
scripts must be reviewed before re-execution.

Do not delete ingestion history or modify audit
records solely to bypass validation controls.

For initial evaluation, a dedicated clean database
is recommended.

## 11. Historical Validation Baselines

The following results were recorded in the original
development environment.

| Measure | Expected Development Baseline |
|---|---:|
| Organization source records | 1,356 |
| Site source records | 16,675 |
| Final site records | 16,661 |
| Organization and site reporting views | 4 |
| Organization and site reporting QA checks | 69 passed |
| Patient source records | 4,068 |
| Patient observations | 394,596 |
| Patient measure definitions | 291 |
| Patient metric foundation definitions | 46 |

These results are reference baselines for the 2025
source population and are not evidence of a successful
deployment of this publication package.

## 12. Known Publication Limitations

- Clean-environment deployment has not been tested.
- Publication-specific SQL changes have undergone
  targeted static verification, not SQL compilation
  or runtime verification.
- Python syntax verification does not establish
  successful runtime execution.
- Local source and output paths must be reviewed
  before executing Python utilities.
- The implementation is aligned with the 2025
  HRSA UDS source structure.
- The patient analytical domain is published through
  the reporting and metric definition foundation.
- Generated profiling artifacts and source workbooks
  are excluded from the repository.
- The repository does not include a production
  deployment or operational support framework.

## 13. Supporting Documentation

See the technical documentation index:

[Technical Documentation](06_Documentation/README.md)

The documentation provides additional context for
business requirements, source capabilities, data
architecture, transformation logic, analytical design,
and historical validation results.

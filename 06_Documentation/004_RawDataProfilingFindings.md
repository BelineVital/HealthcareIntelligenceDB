# Raw Data Profiling and Quality Assessment

## 1. Assessment Overview

- **Project:** Healthcare Intelligence Platform
- **Database:** HealthcareIntelligenceDB
- **Source:** H80-2025.xlsx
- **Reporting Year:** 2025
- **Assessment Date:** December 7, 2026
- **Supporting Script:** 004_ProfileRawHealthCenterData.sql
- **Status:** Completed

## 2. Assessment Objectives

The raw data profiling phase was conducted to:

- Evaluate source data completeness and integrity.
- Identify candidate business keys and establish record grain.
- Validate relationships between health centers and service delivery sites.
- Identify duplicate records and potential data quality exceptions.
- Evaluate categorical values and missing-value conventions.
- Establish evidence-based transformation rules for the staging layer.

## 3. Source Record Inventory

| Source Table | Record Count |
|---|---:|
| raw.HealthCenterInfo | 1,356 |
| raw.HealthCenterSiteInfo | 16,675 |
| Total | 18,031 |

## 4. Data Quality Findings

| Assessment | Finding |
|---|---|
| Missing health center identifiers | 0 |
| Duplicate health center identifiers within reporting year | 0 |
| Sites without corresponding health centers | 0 |
| Health centers without associated sites | 4 |
| Missing required site identification fields | 0 |
| Repeated site name groups | 221 |
| Potential duplicate site location groups | 17 |
| Records within potential duplicate location groups | 35 |
| Redundant site business records | 14 |

### 4.1 Health Center Identification

BHCMISID combined with SourceReportingYear was validated as a candidate business key for health center records within the assessed dataset.

### 4.2 Referential Integrity

All site records were successfully matched to a corresponding health center using BHCMISID and SourceReportingYear.

Four health centers did not have associated site records. These records will be retained to preserve the complete health center population.

### 4.3 Site Identification

The source dataset does not contain a dedicated site identifier.

Site name alone is insufficient to uniquely identify service delivery sites. Multiple organizations operate sites with identical names across different geographic locations.

Combining site name and physical address also proved insufficient because permanent facilities and mobile operations may share the same address.

A surrogate identifier will therefore be required for downstream site-level modeling. Persistent site identity across reporting years will require additional validation.

### 4.4 Duplicate Record Investigation

Manual investigation identified three categories of repeated site records:

- Redundant business records with matching source attributes.
- Distinct operations sharing a physical address.
- Potentially conflicting records requiring further investigation.

Only redundant business records will be excluded from staging. Distinct operations and unresolved conflicting records will be retained.

### 4.5 Categorical Data and Missing Values

Funding indicators contain TRUE and FALSE values suitable for conversion to SQL Server BIT data types.

Several operational and administrative fields contain placeholder values such as "-" and "N/A". These values will be evaluated by field before standardization to NULL.

Missing values will not automatically be interpreted as zero, false, or inactive.

## 5. Staging Transformation Rules

| Rule ID | Transformation Rule |
|---|---|
| STG-001 | Preserve all original raw records. |
| STG-002 | Exclude redundant business records within the same reporting year. |
| STG-003 | Retain sites with identical names but different addresses. |
| STG-004 | Retain distinct operations sharing a physical address. |
| STG-005 | Flag unresolved site record conflicts. |
| STG-006 | Retain health centers without associated sites. |
| STG-007 | Standardize missing-value placeholders where appropriate. |
| STG-008 | Preserve source identifiers as text. |
| STG-009 | Maintain source record lineage throughout transformation. |
| STG-010 | Do not assume site names or addresses are persistent unique identifiers. |

## 6. Duplicate Reconciliation

| Metric | Expected | Actual | Variance |
|---|---:|---:|---:|
| Raw site records | 16,675 | 16,675 | 0 |
| Distinct site business records | 16,661 | 16,661 | 0 |
| Redundant records | 14 | 14 | 0 |

Duplicate reconciliation was performed across all source business fields, including reporting year, while excluding technical ingestion metadata.

Comparisons follow SQL Server collation and string comparison behavior.

## 7. Expected Staging Population

| Entity | Raw Records | Expected Staging Records | Excluded |
|---|---:|---:|---:|
| Health Centers | 1,356 | 1,356 | 0 |
| Health Center Sites | 16,675 | 16,661 | 14 |
| Total | 18,031 | 18,017 | 14 |

Expected staging counts will be independently validated following transformation.

## 8. Outstanding Data Quality Considerations

- Persistent site identification across reporting years.
- Conflicting operational attributes for otherwise matching site records.
- Field-specific interpretation of missing-value placeholders.
- Validation of numeric and date conversions.
- Preservation of lineage for excluded redundant records.

## 9. Conclusion

The raw data profiling assessment supports progression to staging architecture development.

Identified data quality exceptions will be addressed through documented, reproducible transformation rules without modifying the original source records.

## 10. Subsequent Implementation Reference

The staging and transformation implementation was completed on December 12, 2026.

Implementation decisions, transformation rule compliance, duplicate exclusion lineage, validation results, accepted source limitations and outstanding requirements are documented in [008_StagingAndTransformation.md](008_StagingAndTransformation.md).

This profiling assessment is retained as the original source evaluation and baseline for subsequent implementation.
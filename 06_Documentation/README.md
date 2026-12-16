# Technical Documentation

This directory contains the technical documentation
developed throughout the HealthcareIntelligenceDB project.

The original document numbering is preserved to maintain
development chronology and traceability. Numbering gaps
reflect the selected publication scope.

## Source Assessment and Data Preparation

| Document | Focus |
|---|---|
| [004 - Raw Data Profiling Findings](004_RawDataProfilingFindings.md) | Source data profiling and quality findings |
| [008 - Staging and Transformation](008_StagingAndTransformation.md) | Data preparation and transformation design |
| [009 - Business Requirements](009_BusinessRequirements.md) | Analytical objectives and business requirements |
| [010 - Source Capability Assessment](010_SourceCapabilityAssessment.md) | Source capabilities and analytical limitations |

## Dimensional Warehouse

| Document | Focus |
|---|---|
| [011 - Dimensional Model Design](011_DimensionalModelDesign.md) | Dimensional architecture and data model |
| [012 - Dimensional Implementation and Validation](012_DimensionalImplementationAndValidation.md) | Warehouse implementation and quality assurance |

## Analytical Reporting

| Document | Focus |
|---|---|
| [013 - Analytical Reporting Layer Design](013_AnalyticalReportingLayerDesign.md) | Reporting architecture and analytical design |
| [014 - Analytical Reporting Implementation and Validation](014_AnalyticalReportingImplementationAndValidation.md) | Reporting implementation and validation evidence |

## Patient Analytical Domain

| Document | Focus |
|---|---|
| [015 - Patient Source Profiling and Findings](015_PatientSourceProfilingAndFindings.md) | Patient source structure and profiling findings |
| [016 - Patient Analytical Domain Design](016_PatientAnalyticalDomainDesign.md) | Patient domain architecture and analytical design |

## Publication Scope

This publication includes the organization and site
analytical reporting layer and the patient analytical
foundation through SQL Script 026.

Subsequent patient metric evaluation and analytical
implementation are outside the current publication scope.

Historical validation results describe the development
environment. Publication-specific portability changes
have undergone targeted static verification but have
not been validated through a clean-environment deployment.

Source workbooks and generated profiling artifacts are
not distributed with this repository.

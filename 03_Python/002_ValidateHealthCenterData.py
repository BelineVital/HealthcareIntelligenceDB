# ============================================================
# Project: Healthcare Operational Intelligence
# Script: 002_ValidateHealthCenterData.py
# Purpose: Validate organizational and site-level source data
# Source: HRSA Uniform Data System (UDS)
# ============================================================

from pathlib import Path
import pandas as pd

# Establish project directories
PROJECT_ROOT = Path(__file__).resolve().parent.parent
SOURCE_FILE = PROJECT_ROOT / "01_SourceData" / "H80-2025.xlsx"

# Extract foundational worksheets
with pd.ExcelFile(SOURCE_FILE, engine="openpyxl") as workbook:

    health_centers = pd.read_excel(
        workbook,
        sheet_name="HealthCenterInfo",
        header=0,
        dtype=str,
        keep_default_na=False
    )

    health_center_sites = pd.read_excel(
        workbook,
        sheet_name="HealthCenterSiteInfo",
        header=0,
        dtype=str,
        keep_default_na=False
    )

# Display initial extraction results
print("\nHEALTH CENTER DATA")
print("=" * 60)
print(f"Rows extracted: {len(health_centers):,}")
print(f"Columns extracted: {len(health_centers.columns)}")

print("\nHEALTH CENTER SITE DATA")
print("=" * 60)
print(f"Rows extracted: {len(health_center_sites):,}")
print(f"Columns extracted: {len(health_center_sites.columns)}")

# Inspect column names
print("\nHEALTH CENTER COLUMNS")
print(health_centers.columns.tolist())

print("\nHEALTH CENTER SITE COLUMNS")
print(health_center_sites.columns.tolist())
# ============================================================
# Validate organizational identifiers
# ============================================================

print("\nHEALTH CENTER KEY VALIDATION")
print("=" * 60)

for column in ["BHCMISID", "GrantNumber"]:

    values = health_centers[column].str.strip()

    missing = values.isin(["", "-", "--", "---"])
    valid_values = values[~missing]

    print(f"\nCandidate key: {column}")
    print(f"Total records: {len(values):,}")
    print(f"Missing identifiers: {missing.sum():,}")
    print(f"Distinct identifiers: {valid_values.nunique():,}")
    print(f"Duplicate identifiers: {valid_values.duplicated().sum():,}")
    print(f"Unique and complete: {not missing.any() and valid_values.is_unique}")

# Verify reporting year
print("\nREPORTING YEAR DISTRIBUTION")
print("=" * 60)
print(health_centers["ReportingYear"].value_counts())
# ============================================================
# Validate organization-to-site relationship
# ============================================================

parent_ids = health_centers["BHCMISID"].str.strip()
site_ids = health_center_sites["BHCMISID"].str.strip()

missing_markers = ["", "-", "--", "---"]

parent_ids = parent_ids[~parent_ids.isin(missing_markers)]
missing_site_ids = site_ids.isin(missing_markers)

orphan_sites = health_center_sites[
    ~missing_site_ids & ~site_ids.isin(parent_ids)
]

centers_without_sites = health_centers[
    ~health_centers["BHCMISID"].str.strip().isin(site_ids)
]

print("\nREFERENTIAL INTEGRITY VALIDATION")
print("=" * 60)

print(f"Total site records: {len(health_center_sites):,}")
print(f"Missing site parent identifiers: {missing_site_ids.sum():,}")
print(f"Orphaned site records: {len(orphan_sites):,}")
print(f"Health centers without sites: {len(centers_without_sites):,}")

print(
    f"Exact duplicate site records: "
    f"{health_center_sites.duplicated().sum():,}"
)
# ============================================================
# Investigate candidate site identifiers
# ============================================================

print("\nSITE KEY VALIDATION")
print("=" * 60)

candidate_keys = [
    ["BHCMISID", "SiteName"],
    ["BHCMISID", "SiteName", "SiteStreetAddress"],
    [
        "BHCMISID",
        "SiteName",
        "SiteStreetAddress",
        "SiteCity",
        "SiteState",
        "SiteZIPCode"
    ]
]

for key_columns in candidate_keys:

    key_data = health_center_sites[key_columns].apply(
        lambda column: column.str.strip().str.upper()
    )

    missing = key_data.isin(
        ["", "-", "--", "---"]
    ).any(axis=1)

    valid_keys = key_data.loc[~missing]

    print(f"\nCandidate key: {' + '.join(key_columns)}")
    print(f"Records with missing key fields: {missing.sum():,}")
    print(f"Distinct complete keys: {len(valid_keys.drop_duplicates()):,}")
    print(f"Duplicate complete keys: {valid_keys.duplicated().sum():,}")
    print(
        f"Unique and complete: "
        f"{not missing.any() and not valid_keys.duplicated().any()}"
    )

# Validate grant numbers against parent organizations
grant_lookup = health_centers.set_index(
    health_centers["BHCMISID"].str.strip()
)["GrantNumber"].str.strip()

expected_grants = site_ids.map(grant_lookup)

grant_mismatches = (
    health_center_sites["GrantNumber"].str.strip()
    != expected_grants
)

print(f"\nSite-to-parent grant mismatches: {grant_mismatches.sum():,}")

# Profile site distribution
sites_per_center = site_ids.value_counts()

print("\nSITE DISTRIBUTION")
print("=" * 60)
print(sites_per_center.describe().round(2))
# ============================================================
# Export data quality exceptions for investigation
# ============================================================

QUALITY_DIR = (
    PROJECT_ROOT / "06_Documentation" / "DataQuality"
)

QUALITY_DIR.mkdir(parents=True, exist_ok=True)

# DQ-001: Organizations without associated sites
centers_without_sites.to_csv(
    QUALITY_DIR / "DQ001_CentersWithoutSites.csv",
    index=False,
    encoding="utf-8-sig"
)

# DQ-002: All records participating in exact duplicates
duplicate_sites = health_center_sites[
    health_center_sites.duplicated(keep=False)
]

duplicate_sites.to_csv(
    QUALITY_DIR / "DQ002_DuplicateSiteRecords.csv",
    index=False,
    encoding="utf-8-sig"
)

# DQ-003: Duplicate candidate site keys
site_key_columns = [
    "BHCMISID",
    "SiteName",
    "SiteStreetAddress"
]

normalized_keys = health_center_sites[
    site_key_columns
].apply(
    lambda column: column.str.strip().str.upper()
)

complete_keys = ~normalized_keys.isin(
    ["", "-", "--", "---"]
).any(axis=1)

duplicate_key_mask = (
    complete_keys
    & normalized_keys.duplicated(keep=False)
)

duplicate_site_keys = health_center_sites.loc[
    duplicate_key_mask
]

duplicate_site_keys.to_csv(
    QUALITY_DIR / "DQ003_DuplicateSiteKeys.csv",
    index=False,
    encoding="utf-8-sig"
)

# DQ-004: Incomplete address-based candidate keys
address_key_columns = [
    "BHCMISID",
    "SiteName",
    "SiteStreetAddress",
    "SiteCity",
    "SiteState",
    "SiteZIPCode"
]

address_keys = health_center_sites[
    address_key_columns
].apply(lambda column: column.str.strip())

incomplete_address_keys = health_center_sites.loc[
    address_keys.isin(
        ["", "-", "--", "---"]
    ).any(axis=1)
]

incomplete_address_keys.to_csv(
    QUALITY_DIR / "DQ004_IncompleteAddressKeys.csv",
    index=False,
    encoding="utf-8-sig"
)

# Display export results
print("\nDATA QUALITY EXCEPTION EXPORT")
print("=" * 60)

print(f"DQ001 records: {len(centers_without_sites):,}")
print(f"DQ002 records: {len(duplicate_sites):,}")
print(f"DQ003 records: {len(duplicate_site_keys):,}")
print(f"DQ004 records: {len(incomplete_address_keys):,}")

print(f"\nOutput directory: {QUALITY_DIR}")
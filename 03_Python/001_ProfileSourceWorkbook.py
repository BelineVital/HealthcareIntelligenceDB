# ============================================================
# Project: Healthcare Operational Intelligence
# Script: 001_ProfileSourceWorkbook.py
# Purpose: Inspect source workbook structure before ingestion
# Source: HRSA Uniform Data System (UDS)
# ============================================================

from pathlib import Path
import pandas as pd

# Establish project directories
PROJECT_ROOT = Path(__file__).resolve().parent.parent
SOURCE_DIR = PROJECT_ROOT / "01_SourceData"

# Identify source workbook
SOURCE_FILE = SOURCE_DIR / "H80-2025.xlsx"

# Verify source file availability
print(f"Project directory: {PROJECT_ROOT}")
print(f"Source file: {SOURCE_FILE}")
print(f"File exists: {SOURCE_FILE.exists()}")
# Stop execution if the source file is missing
if not SOURCE_FILE.is_file():
    raise FileNotFoundError(f"Source workbook not found: {SOURCE_FILE}")

# Inspect workbook structure
with pd.ExcelFile(SOURCE_FILE, engine="openpyxl") as workbook:
    sheet_names = workbook.sheet_names

    print("\nWORKBOOK INVENTORY")
    print("=" * 60)
    print(f"Total worksheets: {len(sheet_names)}")
    print("=" * 60)

    for index, sheet_name in enumerate(sheet_names, start=1):
        print(f"{index:02d}. {sheet_name}")
# Profile worksheet dimensions
from openpyxl import load_workbook

workbook = load_workbook(
    SOURCE_FILE,
    read_only=True,
    data_only=True
)

worksheet_inventory = []

try:
    for worksheet in workbook.worksheets:

        worksheet_inventory.append({
            "WorksheetName": worksheet.title,
            "TotalRows": worksheet.max_row,
            "TotalColumns": worksheet.max_column
        })

finally:
    workbook.close()

# Convert inventory into a DataFrame
inventory_df = pd.DataFrame(worksheet_inventory)

# Display worksheet dimensions
print("\nWORKSHEET DIMENSIONS")
print("=" * 70)
print(inventory_df.to_string(index=False))
# Establish documentation directory
DOCUMENTATION_DIR = PROJECT_ROOT / "06_Documentation"

# Create directory if it does not exist
DOCUMENTATION_DIR.mkdir(parents=True, exist_ok=True)

# Define inventory output file
INVENTORY_FILE = DOCUMENTATION_DIR / "H80-2025_WorksheetInventory.csv"

# Capture source workbook name
inventory_df.insert(0, "SourceFile", SOURCE_FILE.name)

# Export worksheet inventory
inventory_df.to_csv(
    INVENTORY_FILE,
    index=False,
    encoding="utf-8-sig"
)

print("\nINVENTORY EXPORT COMPLETE")
print("=" * 70)
print(f"Worksheets documented: {len(inventory_df)}")
print(f"Output file: {INVENTORY_FILE}")
# ============================================================
# Profile source column names and header structures
# ============================================================

column_inventory = []

workbook = load_workbook(
    SOURCE_FILE,
    read_only=True,
    data_only=True
)

try:
    for worksheet in workbook.worksheets:

        print(f"Profiling columns: {worksheet.title}")

        header_rows = list(
            worksheet.iter_rows(
                min_row=1,
                max_row=3,
                values_only=True
            )
        )

        for column_index in range(worksheet.max_column):

            column_inventory.append({
                "SourceFile": SOURCE_FILE.name,
                "WorksheetName": worksheet.title,
                "ColumnPosition": column_index + 1,
                "Row1Value": header_rows[0][column_index],
                "Row2Value": header_rows[1][column_index],
                "Row3Value": header_rows[2][column_index]
            })

finally:
    workbook.close()

# Convert column inventory to a DataFrame
column_inventory_df = pd.DataFrame(column_inventory)

# Define output file
COLUMN_INVENTORY_FILE = (
    DOCUMENTATION_DIR /
    "H80-2025_ColumnInventory.csv"
)

# Export column inventory
column_inventory_df.to_csv(
    COLUMN_INVENTORY_FILE,
    index=False,
    encoding="utf-8-sig"
)

print("\nCOLUMN INVENTORY EXPORT COMPLETE")
print("=" * 70)
print(f"Column positions documented: {len(column_inventory_df)}")
print(f"Output file: {COLUMN_INVENTORY_FILE}")
# ============================================================
# Establish preliminary worksheet header configuration
# ============================================================

single_header_sheets = {
    "Edits",
    "HealthCenterInfo",
    "HealthCenterSiteInfo",
    "UIIDInfo",
    "Table7Clinicalmeasures",
    "HealthCenterZipCodes"
}

metadata_sheets = {
    "Coversheet",
    "Crosswalk 2024-2025"
}

header_config = []

for sheet_name in sheet_names:

    if sheet_name in metadata_sheets:
        header_rows = None
        first_data_row = None
        processing_type = "Metadata"

    elif sheet_name in single_header_sheets:
        header_rows = 1
        first_data_row = 2
        processing_type = "Tabular"

    else:
        header_rows = 2
        first_data_row = 3
        processing_type = "Tabular"

    header_config.append({
        "WorksheetName": sheet_name,
        "HeaderRows": header_rows,
        "FirstDataRow": first_data_row,
        "ProcessingType": processing_type,
        "ValidationStatus": "Pending"
    })

header_config_df = pd.DataFrame(header_config)

HEADER_CONFIG_FILE = (
    DOCUMENTATION_DIR /
    "H80-2025_HeaderConfiguration.csv"
)

header_config_df.to_csv(
    HEADER_CONFIG_FILE,
    index=False,
    encoding="utf-8-sig"
)

print("\nHEADER CONFIGURATION COMPLETE")
print("=" * 70)
print(header_config_df.to_string(index=False))

# Dev. Data Tool

A Business Central extension that enables developers to export and import data from tables for development and testing purposes.

## Overview

The **Dev. Data Tool** simplifies the process of saving and loading data in Microsoft Dynamics 365 Business Central environments. It's particularly useful for:

- Creating test datasets for development environments
- Backing up configuration data before testing
- Sharing sample data between developers
- Restoring specific table data after destructive testing

## Features

- **Export Data**: Export data from specified tables to a ZIP archive containing JSON files
- **Import Data**: Upload and restore data from previously exported JSON or ZIP files
- **ID Range Filtering**: Specify which tables to export using ID ranges (e.g., "80100..80149")
- **Chunked Export**: Configurable chunk size to split large exports into multiple JSON files within a ZIP archive
- **ZIP Support**: Automatic compression for exports and support for importing both ZIP and JSON files
- **Progress Tracking**: Optional progress dialog to monitor export/import operations
- **Iterative Processing**: Smart import algorithm that handles record dependencies across multiple iterations
- **Statistics Tracking**: Track total records exported/imported, iteration count, and process duration

## Usage

### Opening the Tool

Navigate to **Dev. Data Tool** from the search or Tasks menu in Business Central.

### Exporting Data

1. Open the **Dev. Data Tool** page
2. (Optional) Enable **Show Dialog** to see progress during export
3. (Optional) Enter an **ID Range Filter** to limit which tables to export (e.g., "80100..80149")
4. (Optional) Set **Chunk Size (Bytes)** to control the maximum size of each JSON file in the export (useful for very large datasets)
5. Click **Start Export**
6. The system will:
   - Clear any existing buffer data
   - Process all specified tables
   - Export the data to JSON file(s)
   - Split into multiple files if the chunk size is exceeded
   - Compress all files into a ZIP archive
   - Automatically download the file as `ExportedData_[CompanyName]_[Timestamp]_Base.zip`
7. A completion message will show the number of records exported

### Importing Data

1. Open the **Dev. Data Tool** page
2. (Optional) Enable **Show Dialog** to see progress during import
3. Click **Start Import**
4. Select a previously exported ZIP or JSON file
5. The system will:
   - Clear the temporary buffer
   - Extract and load all JSON files from the ZIP archive (or single JSON file)
   - Process records in multiple iterations to handle dependencies
   - Apply the data to the respective tables
6. A completion message will show the number of records imported and processed

## Technical Details

### Architecture

The extension consists of the following components:

- **Page 80100 "Dev. Data Tool"**: User interface for export/import operations
- **Codeunit 80100 "Dev. Data Tool"**: Main orchestration logic
- **Codeunit 80105 "Data Export DDT"**: Handles data export functionality
- **Codeunit 80106 "Data Import DDT"**: Handles data import functionality
- **Table 80100 "Data Table DDT"**: Temporary buffer for storing records during processing
- **Helper Codeunits**:
  - Codeunit 80101 "Data Export Helper DDT": Serializes field values to JSON
  - Codeunit 80102 "Process Record DDT": Processes individual records during import
  - Codeunit 80104 "Custom Type Helper DDT": Handles custom type conversions and file operations
  - Codeunit 80107 "Dialog Handler DDT": Manages progress dialog display

### ID Range

The extension uses object IDs in the range **80100 to 80149**.

### Requirements

- **Platform Version**: 1.0.0.0 or higher
- **Application Version**: 25.0.0.0 or higher
- **Runtime**: 15.0

## Configuration

### Show Dialog

Toggle this option to display a progress dialog during operations. Useful for monitoring long-running exports or imports.

### ID Range Filter

Specify which tables to include in the export operation using Business Central's standard filter syntax:
- Single ID: `80100`
- Range: `80100..80149`
- Multiple ranges: `80100..80149|90000..90050`

If left empty, all available tables will be exported.

### Chunk Size (Bytes)

Specify the maximum size (in bytes) for each JSON file during export. When the exported data exceeds this size, it will be split into multiple JSON files within the ZIP archive. This is particularly useful for:
- Very large datasets that would otherwise create unwieldy single files
- Working around system memory limitations
- Optimizing import performance

The system automatically creates chunks every 1,000 records and checks if the chunk size threshold is reached. If set to 0 or left empty, all data will be exported in a single JSON file.

## Permissions

The extension includes permission set 80100 **PermissionsDDT** (display name: "Permissions DDT") that grants the necessary access rights to use the tool.

## Data Format

Exported data is stored in a ZIP archive containing one or more JSON files:
- **File naming**: `ExportedData_[CompanyName]_[Timestamp]_[ChunkNumber].json`
- **ZIP archive**: `ExportedData_[CompanyName]_[Timestamp]_Base.zip`
- Each record is identified by its RecordId as the JSON key
- Record content is serialized as JSON objects with field IDs as keys
- Files can be easily inspected or modified with any JSON editor
- The ZIP archive can contain multiple JSON files if chunking is enabled

**Import compatibility**: The tool can import both:
- Single JSON files (legacy format)
- ZIP archives containing multiple JSON files (current format)

## Limitations

- Blob- and Media-fields are currently not handled (TODO: Export as Base64-encoded data)
- Tables that are too large (in my tests these were custom DataNorm-tables with IDs 70103 and 11127147 with more than 2 mio. records each), can cause the export process to crash. Use the **Chunk Size** setting and ID Range Filter (e.g., "<>70103&<>11127147") to work around this
- Records with combined primary keys containing timestamps may lose millisecond precision due to RecordId limitations (duplicates are automatically skipped)
- System tables (ID >= 2000000000) are automatically excluded from export
- Only tables with write permission are exported
- The tool is designed for development and testing purposes only
- Large datasets may take significant time to process
- Import operations clear existing temporary buffers before processing
- Record dependencies are handled iteratively, but circular dependencies may cause issues

## Author

**Publisher**: SimonOfHH  
**Version**: 0.0.0.1

## License

This extension allows:
- Debugging
- Downloading source
- Source included in symbol files

## Support

The tool is mostly for myself; no warranties, guarantuees or support. Of course I'd try to help you if you ask nicely :) 

---

*This tool is intended for development and testing environments. Use caution when importing data into production systems.*
*README mostly written by Copilot*
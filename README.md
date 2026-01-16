# WSM Convert to Base64 In Flow

A Salesforce Flow-invocable Apex action that converts text or file content to Base64 encoding for REST API usage.

## Overview

This utility class provides a reusable Flow action for encoding data to Base64 format. It accepts either:
- **Plain text** - Encodes the text string to Base64
- **ContentDocumentId** - Retrieves the file content and encodes it to Base64

This is particularly useful when building Flow-based integrations that need to send files or data via REST APIs.

## Features

- ✅ Flow-invocable action with intuitive labels
- ✅ Supports text or file content encoding
- ✅ Returns MIME type and filename for files
- ✅ Bulkified for optimal performance
- ✅ Includes comprehensive test coverage
- ✅ WITH SECURITY_ENFORCED for field-level security

## Installation

### Option 1: Deploy via GitHub (Recommended)

Click the button below to deploy directly to your Salesforce org:

[![Deploy to Salesforce](https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png)](https://githubsfdeploy.herokuapp.com/?owner=shadradson&repo=WSM-Tools--Flow-Convert-To-Base-64&ref=main)

### Manual Installation

Copy the following files to your Salesforce org:
- `wsm_flow_convertToBase64.cls`
- `wsm_flow_convertToBase64.cls-meta.xml`
- `wsm_flow_convertToBase64Test.cls`
- `wsm_flow_convertToBase64Test.cls-meta.xml`

## Usage

### In Salesforce Flow

1. Add an **Action** element to your Flow
2. Search for **"WSM Convert to Base64"**
3. Configure the inputs:
   - **Text Input**: Plain text to encode (use this OR Content Document Id)
   - **Content Document Id**: Id of a ContentDocument to encode (use this OR Text Input)
4. Use the outputs:
   - **Base64 Output**: The encoded string
   - **MIME Type**: File MIME type (only for ContentDocument)
   - **File Name**: Original filename (only for ContentDocument)

### Input Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| Text Input | String | Plain text to encode. Cannot be used with Content Document Id. |
| Content Document Id | Id | Id of the ContentDocument to encode. Cannot be used with Text Input. |

### Output Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| Base64 Output | String | The Base64 encoded string |
| MIME Type | String | MIME type of the file (only populated for ContentDocument) |
| File Name | String | Original file name with extension (only populated for ContentDocument) |

## Example: REST API File Upload

```json
{
  "fileName": "{!fileName}",
  "contentType": "{!mimeType}",
  "base64Data": "{!base64Output}"
}
```

## Validation Rules

- **Cannot provide both inputs**: Throws exception if both textInput and contentDocumentId are provided
- **Must provide one input**: Throws exception if neither input is provided
- **Valid ContentDocumentId**: Throws exception if the provided ContentDocumentId doesn't exist

## Supported MIME Types

The class automatically detects MIME types for common file formats:
- Documents: PDF, WORD, EXCEL, POWERPOINT
- Images: PNG, JPG, JPEG, GIF, BMP, SVG
- Text: TXT, CSV, HTML, XML, JSON
- Media: MP3, MP4, MOV
- Archive: ZIP

Unknown file types default to `application/octet-stream`.

## Governor Limits

- Standard Apex heap size limits apply (6MB synchronous, 12MB asynchronous)
- Files larger than ~4MB may fail due to Base64 encoding overhead (33% size increase)

## Test Coverage

The test class `wsm_flow_convertToBase64Test` includes tests for:
- Text encoding success
- ContentDocument encoding success
- Both inputs provided (exception)
- No inputs provided (exception)
- Invalid ContentDocumentId (exception)
- Empty text input (exception)
- Whitespace-only text input (exception)
- Bulk encoding
- MIME type detection
- Special characters in text

## License

MIT License - See LICENSE file for details.

## Author

WSM API Tools

# WSM API Tools - Convert to Base64 In Flow

## Overview
Create a Flow-invocable Apex class that accepts either plain text or a ContentDocumentId and returns a Base64 encoded string for use in REST API integrations.

## Requirements Summary
- **Class Name**: `wsm_apitools_flow_converttobase64_in_flow`
- **Input**: Either text OR ContentDocumentId (mutually exclusive)
- **Output**: Base64 encoded string
- **Validation**: Throw exception if both inputs provided or neither provided
- **Error Handling**: Throw exceptions for invalid ContentDocumentId or empty inputs
- **Deployment Target**: Texicare Production Org
- **GitHub Repo**: WSM Convert to Base 64 In Flow

---

## Architecture

### Class Diagram

```mermaid
classDiagram
    class wsm_apitools_flow_converttobase64_in_flow {
        +encode List~Request~ requests : List~Result~
    }
    class Request {
        +String textInput
        +Id contentDocumentId
    }
    class Result {
        +String base64Output
        +String mimeType
        +String fileName
    }
    wsm_apitools_flow_converttobase64_in_flow --> Request : uses
    wsm_apitools_flow_converttobase64_in_flow --> Result : returns
```

### Flow Integration Diagram

```mermaid
flowchart TD
    A[Flow Starts] --> B{Input Type?}
    B -->|Text Input| C[Pass textInput to Converter]
    B -->|ContentDocumentId| D[Pass contentDocumentId to Converter]
    C --> E[wsm_apitools_flow_converttobase64_in_flow.encode]
    D --> E
    E --> F{Validation}
    F -->|Both inputs provided| G[Throw Exception]
    F -->|Neither input provided| G
    F -->|Invalid ContentDocumentId| G
    F -->|Valid| H{Process Input}
    H -->|Text| I[EncodingUtil.base64Encode - text as Blob]
    H -->|ContentDoc| J[Query ContentVersion]
    J --> K[EncodingUtil.base64Encode - VersionData]
    I --> L[Return Result with base64Output]
    K --> M[Return Result with base64Output + mimeType + fileName]
    L --> N[Flow Continues]
    M --> N
```

---

## File Structure

```
force-app/main/default/classes/
├── wsm_apitools_flow_converttobase64_in_flow.cls
├── wsm_apitools_flow_converttobase64_in_flow.cls-meta.xml
├── wsm_apitools_flow_converttobase64_in_flowTest.cls
└── wsm_apitools_flow_converttobase64_in_flowTest.cls-meta.xml
```

---

## Class Design

### wsm_apitools_flow_converttobase64_in_flow.cls

```apex
public with sharing class wsm_apitools_flow_converttobase64_in_flow {
    
    // Inner class for Flow input parameters
    public class Request {
        @InvocableVariable(label='Text Input' description='Plain text to encode as Base64')
        public String textInput;
        
        @InvocableVariable(label='Content Document Id' description='Id of the ContentDocument to encode')
        public Id contentDocumentId;
    }
    
    // Inner class for Flow output parameters
    public class Result {
        @InvocableVariable(label='Base64 Output' description='The Base64 encoded string')
        public String base64Output;
        
        @InvocableVariable(label='MIME Type' description='The MIME type of the file - only populated for ContentDocument')
        public String mimeType;
        
        @InvocableVariable(label='File Name' description='The original file name - only populated for ContentDocument')
        public String fileName;
    }
    
    @InvocableMethod(label='WSM Convert to Base64'
                     description='Encodes text or file content to Base64 for REST API usage'
                     category='WSM API Tools')
    public static List<Result> encode(List<Request> requests) {
        // Implementation logic
    }
}
```

### Key Implementation Details

1. **Input Validation**:
   - Check if both `textInput` and `contentDocumentId` are provided → throw exception
   - Check if neither input is provided → throw exception
   - Validate `contentDocumentId` exists in database → throw exception if not found

2. **Text Encoding**:
   - Convert String to Blob using `Blob.valueOf(textInput)`
   - Encode using `EncodingUtil.base64Encode()`
   - Return result with only `base64Output` populated

3. **ContentDocument Encoding**:
   - Query `ContentVersion` where `ContentDocumentId = :contentDocumentId` and `IsLatest = true`
   - Get `VersionData` (Blob), `FileType`, and `Title`
   - Encode `VersionData` using `EncodingUtil.base64Encode()`
   - Return result with `base64Output`, `mimeType`, and `fileName` populated

---

## Test Class Design

### wsm_apitools_flow_converttobase64_in_flowTest.cls

| Test Method | Scenario | Expected Result |
|------------|----------|-----------------|
| `testEncodeText_Success` | Valid text input | Returns Base64 encoded string |
| `testEncodeContentDocument_Success` | Valid ContentDocumentId | Returns Base64 + mimeType + fileName |
| `testBothInputsProvided_ThrowsException` | Both text and ContentDocumentId | Throws exception |
| `testNoInputsProvided_ThrowsException` | Neither input provided | Throws exception |
| `testInvalidContentDocumentId_ThrowsException` | Non-existent ContentDocumentId | Throws exception |
| `testEmptyTextInput_ThrowsException` | Empty string for textInput | Throws exception |
| `testBulkEncode_Success` | Multiple requests in list | All processed correctly |

### Test Data Setup
- Create a `ContentVersion` record with test data to simulate file content
- The `ContentDocumentId` is auto-generated when `ContentVersion` is inserted

---

## Exception Messages

| Scenario | Exception Message |
|----------|------------------|
| Both inputs provided | `Cannot provide both textInput and contentDocumentId. Please provide only one.` |
| Neither input provided | `Either textInput or contentDocumentId must be provided.` |
| Empty text | `textInput cannot be empty or blank.` |
| Invalid ContentDocumentId | `No ContentDocument found with Id: {id}` |

---

## Usage in Flow

### Screen Flow Example
1. Add an **Action** element
2. Search for **Encode to Base64**
3. Configure inputs:
   - Set `textInput` OR `contentDocumentId` (not both)
4. Store outputs:
   - `base64Output` - Use in HTTP Callout body
   - `mimeType` - Use in Content-Type header (if file)
   - `fileName` - Use as needed

### Sample REST API Body Construction
```
{
  "fileName": "{!fileName}",
  "contentType": "{!mimeType}",
  "base64Data": "{!base64Output}"
}
```

---

## Considerations

1. **Governor Limits**: Large files may hit heap size limits. The standard Apex heap size is 6MB (sync) or 12MB (async). Files larger than ~4MB may fail due to Base64 encoding overhead.

2. **Bulkification**: The class handles bulk requests from Flows properly by processing a list of requests.

3. **Security**: Uses `with sharing` to respect record-level security on ContentVersion.

---

## Deployment Plan

### Step 1: Deploy to Texicare Production
```bash
# Ensure authenticated to Texicare Production org
sf org login web --alias texicare

# Deploy the classes
sf project deploy start --source-dir force-app/main/default/classes --target-org texicare

# Run tests to validate
sf apex run test --class-names wsm_apitools_flow_converttobase64_in_flowTest --target-org texicare --wait 10
```

### Step 2: Create GitHub Repository
1. Create new repo: **WSM Convert to Base 64 In Flow**
2. Initialize with README
3. Push code to repository

```bash
# Initialize git if needed
git init

# Add remote
git remote add origin https://github.com/[ORGANIZATION]/WSM-Convert-to-Base-64-In-Flow.git

# Add files and commit
git add .
git commit -m "Initial commit: WSM Convert to Base64 In Flow - Flow-invocable Apex class"

# Push to GitHub
git push -u origin main
```

---

## Files to Create

| File | Description |
|------|-------------|
| `wsm_apitools_flow_converttobase64_in_flow.cls` | Main Apex class with @InvocableMethod |
| `wsm_apitools_flow_converttobase64_in_flow.cls-meta.xml` | Metadata for main class (API v62.0) |
| `wsm_apitools_flow_converttobase64_in_flowTest.cls` | Test class with 100% coverage |
| `wsm_apitools_flow_converttobase64_in_flowTest.cls-meta.xml` | Metadata for test class |

---

## Summary

This plan creates a reusable Flow-invocable Apex utility for Base64 encoding that:
- Accepts text or file content from ContentDocument
- Returns encoded data suitable for REST API payloads
- Follows Salesforce naming conventions (wsm_apitools_flow_*)
- Will be deployed to Texicare Production and stored in GitHub

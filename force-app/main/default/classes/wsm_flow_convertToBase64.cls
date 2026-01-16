/**
 * @description Flow-invocable Apex class that converts text or file content to Base64 encoding.
 *              Useful for preparing data for REST API payloads.
 * @author We Summit Mountains
 * @date 2026-01-07
 */
public with sharing class wsm_flow_convertToBase64 {
    
    /**
     * @description Input parameters for the Flow action
     */
    public class Request {
        @InvocableVariable(label='Text Input' description='Plain text to encode as Base64. Cannot be used with Content Document Id.')
        public String textInput;
        
        @InvocableVariable(label='Content Document Id' description='Id of the ContentDocument to encode. Cannot be used with Text Input.')
        public Id contentDocumentId;
    }
    
    /**
     * @description Output parameters for the Flow action
     */
    public class Result {
        @InvocableVariable(label='Base64 Output' description='The Base64 encoded string')
        public String base64Output;
        
        @InvocableVariable(label='MIME Type' description='The MIME type of the file (only populated for ContentDocument)')
        public String mimeType;
        
        @InvocableVariable(label='File Name' description='The original file name (only populated for ContentDocument)')
        public String fileName;
    }
    
    /**
     * @description Custom exception for validation errors
     */
    public class Base64EncoderException extends Exception {}
    
    /**
     * @description Encodes text or file content to Base64 format
     * @param requests List of Request objects containing either textInput or contentDocumentId
     * @return List of Result objects containing the Base64 encoded data
     * @throws Base64EncoderException if validation fails or content cannot be found
     */
    @InvocableMethod(label='WSM Convert to Base64' 
                     description='Encodes text or file content to Base64 for REST API usage. Provide either Text Input OR Content Document Id, not both.'
                     category='WSM API Tools')
    public static List<Result> encode(List<Request> requests) {
        List<Result> results = new List<Result>();
        
        // Collect ContentDocumentIds for bulk query
        Set<Id> contentDocumentIds = new Set<Id>();
        for (Request req : requests) {
            if (req.contentDocumentId != null) {
                contentDocumentIds.add(req.contentDocumentId);
            }
        }
        
        // Bulk query ContentVersions if needed
        Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>();
        if (!contentDocumentIds.isEmpty()) {
            for (ContentVersion cv : [
                SELECT Id, ContentDocumentId, VersionData, FileType, Title, FileExtension
                FROM ContentVersion 
                WHERE ContentDocumentId IN :contentDocumentIds 
                AND IsLatest = true
                WITH SECURITY_ENFORCED
            ]) {
                contentVersionMap.put(cv.ContentDocumentId, cv);
            }
        }
        
        // Process each request
        for (Request req : requests) {
            results.add(processRequest(req, contentVersionMap));
        }
        
        return results;
    }
    
    /**
     * @description Processes a single request and returns the encoded result
     * @param req The request to process
     * @param contentVersionMap Map of ContentDocumentId to ContentVersion
     * @return Result containing the Base64 encoded data
     */
    private static Result processRequest(Request req, Map<Id, ContentVersion> contentVersionMap) {
        // Validate inputs
        validateRequest(req, contentVersionMap);
        
        Result result = new Result();
        
        if (String.isNotBlank(req.textInput)) {
            // Encode text input
            result.base64Output = encodeText(req.textInput);
        } else {
            // Encode file content
            ContentVersion cv = contentVersionMap.get(req.contentDocumentId);
            result.base64Output = EncodingUtil.base64Encode(cv.VersionData);
            result.mimeType = getMimeType(cv.FileType, cv.FileExtension);
            result.fileName = cv.Title + (String.isNotBlank(cv.FileExtension) ? '.' + cv.FileExtension : '');
        }
        
        return result;
    }
    
    /**
     * @description Validates the request parameters
     * @param req The request to validate
     * @param contentVersionMap Map of ContentDocumentId to ContentVersion
     * @throws Base64EncoderException if validation fails
     */
    private static void validateRequest(Request req, Map<Id, ContentVersion> contentVersionMap) {
        Boolean hasTextInput = String.isNotBlank(req.textInput);
        Boolean hasContentDocId = req.contentDocumentId != null;
        
        // Check if both inputs are provided
        if (hasTextInput && hasContentDocId) {
            throw new Base64EncoderException('Cannot provide both textInput and contentDocumentId. Please provide only one.');
        }
        
        // Check if neither input is provided
        if (!hasTextInput && !hasContentDocId) {
            throw new Base64EncoderException('Either textInput or contentDocumentId must be provided.');
        }
        
        // If ContentDocumentId is provided, verify it exists
        if (hasContentDocId && !contentVersionMap.containsKey(req.contentDocumentId)) {
            throw new Base64EncoderException('No ContentDocument found with Id: ' + req.contentDocumentId);
        }
    }
    
    /**
     * @description Encodes a text string to Base64
     * @param text The text to encode
     * @return Base64 encoded string
     */
    private static String encodeText(String text) {
        Blob textBlob = Blob.valueOf(text);
        return EncodingUtil.base64Encode(textBlob);
    }
    
    /**
     * @description Determines the MIME type based on file type and extension
     * @param fileType The Salesforce FileType value
     * @param fileExtension The file extension
     * @return The corresponding MIME type
     */
    private static String getMimeType(String fileType, String fileExtension) {
        // Common MIME type mappings
        Map<String, String> mimeTypes = new Map<String, String>{
            'PDF' => 'application/pdf',
            'WORD' => 'application/msword',
            'WORD_X' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            'EXCEL' => 'application/vnd.ms-excel',
            'EXCEL_X' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            'POWER_POINT' => 'application/vnd.ms-powerpoint',
            'POWER_POINT_X' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
            'PNG' => 'image/png',
            'JPG' => 'image/jpeg',
            'JPEG' => 'image/jpeg',
            'GIF' => 'image/gif',
            'BMP' => 'image/bmp',
            'SVG' => 'image/svg+xml',
            'TEXT' => 'text/plain',
            'CSV' => 'text/csv',
            'HTML' => 'text/html',
            'XML' => 'application/xml',
            'JSON' => 'application/json',
            'ZIP' => 'application/zip',
            'MP3' => 'audio/mpeg',
            'MP4' => 'video/mp4',
            'MOV' => 'video/quicktime'
        };
        
        // Try to match by FileType first
        if (String.isNotBlank(fileType) && mimeTypes.containsKey(fileType.toUpperCase())) {
            return mimeTypes.get(fileType.toUpperCase());
        }
        
        // Fall back to extension mapping
        if (String.isNotBlank(fileExtension)) {
            String ext = fileExtension.toUpperCase();
            if (mimeTypes.containsKey(ext)) {
                return mimeTypes.get(ext);
            }
            // Handle docx, xlsx, pptx
            if (ext == 'DOCX') return mimeTypes.get('WORD_X');
            if (ext == 'XLSX') return mimeTypes.get('EXCEL_X');
            if (ext == 'PPTX') return mimeTypes.get('POWER_POINT_X');
        }
        
        // Default to binary stream if unknown
        return 'application/octet-stream';
    }
}

/**
 * @description Flow-invocable Apex class that converts Base64 encoded strings back to plain text.
 *              Useful for decoding data received from REST API responses.
 * @author We Summit Mountains
 * @date 2026-02-02
 */
public with sharing class wsm_flow_convertFromBase64 {
    
    /**
     * @description Input parameters for the Flow action
     */
    public class Request {
        @InvocableVariable(label='Base64 Input' description='Base64 encoded string to decode' required=true)
        public String base64Input;
    }
    
    /**
     * @description Output parameters for the Flow action
     */
    public class Result {
        @InvocableVariable(label='Decoded Text' description='The decoded plain text string')
        public String decodedText;
        
        @InvocableVariable(label='Is Success' description='Indicates if decoding was successful')
        public Boolean isSuccess;
        
        @InvocableVariable(label='Error Message' description='Error message if decoding failed')
        public String errorMessage;
    }
    
    /**
     * @description Custom exception for validation and decoding errors
     */
    public class Base64DecoderException extends Exception {}
    
    /**
     * @description Decodes Base64 encoded strings to plain text
     * @param requests List of Request objects containing base64Input
     * @return List of Result objects containing the decoded text
     */
    @InvocableMethod(label='WSM Convert from Base64' 
                     description='Decodes Base64 encoded strings back to plain text for use in Flows.'
                     category='WSM API Tools')
    public static List<Result> decode(List<Request> requests) {
        List<Result> results = new List<Result>();
        
        for (Request req : requests) {
            results.add(processRequest(req));
        }
        
        return results;
    }
    
    /**
     * @description Processes a single request and returns the decoded result
     * @param req The request to process
     * @return Result containing the decoded text
     */
    private static Result processRequest(Request req) {
        Result result = new Result();
        
        try {
            // Validate input
            validateRequest(req);
            
            // Decode the Base64 string
            Blob decodedBlob = EncodingUtil.base64Decode(req.base64Input);
            result.decodedText = decodedBlob.toString();
            result.isSuccess = true;
            
        } catch (Base64DecoderException e) {
            result.isSuccess = false;
            result.errorMessage = e.getMessage();
        } catch (Exception e) {
            result.isSuccess = false;
            result.errorMessage = 'Failed to decode Base64: ' + e.getMessage();
        }
        
        return result;
    }
    
    /**
     * @description Validates the request parameters
     * @param req The request to validate
     * @throws Base64DecoderException if validation fails
     */
    private static void validateRequest(Request req) {
        if (String.isBlank(req.base64Input)) {
            throw new Base64DecoderException('Base64 Input is required and cannot be blank.');
        }
        
        // Basic validation for valid Base64 characters
        String base64Pattern = '^[A-Za-z0-9+/]*={0,2}$';
        Pattern p = Pattern.compile(base64Pattern);
        Matcher m = p.matcher(req.base64Input.trim());
        
        if (!m.matches()) {
            throw new Base64DecoderException('Invalid Base64 format. Input contains invalid characters.');
        }
    }
}

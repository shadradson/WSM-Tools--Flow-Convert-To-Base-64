/**
 * @description Test class for wsm_flow_convertFromBase64
 * @author We Summit Mountains
 * @date 2026-02-02
 */
@IsTest
private class wsm_flow_convertFromBase64Test {
    
    /**
     * @description Test decoding Base64 to text - success scenario
     */
    @IsTest
    static void testDecode_Success() {
        // Arrange
        String originalText = 'Hello, World!';
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(originalText));
        
        wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
        req.base64Input = base64Encoded;
        
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(true, results[0].isSuccess, 'Decoding should succeed');
        System.assertEquals(originalText, results[0].decodedText, 'Decoded text should match original');
        System.assertEquals(null, results[0].errorMessage, 'Error message should be null on success');
    }
    
    /**
     * @description Test decoding with blank input - error scenario
     */
    @IsTest
    static void testDecode_BlankInput() {
        // Arrange
        wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
        req.base64Input = '';
        
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].isSuccess, 'Decoding should fail');
        System.assert(results[0].errorMessage.contains('required'), 'Error message should indicate input is required');
    }
    
    /**
     * @description Test decoding with null input - error scenario
     */
    @IsTest
    static void testDecode_NullInput() {
        // Arrange
        wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
        req.base64Input = null;
        
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(false, results[0].isSuccess, 'Decoding should fail');
        System.assertNotEquals(null, results[0].errorMessage, 'Error message should be present');
    }
    
    /**
     * @description Test decoding with invalid Base64 characters - error scenario
     */
    @IsTest
    static void testDecode_InvalidCharacters() {
        // Arrange
        wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
        req.base64Input = 'Invalid!@#$%Base64';
        
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(false, results[0].isSuccess, 'Decoding should fail');
        System.assert(results[0].errorMessage.contains('Invalid Base64'), 'Error message should indicate invalid format');
    }
    
    /**
     * @description Test decoding multiple requests - bulk scenario
     */
    @IsTest
    static void testDecode_BulkRequests() {
        // Arrange
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>();
        List<String> originalTexts = new List<String>{ 'Text One', 'Text Two', 'Text Three' };
        
        for (String text : originalTexts) {
            wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
            req.base64Input = EncodingUtil.base64Encode(Blob.valueOf(text));
            requests.add(req);
        }
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(3, results.size(), 'Should return three results');
        for (Integer i = 0; i < results.size(); i++) {
            System.assertEquals(true, results[i].isSuccess, 'All decodings should succeed');
            System.assertEquals(originalTexts[i], results[i].decodedText, 'Decoded text should match original at index ' + i);
        }
    }
    
    /**
     * @description Test decoding special characters and unicode
     */
    @IsTest
    static void testDecode_SpecialCharacters() {
        // Arrange
        String originalText = 'Special chars: áéíóú 日本語 emoji: 🎉';
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(originalText));
        
        wsm_flow_convertFromBase64.Request req = new wsm_flow_convertFromBase64.Request();
        req.base64Input = base64Encoded;
        
        List<wsm_flow_convertFromBase64.Request> requests = new List<wsm_flow_convertFromBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertFromBase64.Result> results = wsm_flow_convertFromBase64.decode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(true, results[0].isSuccess, 'Decoding should succeed');
        System.assertEquals(originalText, results[0].decodedText, 'Decoded text should preserve special characters');
    }
}

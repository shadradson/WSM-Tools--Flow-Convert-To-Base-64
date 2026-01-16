/**
 * @description Test class for wsm_flow_convertToBase64
 * @author We Summit Mountains
 * @date 2026-01-07
 */
@IsTest
private class wsm_flow_convertToBase64Test {
    
    /**
     * @description Test encoding plain text input - success scenario
     */
    @IsTest
    static void testEncodeText_Success() {
        // Arrange
        String testText = 'Hello, World!';
        String expectedBase64 = EncodingUtil.base64Encode(Blob.valueOf(testText));
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.textInput = testText;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertToBase64.Result> results = wsm_flow_convertToBase64.encode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(expectedBase64, results[0].base64Output, 'Base64 output should match expected encoding');
        System.assertEquals(null, results[0].mimeType, 'MIME type should be null for text input');
        System.assertEquals(null, results[0].fileName, 'File name should be null for text input');
    }
    
    /**
     * @description Test encoding ContentDocument - success scenario
     */
    @IsTest
    static void testEncodeContentDocument_Success() {
        // Arrange
        String testContent = 'Test file content for Base64 encoding';
        Blob testBlob = Blob.valueOf(testContent);
        String expectedBase64 = EncodingUtil.base64Encode(testBlob);
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'TestDocument';
        cv.PathOnClient = 'TestDocument.txt';
        cv.VersionData = testBlob;
        insert cv;
        
        // Query to get the ContentDocumentId
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.contentDocumentId = cv.ContentDocumentId;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertToBase64.Result> results = wsm_flow_convertToBase64.encode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(expectedBase64, results[0].base64Output, 'Base64 output should match expected encoding');
        System.assertNotEquals(null, results[0].mimeType, 'MIME type should be populated for ContentDocument');
        System.assertEquals('TestDocument.txt', results[0].fileName, 'File name should match the original document');
    }
    
    /**
     * @description Test that providing both inputs throws an exception
     */
    @IsTest
    static void testBothInputsProvided_ThrowsException() {
        // Arrange
        String testContent = 'Test file content';
        Blob testBlob = Blob.valueOf(testContent);
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'TestDocument';
        cv.PathOnClient = 'TestDocument.txt';
        cv.VersionData = testBlob;
        insert cv;
        
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.textInput = 'Some text';
        req.contentDocumentId = cv.ContentDocumentId;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act & Assert
        Test.startTest();
        try {
            wsm_flow_convertToBase64.encode(requests);
            System.assert(false, 'Expected exception was not thrown');
        } catch (wsm_flow_convertToBase64.Base64EncoderException e) {
            System.assert(e.getMessage().contains('Cannot provide both'), 'Error message should indicate both inputs were provided');
        }
        Test.stopTest();
    }
    
    /**
     * @description Test that providing no inputs throws an exception
     */
    @IsTest
    static void testNoInputsProvided_ThrowsException() {
        // Arrange
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        // Both textInput and contentDocumentId are null
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act & Assert
        Test.startTest();
        try {
            wsm_flow_convertToBase64.encode(requests);
            System.assert(false, 'Expected exception was not thrown');
        } catch (wsm_flow_convertToBase64.Base64EncoderException e) {
            System.assert(e.getMessage().contains('must be provided'), 'Error message should indicate input is required');
        }
        Test.stopTest();
    }
    
    /**
     * @description Test that an invalid ContentDocumentId throws an exception
     */
    @IsTest
    static void testInvalidContentDocumentId_ThrowsException() {
        // Arrange
        // Create a fake ContentDocument ID that doesn't exist
        // Using a valid ID format but for a non-existent record
        Id fakeContentDocId = '069000000000001AAA';
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.contentDocumentId = fakeContentDocId;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act & Assert
        Test.startTest();
        try {
            wsm_flow_convertToBase64.encode(requests);
            System.assert(false, 'Expected exception was not thrown');
        } catch (wsm_flow_convertToBase64.Base64EncoderException e) {
            System.assert(e.getMessage().contains('No ContentDocument found'), 'Error message should indicate document not found');
        }
        Test.stopTest();
    }
    
    /**
     * @description Test that an empty text input throws an exception
     */
    @IsTest
    static void testEmptyTextInput_ThrowsException() {
        // Arrange
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.textInput = '';  // Empty string
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act & Assert
        Test.startTest();
        try {
            wsm_flow_convertToBase64.encode(requests);
            System.assert(false, 'Expected exception was not thrown');
        } catch (wsm_flow_convertToBase64.Base64EncoderException e) {
            System.assert(e.getMessage().contains('must be provided'), 'Error message should indicate input is required');
        }
        Test.stopTest();
    }
    
    /**
     * @description Test that whitespace-only text input throws an exception
     */
    @IsTest
    static void testWhitespaceTextInput_ThrowsException() {
        // Arrange
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.textInput = '   ';  // Whitespace only
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act & Assert
        Test.startTest();
        try {
            wsm_flow_convertToBase64.encode(requests);
            System.assert(false, 'Expected exception was not thrown');
        } catch (wsm_flow_convertToBase64.Base64EncoderException e) {
            System.assert(e.getMessage().contains('must be provided'), 'Error message should indicate input is required');
        }
        Test.stopTest();
    }
    
    /**
     * @description Test bulk encoding with multiple requests
     */
    @IsTest
    static void testBulkEncode_Success() {
        // Arrange
        String testText1 = 'First text to encode';
        String testText2 = 'Second text to encode';
        String testFileContent = 'File content to encode';
        
        String expectedBase64_1 = EncodingUtil.base64Encode(Blob.valueOf(testText1));
        String expectedBase64_2 = EncodingUtil.base64Encode(Blob.valueOf(testText2));
        String expectedBase64_3 = EncodingUtil.base64Encode(Blob.valueOf(testFileContent));
        
        // Create a ContentVersion
        ContentVersion cv = new ContentVersion();
        cv.Title = 'BulkTestDoc';
        cv.PathOnClient = 'BulkTestDoc.pdf';
        cv.VersionData = Blob.valueOf(testFileContent);
        insert cv;
        
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        
        // Create multiple requests
        wsm_flow_convertToBase64.Request req1 = new wsm_flow_convertToBase64.Request();
        req1.textInput = testText1;
        
        wsm_flow_convertToBase64.Request req2 = new wsm_flow_convertToBase64.Request();
        req2.textInput = testText2;
        
        wsm_flow_convertToBase64.Request req3 = new wsm_flow_convertToBase64.Request();
        req3.contentDocumentId = cv.ContentDocumentId;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req1, req2, req3 };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertToBase64.Result> results = wsm_flow_convertToBase64.encode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(3, results.size(), 'Should return three results');
        System.assertEquals(expectedBase64_1, results[0].base64Output, 'First text should be encoded correctly');
        System.assertEquals(expectedBase64_2, results[1].base64Output, 'Second text should be encoded correctly');
        System.assertEquals(expectedBase64_3, results[2].base64Output, 'File content should be encoded correctly');
        System.assertEquals(null, results[0].mimeType, 'First result MIME type should be null');
        System.assertEquals(null, results[1].mimeType, 'Second result MIME type should be null');
        System.assertNotEquals(null, results[2].mimeType, 'Third result MIME type should be populated');
    }
    
    /**
     * @description Test encoding various file types for MIME type detection
     */
    @IsTest
    static void testMimeTypeDetection() {
        // Arrange - Create a PDF file
        ContentVersion cvPdf = new ContentVersion();
        cvPdf.Title = 'TestPDF';
        cvPdf.PathOnClient = 'TestPDF.pdf';
        cvPdf.VersionData = Blob.valueOf('PDF content');
        insert cvPdf;
        
        cvPdf = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cvPdf.Id];
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.contentDocumentId = cvPdf.ContentDocumentId;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertToBase64.Result> results = wsm_flow_convertToBase64.encode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertNotEquals(null, results[0].mimeType, 'MIME type should be detected');
        System.assertEquals('TestPDF.pdf', results[0].fileName, 'File name should include extension');
    }
    
    /**
     * @description Test encoding special characters in text
     */
    @IsTest
    static void testSpecialCharactersInText() {
        // Arrange
        String testText = 'Special chars: äöü ñ 日本語 emoji: 😀 symbols: @#$%^&*()';
        String expectedBase64 = EncodingUtil.base64Encode(Blob.valueOf(testText));
        
        wsm_flow_convertToBase64.Request req = new wsm_flow_convertToBase64.Request();
        req.textInput = testText;
        
        List<wsm_flow_convertToBase64.Request> requests = new List<wsm_flow_convertToBase64.Request>{ req };
        
        // Act
        Test.startTest();
        List<wsm_flow_convertToBase64.Result> results = wsm_flow_convertToBase64.encode(requests);
        Test.stopTest();
        
        // Assert
        System.assertEquals(expectedBase64, results[0].base64Output, 'Special characters should be encoded correctly');
    }
}

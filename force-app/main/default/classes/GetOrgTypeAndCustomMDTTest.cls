@isTest
private class GetOrgTypeAndCustomMDTTest {

    /**
     * @description 
     *    Unit test for GetEnvTypeAndCustomMDT.envTypeAndMDTRecords method.
     *    This test validates the returned map includes the expected keys and values.
     *    It uses seeAllData=true because CMDT records cannot be inserted in tests.
     */
    @SuppressWarnings('PMD.ApexUnitTestShouldNotUseSeeAllDataTrue') // Required for accessing Custom Metadata records in test, as DML on meta data is not alloawed via apex
    @isTest(seeAllData=true) // Required for accessing Custom Metadata records in test
    static void testEnvTypeAndMDTRecords() {
        // Retrieve a System Administrator user to run the test under elevated privileges
        User runAsUser = [
            SELECT Id 
            FROM User 
            WHERE IsActive = true 
            AND Profile.Name = 'System Administrator' 
            LIMIT 1
        ];

        System.runAs(runAsUser) {
            // Use the correct Custom Metadata Type API name
            String customMDTAPIName = 'SelfServeKey__mdt';

            // Execute the method within test context
            Test.startTest();
            Map<String, Object> result = GetEnvTypeAndCustomMDT.envTypeAndMDTRecords(customMDTAPIName);
            Test.stopTest();

            // Validate result map is not null
            System.assertNotEquals(null, result, 'Result map should not be null');

            // Validate presence of expected keys
            System.assert(result.containsKey('environment'), 'Result should contain "environment" key');
            System.assert(result.containsKey('ListCustomMDTRecords'), 'Result should contain "ListCustomMDTRecords" key');

            // Validate list of CMDT records
            List<Object> records = (List<Object>) result.get('ListCustomMDTRecords');
            System.assert(records != null && records.size() > 0, 'ListCustomMDTRecords should not be empty');
        }
    }
}
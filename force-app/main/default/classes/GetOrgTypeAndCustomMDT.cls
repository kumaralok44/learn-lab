public with sharing class GetOrgTypeAndCustomMDT {

    /**
     * @description 
     *    Fetches environment information and custom metadata records dynamically
     *    based on the provided Custom Metadata API name. 
     *    This method is optimized for LWC consumption.
     * 
     * @param customMDTAPIName The API name of the Custom Metadata Type
     * @return A Map containing the environment and list of matching CMDT records
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> envTypeAndMDTRecords(String customMDTAPIName) {
        // Prepare result map to hold final output
        // //  @return result variable
        Map<String, Object> result = new Map<String, Object>();

        // Get org-specific environment details
        Map<String, Object> outMapResult = getUrlDetails();

        // Add 'environment' key to result if it exists in the URL details
        if (outMapResult != null && outMapResult.containsKey('environment')) {
            result.put('environment', outMapResult.get('environment'));
        }

        // Get fields of the custom metadata type dynamically
        Map<String, Schema.SObjectField> fieldMap = 
            Schema.getGlobalDescribe().get(customMDTAPIName)
                .getDescribe().fields.getMap();

        // Collect field API names into a list
        List<String> fieldNames = new List<String>();
        for (String fieldName : fieldMap.keySet()) {
            fieldNames.add(fieldName);
        }

        // Join all field names to use in dynamic SOQL
        String metafields = String.join(fieldNames, ',');

        // Compose dynamic SOQL query to fetch CMDT records
        String query = 'SELECT ' + metafields + ' FROM ' + customMDTAPIName;

        // Execute the query and fetch records
        @SuppressWarnings('PMD.ApexSOQLInjection')  //Using this to amke query dynamic
        List<SObject> listMDTRecords = Database.query(query);

        // Add records to result map
        result.put('ListCustomMDTRecords', listMDTRecords);

        // Return the final result
        return result;
    }

    /**
     * @description 
     *    Invokes MyAccountLinkedServices to get environment-related details 
     *    like SandboxName, DomainUrl, and environment key.
     *
     * @return Map<String, Object> containing org/environment details
     */
    public static Map<String, Object> getUrlDetails() {
        Map<String, Object> inputMap = new Map<String, Object>();
        //  @return outmap varable
        Map<String, Object> outMap = new Map<String, Object>();

        // Invoke integration method to fetch org-specific metadata
        MyAccountLinkedServices service = new MyAccountLinkedServices();
        service.invokeMethod('getUrlDetails', inputMap, outMap, null);

        return outMap;
    }
}
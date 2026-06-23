public with sharing class LoanCalloutService {

    // Annotazione obbligatoria per abilitare i callout nei metodi asincroni future
    @future(callout=true)
    public static void updateInterestRateAsync(List<Id> requestIds) {
        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // Endpoint BCE per l’ultimo tasso ufficiale (Main refinancing operations)
        request.setEndpoint('https://europa.eu');
        request.setMethod('GET');
        request.setHeader('Accept', 'application/json');
        
        try {
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200) {
                // JSON Parsing (SDMX-JSON)
                Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                
                List<Object> dataSetsList = (List<Object>) results.get('dataSets');
                Map<String, Object> dataSetsArray = (Map<String, Object>) dataSetsList[0];
                Map<String, Object> series = (Map<String, Object>) dataSetsArray.get('series');
                
                // Il dato effettivo si trova nella serie "0:0:0:0:0:0:0", osservazione "0"
                Map<String, Object> specificSeries = (Map<String, Object>) series.get('0:0:0:0:0:0:0');
                Map<String, Object> observations = (Map<String, Object>) specificSeries.get('observations');
                List<Object> obsValue = (List<Object>) observations.get('0');
                
                // Estrazione del tasso numerico restituito dalla BCE
                Decimal bceRate = Decimal.valueOf(String.valueOf(obsValue[0]));
                
                // Calcolo tasso finale: Tasso BCE + 2.0% di Spread Bancario
                Decimal finalRate = bceRate + 2.0;
                
                // Esecuzione query SOQL per recuperare le pratiche in lavorazione
                List<Loan_Request__c> requestsToUpdate = [
                    SELECT Id, Annual_Interest_Rate__c 
                    FROM Loan_Request__c 
                    WHERE Id IN :requestIds
                ];
                
                // Iterazione e aggiornamento del tasso
                for (Loan_Request__c lr : requestsToUpdate) {
                    lr.Annual_Interest_Rate__c = finalRate;
                }
                
                // DML Update massivo sui record
                if (!requestsToUpdate.isEmpty()) {
                    update requestsToUpdate;
                }
            } else {
                System.debug('Errore API BCE. Status Code: ' + response.getStatusCode());
            }
        } catch (Exception e) {
            System.debug('Eccezione durante il Callout HTTP: ' + e.getMessage());
        }
    }
}
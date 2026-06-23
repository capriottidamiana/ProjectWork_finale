public with sharing class ComplianceCalloutService {

    @future(callout=true)
    public static void predictCustomerCountryAsync(List<Id> accountIds) {
        // 1. Recupero dei dati anagrafici (FirstName) tramite SOQL query
        List<Account> accountsToProcess = [
            SELECT Id, FirstName, Estimated_Country__c 
            FROM Account 
            WHERE Id IN :accountIds
        ];

        List<Account> accountsToUpdate = new List<Account>();

        Http http = new Http();

        for (Account accountRecord : accountsToProcess) {
            // Salta i record che non hanno il nome valorizzato
            if (String.isBlank(accountRecord.FirstName)) {
                continue;
            }

            HttpRequest request = new HttpRequest();
            // Concatenazione dell'endpoint con il FirstName del cliente (codificato per gli URL)
            request.setEndpoint('https://api.nationalize.io/?name=' + EncodingUtil.urlEncode(accountRecord.FirstName, 'UTF-8'));
            request.setMethod('GET');
            request.setHeader('Accept', 'application/json');

            try {
                HttpResponse response = http.send(request);

                if (response.getStatusCode() == 200) {
                    // SNIPPET RICHIESTO: Navigazione e parsing del JSON
                    Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                    List<Object> countryList = (List<Object>) root.get('country');
                    
                    if (countryList != null && !countryList.isEmpty()) {
                        // Isolamento del primo oggetto contenuto nell'array JSON
                        Map<String, Object> firstCountry = (Map<String, Object>) countryList[0];
                        String extractedCountryId = (String) firstCountry.get('country_id');
                        accountRecord.Estimated_Country__c = extractedCountryId;
                    } else {
                        accountRecord.Estimated_Country__c = 'N/A';
                    }
                    
                    accountsToUpdate.add(accountRecord);
                } else {
                    System.debug('Errore API Nationalize. Status Code: ' + response.getStatusCode());
                }
            } catch (Exception e) {
                System.debug('Eccezione durante il Callout di profilazione: ' + e.getMessage());
            }
        }

        // 2. Salvataggio definitivo dei dati nel database tramite DML Update
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }
}
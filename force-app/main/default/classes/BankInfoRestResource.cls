@RestResource(urlMapping='/BankDetails/*')
global without sharing class BankInfoRestResource {

    @HttpGet
    global static Map<String, String> getBankDetails() {
        // Inizializzazione della mappa per contenere i dati istituzionali hardcodati
        Map<String, String> bankInfoMap = new Map<String, String>();
        
        // Popolamento dei dati anagrafici della banca
        bankInfoMap.put('Name', 'SFDITA Bank');
        bankInfoMap.put('Address', 'Via Roma 1, Torino');
        bankInfoMap.put('Swift', 'SFDITAIT22');
        bankInfoMap.put('Status', 'Active');
        
        // Salesforce serializzerà automaticamente questa mappa in formato JSON nella response HTTP
        return bankInfoMap;
    }
}
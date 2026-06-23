public with sharing class AccountTriggerHandler {

    public static void handleAfterInsert(List<Account> newAccounts) {
        List<Id> idsToProcess = new List<Id>();

        for (Account acc : newAccounts) {
            // Isola i record in cui il campo FirstName è valorizzato
            if (String.isNotBlank(acc.FirstName)) {
                idsToProcess.add(acc.Id);
            }
        }

        // Invocazione del metodo asincrono
        if (!idsToProcess.isEmpty()) {
            ComplianceCalloutService.predictCustomerCountryAsync(idsToProcess);
        }
    }
}
trigger LoanRequestTrigger on Loan_Request__c (after insert, after update) {

    // Logica esistente del Task 18 (Chiusura Task su approvazione)
    if (Trigger.isAfter && Trigger.isUpdate) {
        LoanRequestTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
    
    // NUOVA LOGICA TASK 21: Integrazione Tassi BCE
    if (Trigger.isAfter) {
        List<Id> idsToProcess = new List<Id>();
        
        for (Loan_Request__c req : Trigger.new) {
            // Verifichiamo se il campo tasso di interesse annuale è vuoto (null)
            if (req.Annual_Interest_Rate__c == null) {
                
                if (Trigger.isInsert) {
                    idsToProcess.add(req.Id);
                } else if (Trigger.isUpdate) {
                    // In caso di update, lo mandiamo al callout solo se non era già in lavorazione
                    Loan_Request__c oldReq = Trigger.oldMap.get(req.Id);
                    if (oldReq.Annual_Interest_Rate__c != null) {
                        // Impedisce loop infiniti se resettato manualmente
                        continue;
                    }
                    idsToProcess.add(req.Id);
                }
            }
        }
        
        // Se ci sono record da elaborare, invochiamo il metodo future asincrono
        if (!idsToProcess.isEmpty()) {
            LoanCalloutService.updateInterestRateAsync(idsToProcess);
        }
    }
}
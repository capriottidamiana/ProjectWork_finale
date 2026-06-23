public with sharing class TaskTriggerHandler {

    public static void handleAfterInsertUpdate(List<Task> newTasks, Map<Id, Task> oldMap) {
        Set<Id> accountIdsToUpdate = new Set<Id>();
        Map<Id, Date> accountToDateMap = new Map<Id, Date>();

        for (Task t : newTasks) {
            Boolean isCompleted = (t.Status == 'Completed');
            Boolean isLinkedToAccount = (t.WhatId != null && String.valueOf(t.WhatId).startsWith('001'));
            
            Boolean shouldProcess = false;
            if (oldMap == null && isCompleted && isLinkedToAccount) {
                shouldProcess = true; // After Insert
            } else if (oldMap != null && isCompleted && isLinkedToAccount) {
                Task oldTask = oldMap.get(t.Id);
                if (oldTask.Status != 'Completed' || oldTask.ActivityDate != t.ActivityDate) {
                    shouldProcess = true; // After Update
                }
            }

            if (shouldProcess) {
                Date interactionDate = (t.ActivityDate != null) ? t.ActivityDate : Date.today();
                
                if (!accountToDateMap.containsKey(t.WhatId) || interactionDate > accountToDateMap.get(t.WhatId)) {
                    accountToDateMap.put(t.WhatId, interactionDate);
                }
            }
        }

        if (!accountToDateMap.isEmpty()) {
            List<Account> accountsToUpdate = new List<Account>();
            for (Id accId : accountToDateMap.keySet()) {
                accountsToUpdate.add(new Account(
                    Id = accId,
                    Last_Interaction_Date__c = accountToDateMap.get(accId)
                ));
            }
            
            if (!accountsToUpdate.isEmpty()) {
                update accountsToUpdate;
            }
        }
    }

    public static void handleBeforeDelete(List<Task> oldTasks) {
        for (Task t : oldTasks) {
            if (t.Status == 'Completed') {
                t.addError('Impossibile eliminare interazioni già completate.');
            }
        }
    }
}
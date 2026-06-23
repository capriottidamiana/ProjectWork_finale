public with sharing class LoanRequestTriggerHandler {

    public static void handleAfterUpdate(List<Loan_Request__c> newRequests, Map<Id, Loan_Request__c> oldMap) {
        Set<Id> approvedRequestIds = new Set<Id>();

        for (Loan_Request__c req : newRequests) {
            Loan_Request__c oldReq = oldMap.get(req.Id);
            
            if (req.Status__c == 'Approved' && oldReq.Status__c != 'Approved') {
                approvedRequestIds.add(req.Id);
            }
        }

        if (approvedRequestIds.isEmpty()) {
            return;
        }

        List<Task> tasksToUpdate = [
            SELECT Id, Status, Description 
            FROM Task 
            WHERE WhatId IN :approvedRequestIds 
            AND Status != 'Completed'
        ];

        if (!tasksToUpdate.isEmpty()) {
            for (Task t : tasksToUpdate) {
                t.Status = 'Completed';
                t.Description = 'Chiuso automaticamente per approvazione pratica.';
            }

            update tasksToUpdate;
        }
    }
}
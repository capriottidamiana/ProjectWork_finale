@isTest
private class TaskTriggerTest {

    @isTest
    static void testLastInteractionDateUpdate() {
        Account acc = new Account(Name = 'Test Account GDPR');
        insert acc;

        Task t = new Task(
            Subject = 'Chiamata di controllo',
            Status = 'Completed',
            ActivityDate = Date.today().addDays(-2),
            WhatId = acc.Id
        );

        Test.startTest();
        insert t;
        Test.stopTest();

        Account updatedAcc = [SELECT Last_Interaction_Date__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(Date.today().addDays(-2), updatedAcc.Last_Interaction_Date__c, 
            'La data di ultima interazione sull\'Account non corrisponde all\'ActivityDate del Task.');
    }

    @isTest
    static void testBlockDeleteCompletedTask() {
        Account acc = new Account(Name = 'Test Account Lock');
        insert acc;

        Task t = new Task(
            Subject = 'Incontro Commerciale',
            Status = 'Completed',
            WhatId = acc.Id
        );
        insert t;

        Test.startTest();
        try {
            delete t;
            System.assert(false, 'Il sistema avrebbe dovuto sollevare un\'eccezione addError() impedendo la cancellazione.');
        } catch (DmlException e) {
            Boolean hasExpectedMessage = e.getMessage().contains('Impossibile eliminare interazioni già completate.');
            System.assert(hasExpectedMessage, 'Il messaggio di errore restituito non è quello atteso. Ricevuto: ' + e.getMessage());
        }
        Test.stopTest();
    }
}
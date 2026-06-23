trigger TaskTrigger on Task (after insert, after update, before delete) {

    if (Trigger.isAfter) {
        if (Trigger.isInsert || Trigger.isUpdate) {
            TaskTriggerHandler.handleAfterInsertUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    
    if (Trigger.isBefore) {
        if (Trigger.isDelete) {
            TaskTriggerHandler.handleBeforeDelete(Trigger.old);
        }
    }
}
public with sharing class TE_TestDriveBookingService {

    // public class BookingRequest {
    //     @AuraEnabled public Id      dealerId;
    //     @AuraEnabled public Id      repContactId;
    //     @AuraEnabled public Id      leadId;
    //     @AuraEnabled public Id      productId;
    //     @AuraEnabled public String  vehicleName;       // used to create the Asset record
    //     @AuraEnabled public Datetime testDriveDateTime;
    //     @AuraEnabled public Integer durationMins;      // optional — defaults to 30
    // }

    // public class BookingResult {
    //     @AuraEnabled public Boolean        success;
    //     @AuraEnabled public String         message;
    //     @AuraEnabled public Id             testDriveId;
    //     @AuraEnabled public Id             assetId;
    //     @AuraEnabled public String         slotKey;
    //     @AuraEnabled public List<Datetime> alternatives;
    // }

    // @AuraEnabled
    // public static BookingResult book(BookingRequest request) {
    //     BookingResult result = new BookingResult();
    //     result.success = false;

    //     String validationError = validateRequest(request);
    //     if (validationError != null) {
    //         result.message = validationError;
    //         return result;
    //     }

    //     Integer duration = (request.durationMins != null && request.durationMins > 0)
    //         ? request.durationMins : 30;

    //     // Pull mobile and pincode from the Lead so we can stamp them on the test drive record.
    //     if (!Schema.sObjectType.Lead.isAccessible()) {
    //         throw new AuraHandledException('Insufficient access to read Lead records.');
    //     }
    //     Lead leadRecord = [SELECT MobilePhone, PostalCode FROM Lead WHERE Id = :request.leadId LIMIT 1];

    //     Savepoint sp = Database.setSavepoint();
    //     try {
    //         // 1. Create the vehicle Asset for this specific test drive.
    //         if (!Schema.sObjectType.Asset.isCreateable()) {
    //             throw new AuraHandledException('Insufficient access to create Asset records.');
    //         }
    //         Asset vehicle = new Asset(
    //             Name       = request.vehicleName,
    //             Product2Id = request.productId,
    //             AccountId  = request.dealerId,
    //             Status     = 'Available'
    //         );
    //         insert vehicle;

    //         // 2. Atomic slot lock — unique SlotKey__c is the concurrency guard.
    //         String slotKey = buildSlotKey(request.dealerId, request.repContactId, request.testDriveDateTime);
    //         if (!Schema.sObjectType.Slot__c.isCreateable()) {
    //             throw new AuraHandledException('Insufficient access to create Slot__c records.');
    //         }
    //         Slot__c slot = new Slot__c(
    //             SlotKey__c        = slotKey,
    //             Status__c         = 'Booked',
    //             Dealer_Account__c = request.dealerId,
    //             Dealer_Contact__c = request.repContactId,
    //             StartAt__c        = request.testDriveDateTime,
    //             EndAt__c          = request.testDriveDateTime.addMinutes(duration)
    //         );
    //         insert slot;  // DUPLICATE_VALUE on SlotKey__c surfaces as DmlException → caught below

    //         // 3. Create the Test Drive record with all lookups and lead fields auto-filled.
    //         if (!Schema.sObjectType.Test_Drive__c.isCreateable()) {
    //             throw new AuraHandledException('Insufficient access to create Test_Drive__c records.');
    //         }
    //         Test_Drive__c testDrive = new Test_Drive__c(
    //             Dealer_Account__c       = request.dealerId,
    //             Dealer_Contact__c       = request.repContactId,
    //             Lead__c                 = request.leadId,
    //             Asset__c                = vehicle.Id,
    //             Product__c              = request.productId,
    //             Test_Drive_Date_Time__c = request.testDriveDateTime,
    //             Duration__c             = duration,
    //             Status__c               = 'Confirmed',
    //             Mobile_Number__c        = leadRecord.MobilePhone,
    //             Pincdoe__c              = leadRecord.PostalCode
    //         );
    //         insert testDrive;

    //         // 4. Back-link the slot to the test drive record.
    //         if (!Schema.sObjectType.Slot__c.isUpdateable()) {
    //             throw new AuraHandledException('Insufficient access to update Slot__c records.');
    //         }
    //         slot.TestDrive__c = testDrive.Id;
    //         update slot;

    //         result.success      = true;
    //         result.message      = 'Booked';
    //         result.testDriveId  = testDrive.Id;
    //         result.assetId      = vehicle.Id;
    //         result.slotKey      = slotKey;
    //         result.alternatives = new List<Datetime>();
    //         return result;

    //     } catch (DmlException e) {
    //         Database.rollback(sp);
    //         if (isDuplicateValue(e)) {
    //             result.message      = 'Selected slot is no longer available.';
    //             result.alternatives = rankAlternatives(request.testDriveDateTime);
    //             return result;
    //         }
    //         result.message = 'Booking failed: ' + e.getMessage();
    //         return result;
    //     } catch (Exception e) {
    //         Database.rollback(sp);
    //         result.message = 'Booking failed: ' + e.getMessage();
    //         return result;
    //     }
    // }

    // @TestVisible
    // private static String validateRequest(BookingRequest request) {
    //     if (request == null) {
    //         return 'Booking request is required.';
    //     }
    //     if (request.dealerId == null) {
    //         return 'dealerId is required.';
    //     }
    //     if (request.repContactId == null) {
    //         return 'repContactId is required.';
    //     }
    //     if (request.leadId == null) {
    //         return 'leadId is required.';
    //     }
    //     if (request.productId == null) {
    //         return 'productId is required.';
    //     }
    //     if (String.isBlank(request.vehicleName)) {
    //         return 'vehicleName is required.';
    //     }
    //     if (request.testDriveDateTime == null) {
    //         return 'testDriveDateTime is required.';
    //     }
    //     return null;
    // }

    // @TestVisible
    // private static String buildSlotKey(Id dealerId, Id repContactId, Datetime startAt) {
    //     return String.valueOf(dealerId) + '|' + String.valueOf(repContactId) + '|' + String.valueOf(startAt.getTime());
    // }

    // @TestVisible
    // private static List<Datetime> rankAlternatives(Datetime requested) {
    //     return new List<Datetime>{
    //         requested.addMinutes(-30),
    //         requested.addMinutes(30),
    //         requested.addHours(1)
    //     };
    // }

    // private static Boolean isDuplicateValue(DmlException e) {
    //     for (Integer i = 0; i < e.getNumDml(); i++) {
    //         if (e.getDmlStatusCode(i) == StatusCode.DUPLICATE_VALUE) {
    //             return true;
    //         }
    //     }
    //     return false;
    // }
}
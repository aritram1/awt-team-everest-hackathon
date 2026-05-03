public with sharing class TE_SlotLookupService {

    private class SlotLookupContext {
        public Id dealerId;
        public Id technicianContactId;
        public Datetime requestedStart;
        public Datetime requestedEnd;
        public Integer duration;
        public Set<Long> occupiedTimes;
    }

    private class TimeWindow {
        public Datetime startAt;
        public Datetime endAt;
    }

    public class Request {
        @InvocableVariable(required=true)
        public Id dealerId;

        @InvocableVariable(required=true)
        public Datetime requestedStartAt;

        @InvocableVariable
        public Integer durationMins;
    }

    public class Response {
        @InvocableVariable
        public Boolean isAvailable;

        @InvocableVariable
        public String message;

        @InvocableVariable
        public Id technicianContactId;

        @InvocableVariable
        public Slot__c requestedSlot;

        @InvocableVariable
        public Slot__c alternativeSlot1;

        @InvocableVariable
        public Slot__c alternativeSlot2;

        @InvocableVariable
        public Slot__c alternativeSlot3;
    }

    @InvocableMethod(
        label='Lookup Test Drive Slot'
        description='Finds technician contact for dealer, checks requested time availability, and returns up to 3 nearby slot templates.'
    )
    public static List<Response> lookupSlots(List<Request> requests) {
        ensureReadableAccess();
        List<Response> results = new List<Response>();

        for (Request requestItem : requests) {
            Response responseItem = new Response();
            responseItem.isAvailable = false;

            String validationError = validateRequest(requestItem);
            if (validationError != null) {
                responseItem.message = validationError;
                results.add(responseItem);
                continue;
            }

            Id technicianContactId = findTechnicianContactId(requestItem.dealerId);
            if (technicianContactId == null) {
                responseItem.message = 'No technician contact found for the selected dealer.';
                results.add(responseItem);
                continue;
            }
            responseItem.technicianContactId = technicianContactId;

            Integer duration = getDuration(requestItem.durationMins);
            SlotLookupContext context = new SlotLookupContext();
            context.dealerId = requestItem.dealerId;
            context.technicianContactId = technicianContactId;
            context.requestedStart = requestItem.requestedStartAt;
            context.duration = duration;
            context.requestedEnd = context.requestedStart.addMinutes(duration);

            TimeWindow searchWindow = new TimeWindow();
            searchWindow.startAt = context.requestedStart.addDays(-1);
            searchWindow.endAt = context.requestedStart.addDays(1);
            context.occupiedTimes = getBookedStartTimes(context, searchWindow);

            if (!context.occupiedTimes.contains(context.requestedStart.getTime())) {
                responseItem.isAvailable = true;
                responseItem.message = 'Requested slot is available.';
                responseItem.requestedSlot = buildSlotTemplate(context, context.requestedStart);
                results.add(responseItem);
                continue;
            }

            List<Slot__c> alternatives = buildNearbyAlternatives(context, 3);
            applyAlternativesToResponse(responseItem, alternatives);

            if (alternatives.isEmpty()) {
                responseItem.message = 'Requested slot is unavailable and no nearby alternatives were found.';
            } else {
                responseItem.message = 'Requested slot is unavailable. Returning nearest alternatives.';
            }
            results.add(responseItem);
        }

        return results;
    }

    @TestVisible
    private static String validateRequest(Request requestItem) {
        if (requestItem == null) {
            return 'Request is required.';
        }
        if (requestItem.dealerId == null) {
            return 'dealerId is required.';
        }
        if (requestItem.requestedStartAt == null) {
            return 'requestedStartAt is required.';
        }
        return null;
    }

    private static Integer getDuration(Integer requestDuration) {
        if (requestDuration != null && requestDuration > 0) {
            return requestDuration;
        }
        return 30;
    }

    private static Id findTechnicianContactId(Id dealerId) {
        ensureReadableAccess();
        List<Contact> contacts = [
            SELECT Id, LastModifiedDate
            FROM Contact
            WHERE AccountId = :dealerId
              AND Title = 'Technician'
            ORDER BY LastModifiedDate
            LIMIT 1
        ];
        return contacts.isEmpty() ? null : contacts[0].Id;
    }

    private static Set<Long> getBookedStartTimes(SlotLookupContext context, TimeWindow window) {
        ensureReadableAccess();
        Set<Long> occupied = new Set<Long>();
        List<Slot__c> bookedSlots = [
            SELECT StartAt__c
            FROM Slot__c
            WHERE Dealer_Account__c = :context.dealerId
              AND Dealer_Contact__c = :context.technicianContactId
              AND Status__c = 'Booked'
              AND StartAt__c >= :window.startAt
              AND StartAt__c <= :window.endAt
        ];

        for (Slot__c slotRecord : bookedSlots) {
            if (slotRecord.StartAt__c != null) {
                occupied.add(slotRecord.StartAt__c.getTime());
            }
        }

        return occupied;
    }

    private static List<Slot__c> buildNearbyAlternatives(SlotLookupContext context, Integer maxCount) {
        List<Slot__c> alternatives = new List<Slot__c>();

        for (Integer step = 1; step <= 24 && alternatives.size() < maxCount; step++) {
            Integer minutesOffset = step * 30;
            Datetime forward = context.requestedStart.addMinutes(minutesOffset);
            if (!context.occupiedTimes.contains(forward.getTime())) {
                alternatives.add(buildSlotTemplate(context, forward));
                if (alternatives.size() >= maxCount) {
                    break;
                }
            }

            Datetime backward = context.requestedStart.addMinutes(-minutesOffset);
            if (!context.occupiedTimes.contains(backward.getTime())) {
                alternatives.add(buildSlotTemplate(context, backward));
            }
        }

        return alternatives;
    }

    private static Slot__c buildSlotTemplate(SlotLookupContext context, Datetime startAt) {
        Slot__c slotTemplate = new Slot__c();
        slotTemplate.Dealer_Account__c = context.dealerId;
        slotTemplate.Dealer_Contact__c = context.technicianContactId;
        slotTemplate.StartAt__c = startAt;
        slotTemplate.EndAt__c = startAt.addMinutes(context.duration);
        slotTemplate.Status__c = 'Booked';
        return slotTemplate;
    }

    private static void ensureReadableAccess() {
        if (!Schema.sObjectType.Contact.isAccessible()) {
            throw new AuraHandledException('Insufficient access to read Contact records.');
        }
        if (!Schema.sObjectType.Slot__c.isAccessible()) {
            throw new AuraHandledException('Insufficient access to read Slot__c records.');
        }
    }

    private static void applyAlternativesToResponse(Response responseItem, List<Slot__c> alternatives) {
        if (alternatives.size() > 0) {
            responseItem.alternativeSlot1 = alternatives[0];
        }
        if (alternatives.size() > 1) {
            responseItem.alternativeSlot2 = alternatives[1];
        }
        if (alternatives.size() > 2) {
            responseItem.alternativeSlot3 = alternatives[2];
        }
    }
}

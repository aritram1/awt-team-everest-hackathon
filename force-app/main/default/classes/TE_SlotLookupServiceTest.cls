@IsTest
private class TE_SlotLookupServiceTest {

    @IsTest
    static void returnsRequestedTemplateWhenRequestedTimeIsFree() {
        Account dealer = new Account(Name = 'Dealer A');
        insert dealer;

        Contact technician = new Contact(
            LastName = 'Tech A',
            AccountId = dealer.Id,
            Title = 'Technician'
        );
        insert technician;

        Datetime requested = Datetime.newInstance(2026, 4, 24, 11, 0, 0);

        TE_SlotLookupService.Request req = new TE_SlotLookupService.Request();
        req.dealerId = dealer.Id;
        req.requestedStartAt = requested;

        Test.startTest();
        List<TE_SlotLookupService.Response> results =
            TE_SlotLookupService.lookupSlots(new List<TE_SlotLookupService.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(true, results[0].isAvailable);
        System.assertEquals(technician.Id, results[0].technicianContactId);
        System.assertNotEquals(null, results[0].requestedSlot);
        System.assertEquals(dealer.Id, results[0].requestedSlot.Dealer_Account__c);
        System.assertEquals(technician.Id, results[0].requestedSlot.Dealer_Contact__c);
        System.assertEquals(requested, results[0].requestedSlot.StartAt__c);
        System.assertEquals('Booked', results[0].requestedSlot.Status__c);
        System.assertEquals(null, results[0].alternativeSlot1);
    }

    @IsTest
    static void returnsThreeNearbyTemplatesWhenRequestedTimeIsBooked() {
        Account dealer = new Account(Name = 'Dealer B');
        insert dealer;

        Contact technician = new Contact(
            LastName = 'Tech B',
            AccountId = dealer.Id,
            Title = 'Technician'
        );
        insert technician;

        Datetime requested = Datetime.newInstance(2026, 4, 24, 10, 0, 0);

        Slot__c bookedRequestedTime = new Slot__c(
            Dealer_Account__c = dealer.Id,
            Dealer_Contact__c = technician.Id,
            StartAt__c = requested,
            EndAt__c = requested.addMinutes(30),
            Status__c = 'Booked'
        );

        Slot__c bookedPlus30 = new Slot__c(
            Dealer_Account__c = dealer.Id,
            Dealer_Contact__c = technician.Id,
            StartAt__c = requested.addMinutes(30),
            EndAt__c = requested.addMinutes(60),
            Status__c = 'Booked'
        );

        Slot__c bookedMinus30 = new Slot__c(
            Dealer_Account__c = dealer.Id,
            Dealer_Contact__c = technician.Id,
            StartAt__c = requested.addMinutes(-60),
            EndAt__c = requested.addMinutes(-30),
            Status__c = 'Booked'
        );

        insert new List<Slot__c>{
            bookedRequestedTime,
            bookedPlus30,
            bookedMinus30
        };

        TE_SlotLookupService.Request req = new TE_SlotLookupService.Request();
        req.dealerId = dealer.Id;
        req.requestedStartAt = requested;

        Test.startTest();
        List<TE_SlotLookupService.Response> results =
            TE_SlotLookupService.lookupSlots(new List<TE_SlotLookupService.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, results.size());
        TE_SlotLookupService.Response responseItem = results[0];

        System.assertEquals(false, responseItem.isAvailable);
        System.assertEquals(technician.Id, responseItem.technicianContactId);
        System.assertEquals(null, responseItem.requestedSlot);
        System.assertNotEquals(null, responseItem.alternativeSlot1);
        System.assertNotEquals(null, responseItem.alternativeSlot2);
        System.assertNotEquals(null, responseItem.alternativeSlot3);
        System.assertEquals('Booked', responseItem.alternativeSlot1.Status__c);
        System.assertEquals('Booked', responseItem.alternativeSlot2.Status__c);
        System.assertEquals('Booked', responseItem.alternativeSlot3.Status__c);
        System.assertEquals(requested.addMinutes(60), responseItem.alternativeSlot1.StartAt__c);
        System.assertEquals(requested.addMinutes(-60), responseItem.alternativeSlot2.StartAt__c);
        System.assertEquals(requested.addMinutes(90), responseItem.alternativeSlot3.StartAt__c);
    }
}

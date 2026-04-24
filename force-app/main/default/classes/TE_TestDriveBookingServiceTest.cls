@IsTest
private class TE_TestDriveBookingServiceTest {
    // @IsTest
    // static void validateRequestReturnsErrorsForMissingFields() {
    //     TE_TestDriveBookingService.BookingRequest request = new TE_TestDriveBookingService.BookingRequest();

    //     String err1 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('dealerId is required.', err1);

    //     Account dealer = new Account(Name = 'Dealer One');
    //     insert dealer;

    //     Contact rep = new Contact(LastName = 'Rep One', AccountId = dealer.Id);
    //     insert rep;

    //     Lead customer = new Lead(LastName = 'Customer One', Company = 'Electra');
    //     insert customer;

    //     Product2 prod = new Product2(Name = 'Electra EV', IsActive = true);
    //     insert prod;

    //     request.dealerId = dealer.Id;
    //     String err2 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('repContactId is required.', err2);

    //     request.repContactId = rep.Id;
    //     String err3 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('leadId is required.', err3);

    //     request.leadId = customer.Id;
    //     String err4 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('productId is required.', err4);

    //     request.productId = prod.Id;
    //     String err5 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('vehicleName is required.', err5);

    //     request.vehicleName = 'Electra EV - Silver';
    //     String err6 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertEquals('testDriveDateTime is required.', err6);

    //     request.testDriveDateTime = Datetime.newInstance(2026, 4, 23, 10, 0, 0);
    //     String err7 = TE_TestDriveBookingService.validateRequest(request);
    //     System.assertNull(err7, 'Expected no validation error for a complete request');
    // }

    // @IsTest
    // static void helperMethodsBuildKeyAndAlternatives() {
    //     Account dealer = new Account(Name = 'Dealer Two');
    //     insert dealer;

    //     Contact rep = new Contact(LastName = 'Rep Two', AccountId = dealer.Id);
    //     insert rep;

    //     Datetime requested = Datetime.newInstance(2026, 4, 23, 10, 0, 0);

    //     String key = TE_TestDriveBookingService.buildSlotKey(dealer.Id, rep.Id, requested);
    //     System.assert(key.contains(String.valueOf(dealer.Id)));
    //     System.assert(key.contains(String.valueOf(rep.Id)));

    //     List<Datetime> alt = TE_TestDriveBookingService.rankAlternatives(requested);
    //     System.assertEquals(3, alt.size());
    //     System.assertEquals(requested.addMinutes(-30), alt[0]);
    //     System.assertEquals(requested.addMinutes(30), alt[1]);
    //     System.assertEquals(requested.addHours(1), alt[2]);
    // }

    // @IsTest
    // static void bookReturnsValidationErrorWhenRequestMissing() {
    //     Test.startTest();
    //     TE_TestDriveBookingService.BookingResult result = TE_TestDriveBookingService.book(null);
    //     Test.stopTest();

    //     System.assertEquals(false, result.success);
    //     System.assertEquals('Booking request is required.', result.message);
    // }
}
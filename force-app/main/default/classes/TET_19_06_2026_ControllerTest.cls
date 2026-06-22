@isTest
public class TET_19_06_2026_ControllerTest {
	
    @isTest
    public static void checkForTrainNull(){
        List<Reservation__c> resList = new List<Reservation__c>();
        Reservation__c r = new Reservation__c();
            r.Passenger__c = 'a0Kg50000029flxEAA';
        resList.add(r);
        Test.startTest();
        TET_19_06_2026_Controller.validateBooking(null,resList);
        Test.stopTest();
    }
    
    
    
}
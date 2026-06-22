public class TETPracticeTest1BatchController implements Database.Batchable<sObject>, Database.Stateful {
	public String finalString;
    
    public TETPracticeTest1BatchController(List<Movie_Booking__c> bookings){
        String objAsStrings;
        objAsStrings = JSON.serialize(bookings);
		finalString=objAsStrings;
    }
    
    public sObject[] start(Database.BatchableContext BC){
        List<Movie_Booking__c> bookingRecords = (List<Movie_Booking__c>) JSON.deserialize(finalString,List<Movie_Booking__c>.class);
       
        return bookingRecords;
    }
    public void execute(Database.BatchableContext BC, List<Account> scope)
    {
        for(Account a : scope)
        {
            a.Name = a.Name + 'Updated by Batch job';
        }
        update scope;
    }
    public void finish(Database.BatchableContext BC) {
    }
    
    
}
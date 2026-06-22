public class TETPracticeTest1Controller {
    public static void checkValidations(List<Movie_Booking__c> bookings){
        List<String> objAsStrings = new List<String>();
        Movie_Booking__c a = new Movie_Booking__c(Show__c='a0Gg5000005MLZBEA4',Total_Seats_Booked__c=1,Contact__c='003g500000F99hzAAB');
        Movie_Booking__c b = new Movie_Booking__c(Show__c='a0Gg5000005MLZBEA4',Total_Seats_Booked__c=1,Contact__c='003g500000F99hzAAB');
        List<Movie_Booking__c> finallist = new List<Movie_Booking__c>{a,b};
        String check = JSON.serialize(finallist);
        //objAsStrings = (List<String>) JSON.deserialize(JSON.serialize(bookings), List<String>.class);
        System.debug(check);
        
        //String joinedList = String.join(objAsStrings,',');
        List<Movie_Booking__c> bookingRecords = (List<Movie_Booking__c>) JSON.deserialize(check,List<Movie_Booking__c>.class);
        for(Movie_Booking__c a1 : bookingRecords){
            System.debug(a1);
        }
        
    }
}
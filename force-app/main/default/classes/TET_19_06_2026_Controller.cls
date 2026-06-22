public class TET_19_06_2026_Controller {
	
    static List<ReservationEvent__e> waitlist = new List<ReservationEvent__e>();
    static List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
    static List<Reservation__c> resList = new List<Reservation__c>();
	static List<Waitlist__c> toDelete = new List<Waitlist__c>();
    static Boolean contextFromUpdate = false;
    public static void validateBooking(Map<Id,Reservation__c> oldReservationMap ,List<Reservation__c> newBookings){
        
        Set<Id> trainId = new Set<Id>();
        Set<Id> passengerId = new Set<Id>();
        for(Reservation__c r : newBookings){
            if(oldReservationMap == null || (r.Status__c == 'Approved' && oldReservationMap.get(r.Id).Status__c == 'Pending')){
                if(r.Train__c!=null){
                    trainId.add(r.Train__c);
                }
                if(r.Passenger__c != null){
                    passengerId.add(r.Passenger__c);
                }
            }
            
        }
        
        if(trainId.isEmpty() || passengerId.isEmpty()){
			return;
        }
        
        Map<Id,Train__c> trainMap = new Map<Id,Train__c>([SELECT Id,Name,Status__c,Journey_Date__c,Destination_Station__c,Source_Station__c,Total_AC_Quota_Seats__c,Total_General_Quota_Seats__c,Total_Sleeper_Quota_Seats__c,Sleeper_Quota_Booked_Seats__c,General_Quota_Booked_Seats__c,AC_Quota_Booked_Seats__c FROM Train__c WHERE Id IN: trainId]);
        Map<Id,Passenger__c> passengerMap = new Map<Id,Passenger__c>([SELECT Id,Email__c,Name FROM Passenger__c WHERE Id IN: passengerId]);
        List<Reservation__c> oldBookingList = [SELECT Id,Name,Passenger__c,Train__c,Journey_Date__c,Quota__c,Status__c FROM Reservation__c WHERE Passenger__c IN: passengerId AND Train__c IN: trainId];
        Map<Id,List<Reservation__c>> passengerReservationMap = new Map<Id,List<Reservation__c>>();
        for(Reservation__c r : oldBookingList){
            if(r.Passenger__c != null){
                if(!passengerReservationMap.keySet().contains(r.Passenger__c)){
                    passengerReservationMap.put(r.Passenger__c, new List<Reservation__c>{r});
                }else{
                    passengerReservationMap.get(r.Passenger__c).add(r);
                }
            }
        }
        
        List<Waitlist__c> oldWaitlist = [SELECT Id,Name,Passenger__c,Train__c,Journey_Date__c,Quota__c FROM Waitlist__c WHERE Passenger__c IN: passengerId AND Train__c IN: trainId];
        Map<Id,List<Waitlist__c>> oldWaitlistMap = new Map<Id,List<Waitlist__c>>();
        for(Waitlist__c w: oldWaitlist){
			if(w.Passenger__c != null){
                if(!oldWaitlistMap.keySet().contains(w.Passenger__c)){
                    oldWaitlistMap.put(w.Passenger__c, new List<Waitlist__c>{w});
                }else{
                    oldWaitlistMap.get(w.Passenger__c).add(w);
                }
            }
        }
        
        System.debug(oldWaitlist);
        System.debug(oldWaitlistMap);
        
        //Check For Multiple Bookings
        
        
        
        //Train Active Booking Open
        //Journey date Not in future
        //Quota Available
        //seats count do not exceed
        
        for(Reservation__c r : newBookings){
            if(r.Insert_From_Waitlist__c){
                continue;
            }
            if(r.Journey_Date__c == null){
                r.addError('Define Journey Date');
                continue;
            }
            
            if(r.Quota__c == null){
                r.addError('Please Select a Quota');
                continue;
            }
            
            if(r.Journey_Date__c < System.today()){
                r.addError('You cannot book for past dates');
                continue;
            }
            
            if(r.Train__c == null){
                r.addError('Train not mentioned');
                continue;
            }
            
            if(r.Passenger__c == null){
                r.addError('Passenger not mentioned');
                continue;
            }
            
            // Check for multiple
            
            if(r.Passenger__c != null && passengerReservationMap.keySet().contains(r.Passenger__c)){
                Boolean error1 =false;
                for(Reservation__c oldR : passengerReservationMap.get(r.Passenger__c)){
                    if(oldR.Journey_Date__c == r.Journey_Date__c && r.Quota__c == oldR.Quota__c && r.Train__c == oldR.Train__c && oldR.Status__c == 'Confirmed'){
                        error1=true;
                        r.addError('Already Booked');
                        break;
                    }
                }
                if(error1) continue;
            }
            
            //check for multiple in waitlist
            
            if(r.Passenger__c != null && oldWaitlistMap.keySet().contains(r.Passenger__c)){
                Boolean error1 = false;
                for(Waitlist__c w : oldWaitlistMap.get(r.Passenger__c)){
                    if(w.Journey_Date__c == r.Journey_Date__c && r.Quota__c == w.Quota__c && r.Train__c == w.Train__c){
                        r.addError('Already Added in Waitlist');
                        error1=true;
                        break;
                    }
                }
                
                if(error1){
                    continue;
                }
                
            }
            
            
            if(r.Train__c != null){
                
                if(trainMap.get(r.Train__c).Status__c != 'Active'){
                    r.addError('Train/Booking is not avaialbe');
                    continue;
                }
                
                if(r.Journey_Date__c != trainMap.get(r.Train__c).Journey_Date__c){
                    r.addError('Journey Dates are different');
                    continue;
                }
                
                if(r.Total_Seats__c == null || r.Total_Seats__c == 0){
                    r.addError('Please Fill Sit Count');
                    continue;
                }
                
                
                String totalSeats = 'Total_' + r.Quota__c + '_Quota_Seats__c';
                String bookedSeats = r.Quota__c + '_Quota_Booked_Seats__c'; 
                
                if(trainMap.get(r.Train__c).get(totalSeats) == null || trainMap.get(r.Train__c).get(totalSeats) == 0){
                    r.addError(r.Quota__c + ' Quota Seats are not in this train');
                    continue;
                }
                
                if(r.Total_Seats__c > (Decimal)trainMap.get(r.Train__c).get(totalSeats)){
                    r.addError('There are not this many seats in this Train');
                    continue;
                }
                
                if(  (r.Total_Seats__c > (Decimal)trainMap.get(r.Train__c).get(totalSeats) - (Decimal)trainMap.get(r.Train__c).get(bookedSeats)) ){
                    r.addError('You are added into Waitling List');
                    createWaitingRecord(r);
                    continue;
                }
                
            }
            
            if(r.Total_Seats__c < 20 || (r.Status__c != null && r.Status__c == 'Approved')){
				r.Status__c = 'Confirmed';   
            }else{
                r.Status__c = 'Pending';
                continue;
            }
            /*
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();   
            mail.setSubject('Booking Details');
            String body = 'Hello '+ passengerMap.get(r.Passenger__c).Name +
                '<br><h3><b>Journey Details</b></h3>'  +
                '<br>Journey Date : ' + r.Journey_Date__c +
                '<br><h3><b>Train Details</b></h3>' + 
                '<br>Train Name : '+ trainMap.get(r.Train__c).Name + 
                '<br>Departure Station : ' + trainMap.get(r.Train__c).Source_Station__c + 
                '<br>Arrival Station : ' + trainMap.get(r.Train__c).Destination_Station__c;
            List<String> email = new List<String>{passengerMap.get(r.Passenger__c).Email__c};
			mail.toAddresses = email;
            mail.setHtmlBody(body);
            mails.add(mail);
*/
            sendMail(trainMap,passengerMap,r);
        }
        
        
        if(!waitlist.isEmpty()){
            System.debug('Inserting Waitlist');
            System.debug(waitlist);
            EventBus.publish(waitlist);
            /*
            Database.SaveResult[] srList = Database.insert(waitlist, false);
            for (Database.SaveResult sr : srList) {
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                System.debug('Successfully inserted account. Account ID: ' + sr.getId());
            }
            else {
                // Operation failed, so get all errors                
                for(Database.Error err : sr.getErrors()) {
                    System.debug('The following error has occurred.');                    
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Account fields that affected this error: ' + err.getFields());
                }
           }
		}
            */
        }
        
        if(!mails.isEmpty() && !contextFromUpdate)
        Messaging.sendEmail(mails);
        
    }
    
    
    public static void createWaitingRecord(Reservation__c r){
        ReservationEvent__e wait = new ReservationEvent__e();
		wait.Journey_Date__c = r.Journey_Date__c;
        wait.Quota__c = r.Quota__c;
        wait.Total_Seats__c = r.Total_Seats__c;
        wait.TrainId__c = r.Train__c;
        wait.PassengerId__c = r.Passenger__c;
        waitlist.add(wait);
    }
    
    
    public static void sendMail(Map<Id,Train__c> trainMap,Map<Id,Passenger__c> passengerMap, Reservation__c r){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();   
        mail.setSubject('Booking Details');
        String body = 'Hello '+ passengerMap.get(r.Passenger__c).Name +
            '<br><h3><b>Journey Details</b></h3>'  +
            '<br>Journey Date : ' + r.Journey_Date__c +
            '<br><h3><b>Train Details</b></h3>' + 
            '<br>Train Name : '+ trainMap.get(r.Train__c).Name + 
            '<br>Departure Station : ' + trainMap.get(r.Train__c).Source_Station__c + 
            '<br>Arrival Station : ' + trainMap.get(r.Train__c).Destination_Station__c;
        List<String> email = new List<String>{passengerMap.get(r.Passenger__c).Email__c};
            mail.toAddresses = email;
        mail.setHtmlBody(body);
        mails.add(mail);
    }
    
    
    public static void addWaitingToReservation(Map<Id,Reservation__c> oldMap, List<Reservation__c> newList){
        
        Set<Id> trainId = new Set<Id>();
        Set<Id> passengerId = new Set<Id>();
        Map<Id,Decimal> refundMap = new Map<Id,Decimal>();
        List<Reservation__c> eligibleReservations = new List<Reservation__c>();
        
        for(Reservation__c r : newList){
            if(oldMap.get(r.Id).Status__c == 'Confirmed'  && r.Status__c == 'Cancelled'){
                if(r.Train__c != null && r.Passenger__c != null){
                    trainId.add(r.Train__c);
                    passengerId.add(r.Passenger__c);
                    eligibleReservations.add(r);
                }
                
            }
        }
        
        if(trainId.isEmpty() || passengerId.isEmpty()){
           return; 
        }
        
        List<Waitlist__c> oldWaitlist = [SELECT Id,Name,Passenger__c,Train__c,Journey_Date__c,Quota__c,Total_Seats__c FROM Waitlist__c WHERE Train__c IN: trainId  ORDER BY CreatedDate DESC];
        for(Waitlist__c w : oldWaitlist){
            if(w.Passenger__c != null){
                passengerId.add(w.Passenger__c);
            }
        }
        Map<Id,Train__c> trainMap = new Map<Id,Train__c>([SELECT Id,Name,Status__c,Journey_Date__c,Destination_Station__c,Source_Station__c,Total_AC_Quota_Seats__c,Total_General_Quota_Seats__c,Total_Sleeper_Quota_Seats__c,Sleeper_Quota_Booked_Seats__c,General_Quota_Booked_Seats__c,AC_Quota_Booked_Seats__c FROM Train__c WHERE Id IN: trainId]);
        Map<Id,Passenger__c> passengerMap = new Map<Id,Passenger__c>([SELECT Id,Email__c,Name FROM Passenger__c WHERE Id IN: passengerId]);

		        
        Map<Id,List<Reservation__c>> trainReservationMap = new Map<Id, List<Reservation__c>>();
        Map<Id,List<Waitlist__c>> trainWaitlistMap = new Map<Id,List<Waitlist__c>>();
        
        for(Reservation__c r : eligibleReservations){
            if(!trainReservationMap.keySet().contains(r.Train__c)){
                trainReservationMap.put(r.Train__c , new List<Reservation__c>{r});
            }else{
                trainReservationMap.get(r.Train__c).add(r);
            }
        }
        
        for(Waitlist__c w : oldWaitlist){
            if(!trainWaitlistMap.keySet().contains(w.Train__c)){
                trainWaitlistMap.put(w.Train__c,new List<Waitlist__c>{w});
            }else{
                trainWaitlistMap.get(w.Train__c).add(w);
            }
        }

        Map<Id,Decimal> passengerRefundMap = new Map<Id,Decimal>();
        for(Id trainKey : trainReservationMap.keySet()){
            Integer totalACSeats = (Integer)(trainMap.get(trainKey).Total_AC_Quota_Seats__c - trainMap.get(trainKey).AC_Quota_Booked_Seats__c);
            Integer totalSleeperSeats= (Integer)(trainMap.get(trainKey).Total_Sleeper_Quota_Seats__c - trainMap.get(trainKey).Sleeper_Quota_Booked_Seats__c);
            Integer totalGeneralSeats = (Integer)(trainMap.get(trainKey).Total_General_Quota_Seats__c - trainMap.get(trainKey).General_Quota_Booked_Seats__c);
            System.debug('AC --'+ totalACSeats);
            System.debug('Sleeper -- ' +  totalSleeperSeats);
            System.debug('General -- ' + totalGeneralSeats);
            System.debug('mapp ---> ' + trainReservationMap);
            for(Reservation__c r : trainReservationMap.get(trainKey)){
                if(r.Total_Seats__c != null){
                    if(r.Quota__c == 'AC'){
                        totalACSeats += (Integer)r.Total_Seats__c;
                    }else if( r.Quota__c == 'General'){
                        totalGeneralSeats += (Integer)r.Total_Seats__c;
                    }else{
                        totalSleeperSeats += (Integer)r.Total_Seats__c;
                    }
                    
                    Decimal refundAmount = calculateRefundAmount(r);
                    if(!passengerRefundMap.keySet().contains(r.Passenger__c)){
                        passengerRefundMap.put(r.Passenger__c , refundAmount);
                    }else{
                        Decimal temp = passengerRefundMap.get(r.Passenger__c);
                        temp = temp + refundAmount;
                        passengerRefundMap.put(r.Passenger__c , temp);
                    }
                    
                    sendCancellationMail(r,trainMap,passengerMap,refundAmount);
                    
                }
                
            }
            Integer currentACSeat = 0;
            Integer currentSleeperSeat =0;
            Integer currentGeneralSeat = 0;
            if(trainWaitlistMap.keySet().contains(trainKey)){
                for(Waitlist__c w : trainWaitlistMap.get(trainKey)){
                    if(w.Total_Seats__c != null){
                        if(w.Quota__c == 'General' && currentGeneralSeat + w.Total_Seats__c <= totalGeneralSeats){
                            deleteWaitlistAndCreateReservation(w,trainMap,PassengerMap);
                            currentGeneralSeat += (Integer)w.Total_Seats__c;
                        }else if(w.Quota__c == 'AC' && currentACSeat + w.Total_Seats__c <= totalACSeats){
                            deleteWaitlistAndCreateReservation(w,trainMap,PassengerMap);
                            currentACSeat += (Integer)w.Total_Seats__c;
                        }else if(w.Quota__c == 'Sleeper' && currentSleeperSeat + w.Total_Seats__c <= totalSleeperSeats){
                            deleteWaitlistAndCreateReservation(w,trainMap,PassengerMap);
                            currentSleeperSeat += (Integer)w.Total_Seats__c;
                        }   
                    }
                }
            }
            
            
            
        }
        
        List<Passenger__c> passengerList = new List<Passenger__c>();
        for(Id key : passengerRefundMap.keySet()){
            Passenger__c p = new Passenger__c();
            p.Id = key;
            p.Refund_Amount__c = passengerRefundMap.get(key);
            passengerList.add(p);
        }
        
        if(!mails.isEmpty()){
            contextFromUpdate= true;
            Messaging.SendEmail(mails);
        }
        if(!toDelete.isEmpty()){
            delete toDelete;
        }
        if(!resList.isEmpty()){
            insert resList;
        }
        if(!passengerList.isEmpty()){
            update passengerList;
        }
        	
    }
    
    
    public static Decimal calculateRefundAmount(Reservation__c r){
        Decimal refundAmount=0;
		Date currentDate = System.today();
        Decimal percentage = 0;
        if(r.Journey_Date__c != null){
        	if(currentDate.daysBetween(r.Journey_Date__c) > 7){
                percentage=90;
            }else if(currentDate.daysBetween(r.Journey_Date__c) > 3){
                percentage = 75;
            }else if(currentDate.daysBetween(r.Journey_Date__c) > 1){
                percentage = 50;
            }
            
            if(r.Total_Amount__c != null){
                refundAmount = r.Total_Amount__c * (percentage/100);
            }
            
        }
        
        
        
        
        return refundAmount;
    }
    
    public static void deleteWaitlistAndCreateReservation(Waitlist__c w,Map<Id,Train__c> trainMap, Map<Id,Passenger__c> passengerMap){
        Reservation__c r = new Reservation__c();
        r.Train__c = w.Train__c;
        r.Passenger__c = w.Passenger__c;
        r.Quota__c = w.Quota__c;
        r.Journey_Date__c = w.Journey_Date__c;
        r.Total_Seats__c = w.Total_Seats__c;
        r.Status__c = 'Confirmed';
        r.Insert_From_Waitlist__c = true;
        resList.add(r);
        sendMail(trainMap,passengerMap,r);
        toDelete.add(w);
    }
    
    public static void sendCancellationMail(Reservation__c r, Map<Id,Train__c> trainMap, Map<Id,Passenger__c> passengerMap,Decimal refundAmount){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();   
        mail.setSubject('Booking Cancellation');
        String body = 'Hello '+ passengerMap.get(r.Passenger__c).Name +
            '<br><h3><b>Cancellation Details</b></h3>'  +
            '<br>Cancel Date : ' + System.today() +
            '<br>Train Name : '+ trainMap.get(r.Train__c).Name + 
            '<br>Refund Amount : ' + refundAmount;
        List<String> email = new List<String>{passengerMap.get(r.Passenger__c).Email__c};
		mail.toAddresses = email;
        mail.setHtmlBody(body);
        mails.add(mail);
    }
    
    
    public static void updateSeatInTrain(Map<Id,Train__c> trainOldMap , List<Train__c> trainList){
        Map<Id,Train__c> trainNewMap = new Map<Id,Train__c>();
        for(Train__c t : trainList){
            if(t.Total_AC_Quota_Seats__c < trainOldMap.get(t.Id).Total_AC_Quota_Seats__c ||
               t.Total_General_Quota_Seats__c < trainOldMap.get(t.Id).Total_General_Quota_Seats__c ||
               t.Total_Sleeper_Quota_Seats__c < trainOldMap.get(t.Id).Total_Sleeper_Quota_Seats__c){
                t.addError('You can only add up seats');
            }
            
            if(t.Total_Sleeper_Quota_Seats__c > trainOldMap.get(t.Id).Total_Sleeper_Quota_Seats__c ||
               t.Total_AC_Quota_Seats__c > trainOldMap.get(t.Id).Total_AC_Quota_Seats__c ||
               t.Total_General_Quota_Seats__c > trainOldMap.get(t.Id).Total_General_Quota_Seats__c)
            {
				trainNewMap.put(t.Id,t);  
            }   
        }
        
        if(trainNewMap.isEmpty())
        return;
        
        Map<Id,List<Waitlist__c>> trainWaitlistMap = new Map<Id,List<Waitlist__c>>();
        Set<Id> passengerId = new Set<Id>();
        List<Waitlist__c> insertWaitlist = [SELECT Id,Name,Passenger__c,Train__c,Journey_Date__c,Quota__c,Total_Seats__c FROM Waitlist__c WHERE Train__c IN: trainNewMap.keySet()  ORDER BY CreatedDate DESC];
     	for(Waitlist__c w : insertWaitList){
            passengerId.add(w.Passenger__c);
            if(!trainWaitlistMap.keySet().contains(w.Train__c)){
                trainWaitlistMap.put(w.Train__c,new List<Waitlist__c>{w});
            }else{
                trainWaitlistMap.get(w.Train__c).add(w);
            }
        }
        
        Map<Id,Passenger__c> passengerMap = new Map<Id,Passenger__c>([SELECT Id,Email__c,Name FROM Passenger__c WHERE Id IN: passengerId]);
        
        
        
        
        for(Id key : trainWaitlistMap.keySet()){
            Map<String,Decimal> currentMap = new Map<String,Decimal>();
			currentMap.put('AC_Quota_Current_Seats',0);
            currentMap.put('General_Quota_Current_Seats', 0);
            currentMap.put('Sleeper_Quota_Current_Seats',0);
            for(Waitlist__c w : trainWaitlistMap.get(key)){
                String totalSeats = 'Total_' + w.Quota__c + '_Quota_Seats__c';
                String bookedSeats = w.Quota__c + '_Quota_Booked_Seats__c'; 
                String currentSeats = w.Quota__c+ '_Quota_Current_Seats';
                if(w.Total_Seats__c <= ((Decimal)trainNewMap.get(w.Train__c).get(totalSeats) - (Decimal)trainNewMap.get(w.Train__c).get(bookedSeats) - currentMap.get(currentSeats) )){
                    Decimal temp = currentMap.get(currentSeats);
                    temp += w.Total_Seats__c;
                    currentMap.put(currentSeats, temp);
                    deleteWaitlistAndCreateReservation(w,trainNewMap,passengerMap);
                }
            }
            
            
        }
        
        List<ReservationEvent__e> eventsList = convertListToEventList(); 
        
        if(!toDelete.isEmpty()){
            delete toDelete;
        }
        if(!eventsList.isEmpty()){
            EventBus.publish(eventsList);
        }
        if(!mails.isEmpty()){
            contextFromUpdate = true;
            Messaging.SendEmail(mails);
        }
        
    }
    
    public static List<ReservationEvent__e> convertListToEventList(){
        List<ReservationEvent__e> eventsList = new List<ReservationEvent__e>();
        for(Reservation__c r : resList){
            ReservationEvent__e event = new ReservationEvent__e();
            event.Status__c = r.Status__c;
            event.Journey_Date__c = r.Journey_Date__c;
            event.Insert_From_Waitlist__c = r.Insert_From_Waitlist__c;
            event.Total_Seats__c = r.Total_Seats__c;
            event.PassengerId__c = r.Passenger__c;
            event.TrainId__c = r.Train__c;
            event.Quota__c = r.Quota__c;
            eventsList.add(event);
        }
        
        return eventsList;
    }
    
}
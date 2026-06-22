public class TETPracticePaper3TriggerController {
	
    public static void checkForAttendee(List<Custom_Junction_EventAndAttendee__c> newList){
        Set<Id> EventId = new Set<Id>();
        Set<Id> AttendeeId = new Set<Id>();
		Map<Id,Custom_Junction_EventAndAttendee__c> newMap = new Map<Id,Custom_Junction_EventAndAttendee__c>();
        for(Custom_Junction_EventAndAttendee__c a : newList ){
            Custom_Junction_EventAndAttendee__c b = new Custom_Junction_EventAndAttendee__c(Id = a.Id, Status__c = 'Registered',Custom_Event__c = a.Custom_Event__c, Custom_Attendee__c = a.Custom_Attendee__c);
            newMap.put(a.Id,b);
            //a.Status__c = 'Registered';
            if(a.Custom_Attendee__c != null){
                AttendeeId.add(a.Custom_Attendee__c);
            }
            if(a.Custom_Event__c != null){
                EventId.add(a.Custom_Event__c);
            }
        }
        
        List<Custom_Junction_EventAndAttendee__c> toAddInWaitlist = new List<Custom_Junction_EventAndAttendee__c>();
        List<Custom_Waitlist__c> waitlist = new List<Custom_Waitlist__c>();
        
        
        Map<Id,Custom_Event__c> eventsMap;
        Map<Id,Custom_Attendee__c> attendeesMap;
        Map<Id,Custom_Event__c> finalEventsMap = new Map<Id,Custom_Event__c>();
        if(!AttendeeId.isEmpty() && !EventId.isEmpty()){
            eventsMap = new Map<Id,Custom_Event__c> ([SELECT Id, Name,Attendee_Limit__c, Total_Attendee__c,Registration_Fees__c FROM Custom_Event__c WHERE Id IN:EventId]);
            attendeesMap = new Map<Id,Custom_Attendee__c>([SELECT Id,Amount__c,Name,Email__c FROM Custom_Attendee__c WHERE Id IN: AttendeeId]);
            for(Custom_Junction_EventAndAttendee__c a : newList){
                if(attendeesMap.get(a.Custom_Attendee__c).Amount__c - eventsMap.get(a.Custom_Event__c).Registration_Fees__c <= 0){
                    a.addError('You have insufficient balance');
                }else{
                    attendeesMap.get(a.Custom_Attendee__c).Amount__c -= eventsMap.get(a.Custom_Event__c).Registration_Fees__c;
                    finalEventsMap.put(a.Custom_Event__c,eventsMap.get(a.Custom_Event__c));
                }
            }
            update attendeesMap.values();
        }
        
        if(!finalEventsMap.values().isEmpty()){
        
            for(Custom_Junction_EventAndAttendee__c a : newList){
                if(finalEventsMap.get(a.Custom_Event__c).Attendee_Limit__c < finalEventsMap.get(a.Custom_Event__c).Total_Attendee__c + 1){
                    
                    ToastNotificationEvent__e event = new ToastNotificationEvent__e();
        			event.Description__c = 'You can not register for this event. You have been added to the waiting list.';
        			EventBus.publish(event);
                    
                    /*
                    CustomNotificationType notificationType = 
                                                    [SELECT Id, DeveloperName 
                                                     FROM CustomNotificationType 
                                                     WHERE DeveloperName='Waitlist_Custom_Notification' 
                                                     WITH USER_MODE
                                                     LIMIT 1];
                    Messaging.CustomNotification notification = new Messaging.CustomNotification();
					notification.setTitle('Warning');
        			notification.setBody('You can not register for this event. You have been added to the waiting list.');
                    notification.setNotificationTypeId(notificationType.Id);
        			notification.setTargetId('005g5000006Qc9R');
                    Set<String> recipientsIds = new Set<String>();
                    recipientsIds.add('005g5000006Qc9R');
                    notification.send(recipientsIds);
                    */
                    newMap.get(a.Id).Status__c = 'Waitlist';
                    toAddInWaitlist.add(a);
                }
            }
            Set<Id> customWaitlistId = new Set<Id>();
            for(Custom_Junction_EventAndAttendee__c a : toAddInWaitlist){
                Custom_Waitlist__c w = new Custom_Waitlist__c(Custom_Junction_EventAndAttendee__c = a.Id);
                customWaitlistId.add(a.Id);
                waitlist.add(w);
            }
            
            if(!waitlist.isEmpty()){
                insert waitlist;
            }
            
            
            
            
            //sendRegistrationMail(newMap.values(),eventsMap,attendeesMap);
            
            update newMap.values();
        }
        
    }
    
    
    public static void checkForStatusUpdate(Map<Id,Custom_Junction_EventAndAttendee__c> oldMap , List<Custom_Junction_EventAndAttendee__c> newList){
        Set<Id> attendeeId = new Set<Id>();
        Set<Id> eventId = new Set<Id>();
        List<Custom_Junction_EventAndAttendee__c> newStatusList = new List<Custom_Junction_EventAndAttendee__c>();
        for(Custom_Junction_EventAndAttendee__c a : newList){
            if(a.Status__c == 'Cancelled' && oldMap.get(a.Id).Status__c == 'Registered'){
                newStatusList.add(a);
                eventId.add(a.Custom_Event__c);
                attendeeId.add(a.Custom_Attendee__c);
            }
        }
        
        Map<Id,Custom_Junction_EventAndAttendee__c> junctionList = new Map<Id,Custom_Junction_EventAndAttendee__c>([SELECT Id FROM Custom_Junction_EventAndAttendee__c WHERE Status__c = 'Waitlist' AND Custom_Event__c IN: eventId ORDER BY CreatedDate ASC]);
        
        List<Custom_Waitlist__c> waitlist = [SELECT Id FROM Custom_Waitlist__c WHERE Custom_Junction_EventAndAttendee__c IN: junctionList.keySet()];
        
        for(Custom_Junction_EventAndAttendee__c a : junctionList.Values()){
            a.Status__c = 'Registered';
        }
        
        if(!newStatusList.isEmpty()){
            Map<Id,Custom_Event__c> eventsMap = new Map<Id,Custom_Event__c> ([SELECT Id, Name,Attendee_Limit__c, Total_Attendee__c,Registration_Fees__c FROM Custom_Event__c WHERE Id IN:eventId]);
            Map<Id,Custom_Attendee__c> attendeesMap = new Map<Id,Custom_Attendee__c>([SELECT Id,Amount__c,Name,Email__c FROM Custom_Attendee__c WHERE Id IN: attendeeId]);
            for(Custom_Junction_EventAndAttendee__c a : newStatusList){
                attendeesMap.get(a.Custom_Attendee__c).Amount__c += eventsMap.get(a.Custom_Event__c).Registration_Fees__c;
            }
            sendRegistrationMail(newStatusList,eventsMap,attendeesMap); 
            update attendeesMap.values();
        }
        
        if(!waitlist.isEmpty()){
         update junctionList.values();
         delete waitlist;   
        }
        
    }
    
    public static void sendRegistrationMail(List<Custom_Junction_EventAndAttendee__c> newList, Map<Id,Custom_Event__c> eventsMap, Map<Id,Custom_Attendee__c> attendeesMap){
        System.debug(attendeesMap);
        System.debug(eventsMap);
        
        List<ContentVersion> pdfFileList = new List<ContentVersion>();
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        
        for(Custom_Junction_EventAndAttendee__c a : newList){
            String HS = '<html><body>Hello '+ attendeesMap.get(a.Custom_Attendee__c).Name + ', <br> Here are the details of your recent subscription:-' +
                '<br>Event Name :- '+ eventsMap.get(a.Custom_Event__c).Name +
                '<br>Status :- '+ a.Status__c +
                '<br>Balance Amount :- '+ attendeesMap.get(a.Custom_Attendee__c).Amount__c +
                '</body></html>';
            Blob pdfBlob = Blob.toPdf(HS); // generated using Blob.toPdf()
            ContentVersion pdfFile = new ContentVersion();
            pdfFile.Title = 'Event.pdf';
            pdfFile.PathOnClient = 'Event.pdf';
            pdfFile.VersionData = pdfBlob;
            pdfFile.IsMajorVersion = true;
            pdfFile.FirstPublishLocationId = a.Id;
			
            pdfFileList.add(pdfFile);
            
            
			Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {attendeesMap.get(a.Custom_Attendee__c).Email__c};
            mail.setToAddresses(toAddresses);
            mail.setSubject('Regarding Registration');
            String body = '<html><body>Hello '+ attendeesMap.get(a.Custom_Attendee__c).Name + ', <br>';
            if(a.Status__c == 'Registered'){
                body+= 'You have successfully subscribed to ' + eventsMap.get(a.Custom_Event__c).Name + '.'; 
            }else if(a.Status__c == 'Waitlist'){
                body+= 'You have been added to waitlist of ' + eventsMap.get(a.Custom_Event__c).Name + ' as limit of attendees has reached.You will register to event if someone cancels.';
            }else{
                body+= 'You have successfully cancelled your subscription from ' + eventsMap.get(a.Custom_Event__c).Name + '.';
            }
			body+='Your remaining balanace is ' + attendeesMap.get(a.Custom_Attendee__c).Amount__c +
                '<br>You can find the detailed pdf in attachment.<br><br>Thanks,<br>Cyntexa Management Company.</body></html>' ;
            
            mail.setHtmlBody(body);
            
            //PDF
            
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(pdfFile.Title);
            efa.setBody(pdfBlob);
            efa.setContentType('application/pdf');
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
            
            
            // Pass this email message to the built-in sendEmail method 
            // of the Messaging class
            
            mailList.add(mail);
        }
        
        if(!pdfFileList.isEmpty())
        insert pdfFileList;
		
        if(!mailList.isEmpty())
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mailList);
    }
}
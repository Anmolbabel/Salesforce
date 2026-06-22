public class TETPracticePaper4TriggerController {
	
    public static void checkSlotOccupied(List<Account_Meeting__c> newList){
        Set<Id> accountIds = new Set<Id>();
        for(Account_Meeting__c a : newList){
            if(a.Account__c !=  null){
                accountIds.add(a.Account__c);
            }
        }
        
        if(!accountIds.isEmpty()){
            Map<Id,Account_Meeting__c> otherMeetingsMap = new Map<Id,Account_Meeting__c>([SELECT Id,Account__c,Meeting_Start_Time__c, Meeting_End_Time__c FROM Account_Meeting__c WHERE Account__c IN: accountIds]);
            Map<Id,List<Account_Meeting__c>> accountMeetingMap = new Map<Id,List<Account_Meeting__c>>();
            
            for(Account_Meeting__c a : otherMeetingsMap.values()){
                if(!accountMeetingMap.keySet().contains(a.Account__c)){
                    accountMeetingMap.put(a.Account__c,new List<Account_Meeting__c>{a});
                }else{
                    accountMeetingMap.get(a.Account__c).add(a);
                }
            }
            
            for(Account_Meeting__c a : newList){
                if(accountMeetingMap.keySet().contains(a.Account__c)){
                    for(Account_Meeting__c otherMeeting : accountMeetingMap.get(a.Account__c)){
                        if((a.Meeting_Start_Time__c >= otherMeeting.Meeting_Start_Time__c && a.Meeting_Start_Time__c <= otherMeeting.Meeting_End_Time__c) ||
                          	a.Meeting_End_Time__c >= otherMeeting.Meeting_Start_Time__c && a.Meeting_End_Time__c <= otherMeeting.Meeting_End_Time__c){
                            a.addError('Vendor is already assigned to some slot');
                        }
                    }
                }
            }
            
            
        }
    }
    
}
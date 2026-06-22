public class PP2 {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountData(){
        return [SELECT BillingState, BillingCity, Id, Name,showButton__c, (select Name,isAction__c from Contacts) FROM Account];
    }
    
    @AuraEnabled
    public static List<Account> getSearchData(String state,String city, String email){
        System.debug(state);
        System.debug(city);
        System.debug(email);
        String q = 'SELECT BillingState, BillingCity, Id, Name, Company_Email__c, (select Name,isAction__c from Contacts) FROM Account where Id != Null ';
        
        if(state != null && state.trim() != ''){
            System.debug(state.trim());
            q+= ' and BillingState like \'%' + state + '%\'';
        }
        
        if(city != null && city.trim() != ''){
            System.debug(city.trim());
            q += ' and BillingCity like \'%' + city + '%\'';
        }
        if(email != null && email.trim() != ''){
            System.debug(email.trim());
            q += ' and Company_Email__c like \'%' + email + '%\'';
        }
        System.debug(q);
        List<Account> acc = Database.query(q);
        return acc;
    }
}
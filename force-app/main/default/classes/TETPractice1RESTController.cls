@RestResource(UrlMapping='/tetpractice1')
global with sharing class TETPractice1RESTController {
    
    @HttpPost
    global static String createRecords(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        List<WrapperClass> wrapper = (List<WrapperClass>)JSON.deserialize(str, List<WrapperClass>.class);
        
        Map<WrapperClass,Account> parentToWrapper = createParentAccount(wrapper);
        
        //createChildAccounts(parentToWrapper); 
        return 'Success';
    }
    
    public class WrapperClass{
            String Name;
            Integer AnnualRevenue;
            Integer numberOfContact;
            Integer numberOfAccount;
            Boolean contactPerAccount;
    }
    
    public static Map<WrapperClass,Account> createParentAccount(List<WrapperClass> wrapper){
        List<Account> parentAccounts = new List<Account>();
        Map<WrapperClass,Account> parentToWrapper = new Map<WrapperClass,Account>();
		For(WrapperClass w : wrapper){
        	Account parentAccount = new Account(Name=w.Name,AnnualRevenue=w.AnnualRevenue);
            parentAccounts.add(parentAccount);
            parentToWrapper.put(w,parentAccount);
            
        }
        
        insert parentAccounts;
        
        for(WrapperClass w : parentToWrapper.keySet()){
            System.debug(parentToWrapper.get(w));
        }
        return parentToWrapper;
    }
    
    public static void createChildAccounts(Map<Account,WrapperClass> parentToWrapper){
        List<Account> childAccounts = new List<Account>();
        List<Contact> childContacts = new List<Contact>();
        Map<Account,WrapperClass> childToWrapper = new Map<Account,WrapperClass>();
        for(Account parent : parentToWrapper.keySet()){
            for(Integer i=1;i<=parentToWrapper.get(parent).numberOfAccount;i++){
                Account childAccount = new Account(Name=parent.Name + ' '+ i,ParentId=parent.Id);
                childAccounts.add(childAccount);
                childToWrapper.put(childAccount,parentToWrapper.get(parent));
            }
            
            if(!parentToWrapper.get(parent).contactPerAccount){
                for(Integer i=1;i<=parentToWrapper.get(parent).numberOfContact;i++){
                	Contact childContact = new Contact(LastName='Test Child Contact '+ parent.Name + ' '+ i,AccountId=parent.Id);
                	childContacts.add(childContact);
            	}
            }
        }
        insert childAccounts;
        
        for(Account child : childToWrapper.keySet()){
            if(childToWrapper.get(child).contactPerAccount){
                for(Integer i=1;i<childToWrapper.get(child).numberOfContact;i++){
                    Contact childContact = new Contact(LastName='Test Child Contact '+ child.Name + ' '+ i,AccountId=child.Id);
                	childContacts.add(childContact);
                }
            }
        }
        insert childContacts;
    }
}
public class WireController {
	@AuraEnabled(cacheable=true)
    public static void method1(){
        createAccount();
    }
    
    public static void createAccount(){
        //String name = 'Yooo';
        //Account a = new Account(Name=name);
        //System.debug(a);
        //insert a;
        TestEvent__e event = new TestEvent__e(Name__c= 'Anmol');
		Database.SaveResult sr = EventBus.publish(event);
		if(sr.isSuccess()){
    		System.debug('Published');
		}else{
    		for(Database.Error err : sr.getErrors()){
        		System.debug('Error ---> ' + err);
    		}		
		}
    }
    
    @InvocableMethod(label='Create Account' description = 'Creates Account')
    public static void method2(){
        String name = 'Anmol2';
        Account a = new Account(Name=name);
        insert a;
    }
}
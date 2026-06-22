@RestResource(UrlMapping='/account/*')
global class ApexRestClass {
	
    @HttpPost
    global static void method(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        System.debug(str);
        WrapperClass m1 = (WrapperClass) JSON.deserialize(str,WrapperClass.class);
        System.debug(m1);
    }
    
    public class WrapperClass{
        String accountName;
        String industry;
        Integer numberOfEmployees;
    }
}
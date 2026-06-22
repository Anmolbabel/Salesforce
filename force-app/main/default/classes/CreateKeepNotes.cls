public class CreateKeepNotes {
	@future (callout=true)
    public static void createNote(String title,String text){
        HttpRequest req = new HttpRequest();
		req.setEndpoint(' https://voucher-subpanel-tacky.ngrok-free.dev/notes');
		req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"title":"' + title + '","text":"'+ text + '"}';
        req.setBody(body);
        
        Http h = new Http();
        HttpResponse res = h.send(req);
        System.debug(res);
    }
    
    public static void getNote(){
        HttpRequest req = new HttpRequest();
		req.setEndpoint(' https://voucher-subpanel-tacky.ngrok-free.dev/notes/getall');
		req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        
        Http h = new Http();
        HttpResponse res = h.send(req);
        System.debug(res.getBody());
    }
}
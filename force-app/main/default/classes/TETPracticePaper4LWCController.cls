public with sharing class TETPracticePaper4LWCController {

    @AuraEnabled(cacheable=true)
    public static List<String,Object> getArticles(){
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');
        String endpoint = 'https://newsapi.org/v2/top-headlines?apikey=1be19338ddee4a449effae5bf0ecdc7e&country=us&category=business';
		req.setEndpoint(endpoint);
        Http h = new Http();
        HttpResponse response = h.send(req);
        String body = response.getBody().toString();
		Map<String,Object> m1 = (Map<String,Object>)(JSON.deserializeUntyped(body));
		return m1;
    }



    public class HttpWrapper{
        Integer totalResults;
        List<Object> articles;
    }

}
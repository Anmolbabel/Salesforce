/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : tetpracticepaperlwccontroller
 * Author          : <YourName>
 * Created Date    : Jun 11, 2026
 * Last Modified By: <YourName>
 * Last Modified On: Jun 11, 2026
 * Description     : This class implements for......
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jun 11, 2026  │ <YourName>   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public class tetpracticepaperlwccontroller {

	@AuraEnabled(cacheable=true)
    public static Map<String,Object> getArticles(){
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

}
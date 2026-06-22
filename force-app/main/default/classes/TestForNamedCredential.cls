public class TestForNamedCredential {
	
    public static void callInvoiceGen(){
        
        InvoiceWrapper w = new InvoiceWrapper();
        w.from_x = 'Test_Bill';
        w.to = 'Test_Bill_To';
        LineItems a = new LineItems();
        a.name = 'Item1';
        a.quantity = 1;
        a.unit_cost = 1;
        a.description = 'Take it';
        w.items = new List<LineItems>{a};
		
		String asses = JSON.serialize(w);
        System.debug(asses);
        String two =asses.replace('from_x','from');
        System.debug(two);
        Object result = JSON.deserializeUntyped(two);
        Map<String, Object> map1 = (Map<String, Object>) result;
        System.debug(map1);
        
        
        
        HttpRequest req = new HttpRequest();
        req.setHeader('Authorization','Bearer sk_OFvIZC39WKqVEgsg1GuC6tphC0q77T8y');
        req.setHeader('Content-Type','application/json');
        req.setMethod('POST');
        req.setBody(two);
        
        req.setEndpoint('https://invoice-generator.com');
        
        Http h = new Http();
        HttpResponse res = h.send(req);
        System.debug(res.getBody());
        
        //String response = res.getBodyasBlob();
        
        //Blob b = blob.toPDF(resposne);
        
        Blob pdfBlob = res.getBodyasBlob();
        ContentVersion cv=new ContentVersion();
        cv.Title ='DemoPDF.pdf';
        cv.PathOnClient='DemoPDF.pdf';
        cv.versionData = pdfBlob;
        cv.isMajorVersion = true;
        cv.FirstPublishLocationId = '001g500000PpAqMAAV'; // Dont use HardCoded Id 
        insert cv;
        
        
      
        
        
        
    }
    
    
    public class InvoiceWrapper{
        String from_x;
        String to;
        List<LineItems> items;
    }
    
    public class LineItems{
		String name;
        Integer quantity;
        Integer unit_cost;
        String description;
    }
    
    
    public static void parseCSV(){
		ContentVersion cv = [SELECT Id,Title,FileType,FileExtension,VersionData  FROM ContentVersion WHERE ContentDocumentId = '069g5000005fR2zAAE'];
        Blob myBlob = cv.VersionData;
        String csvString = myBlob.toString();
        System.debug(myBlob.toString());
        List<String> splittedString = csvString.split('\r\n');
        System.debug(splittedString.size());
        
        Map<String,Integer> m1 = new Map<String,Integer>{
            'FNAME' => 0,
			'LNAME' => 0,
			'CELL'  => 0,
			'EMAIL' => 0
        };
        
		List<String> header = splittedString[0].split(',');
        
        for(Integer i=0;i<header.size();i++){
            m1.put(header[i],i);
        }
        
        boolean flag = true;
        List<Contact> toInsert = new List<Contact>();
        for(String s : splittedString){
            if(flag){
                flag=false;
                continue;
            }
            List<String> rows = s.Split(',');
            Contact c = new Contact();
            c.LastName = rows[m1.get('LNAME')];
            c.FirstName = rows[m1.get('FNAME')];
            c.Email = rows[m1.get('EMAIL')];
            c.Phone = rows[m1.get('CELL')];
            toInsert.add(c);
        }
        
        System.debug(toInsert);
        
        insert toInsert;

    }
    
}
public with sharing class TETPractice3LWCController {
    
    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getRecords(){
        return [SELECT Id,Name,Amount,ExpectedRevenue,StageName FROM Opportunity];
    }

    @AuraEnabled(cacheable=true)
    public static List<AggregateResult> getOppRecords(){
        return [SELECT Account.BillingCountry,SUM(Amount) FROM Opportunity GROUP BY Account.BillingCountry];
    }
}
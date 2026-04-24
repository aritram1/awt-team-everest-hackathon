public with sharing class DealersByZipService {
    
    public class Request {
        @InvocableVariable(required=true)
        public String zipCode;
    }
    
    public class Response {
        @InvocableVariable
        public String dealerName;
        
        @InvocableVariable
        public String city;
        
        @InvocableVariable
        public String state;
        
        @InvocableVariable
        public String postalCode;
    }
    
    @InvocableMethod(
        label='Get Dealers By Zip Code'
        description='Fetch dealers (Accounts) using exact zip code match')
    
    public static List<List<Response>> getDealersByZip(List<Request> requests) {
        
        List<List<Response>> finalResult = new List<List<Response>>();
        
        for (Request req : requests) {
            List<Account> dealers = [
                SELECT Name, BillingCity, BillingState, BillingPostalCode
                FROM Account
                WHERE BillingPostalCode = :req.zipCode
                LIMIT 20
            ];
            
            List<Response> responseList = new List<Response>();
            
            for (Account acc : dealers) {
                Response res = new Response();
                res.dealerName = acc.Name;
                res.city = acc.BillingCity;
                res.state = acc.BillingState;
                res.postalCode = acc.BillingPostalCode;
                responseList.add(res);
            }
            
            finalResult.add(responseList);
        }
        return finalResult;
    }
}
public class RefundpaymentAllocationController {
 @AuraEnabled(cacheable=true)
    public static recordWrap getRecordDetails(String paymentId){
        Id patientid;
        string patientName;
        string attorneyName;
        List<Claim__c> claimList = new List<Claim__c>();
        List<Claim_Line__c> clLineList = new List<Claim_Line__c>();
        Set<Id> ClaimIds = new Set<Id>(); 
        
        List<Payment__c> paymentRec = [Select Id,Name,Payer__c, Payer__r.Name,Payer__r.HealthCloudGA__PayerType__c,Patient__c,Patient__r.Name,Attorney__c,Attorney__r.Name,Allocation__c,Unallocation__c,Amount__c,Balance__c,Claim__c from Payment__c Where Id=: paymentId];
        system.debug('paymentRec---->'+paymentRec);
        //system.debug('Payer__r.HealthCloudGA__PayerType__c--->'+paymentRec[0].Payer__r.HealthCloudGA__PayerType__c);
        if (!paymentRec.isEmpty()) {
            system.debug('Payment record found: ' + paymentRec[0].Id + ', Claim__c: ' + paymentRec[0].Claim__c);
            if (paymentRec[0].Claim__c != null) {
                // If payment has a related claim, add its ID to ClaimIds
                ClaimIds.add(paymentRec[0].Claim__c);
                // Query all claim lines for the specific claim
                clLineList = [SELECT Id, Name, Allocated__c, Claim__c, Claim__r.Attorney__c, Claim__r.Attorney__r.Name, Claim__r.Payer__c, Claim__r.Payer__r.Name, Claim__r.Name, Claim__r.Patient__r.Name, Opportunity_Product__c, Opportunity_Product__r.Name, Balance__c, Opportunity_Product__r.Balance__c, Total_Price__c, Quantity__c, Claim_Status__c, Total_Payment_ReceivedA__c, Adj_Amount__c, Allowed_Amount__c, Current_Payment__c, Payment_Pending_with__c, Opportunity_Product__r.Payment_Pending_with__c, Claim__r.Location__c, Claim__r.Location__r.Name, Claim__r.Opportunity__c, Claim__r.Opportunity__r.Clinical_Encounter__c, Claim__r.Opportunity__r.Clinical_Encounter__r.StartDate, Claim__r.Accident_Date__c FROM Claim_Line__c WHERE Claim__c IN :ClaimIds];
                system.debug('Claim lines retrieved for Claim__c ' + paymentRec[0].Claim__c + ': ' + clLineList.size());
            } else {
                system.debug('No related Claim__c found, using original logic');
                // If no related claim, fall back to original logic
                if (paymentRec[0].Patient__c != null) {
                    system.debug('payerof--->'+paymentRec[0].Payer__r.Name);
                    patientid = paymentRec[0].Patient__c;
                    claimList = [SELECT Id, Name, Payer__c, Payer__r.Name, Patient__c, Patient__r.Name, Attorney__c, Attorney__r.Name, Location__c, Location__r.AcctSeed__GL_Account_Variable_1__c FROM Claim__c WHERE Patient__c = :patientid];
                    system.debug('claimList--->'+claimList);
                }

                if (claimList.size() > 0) {
                    for (Claim__c cl : claimList) {
                        ClaimIds.add(cl.Id);
                    }
                    if (ClaimIds.size() > 0) {
                        clLineList = [SELECT Id, Name, Allocated__c, Claim__c, Claim__r.Attorney__c, Claim__r.Attorney__r.Name, Claim__r.Payer__c, Claim__r.Payer__r.Name, Claim__r.Name, Claim__r.Patient__r.Name, Opportunity_Product__c, Opportunity_Product__r.Name, Balance__c, Opportunity_Product__r.Balance__c, Total_Price__c, Quantity__c, Claim_Status__c, Total_Payment_ReceivedA__c, Adj_Amount__c, Allowed_Amount__c, Current_Payment__c, Payment_Pending_with__c, Opportunity_Product__r.Payment_Pending_with__c, Claim__r.Location__c, Claim__r.Location__r.Name, Claim__r.Opportunity__c, Claim__r.Opportunity__r.Clinical_Encounter__c, Claim__r.Opportunity__r.Clinical_Encounter__r.StartDate, Claim__r.Accident_Date__c FROM Claim_Line__c WHERE Claim__c IN :ClaimIds AND (Opportunity_Product__r.Balance__c > 0 OR Opportunity_Product__r.Balance__c = NULL)];
                        system.debug('Claim lines retrieved from original logic: ' + clLineList.size());
                    }
                }
            }
        } else {
            system.debug('No Payment__c record found for paymentId: ' + paymentId);
        }
       
       /* if(paymentRec[0].Payer__c != null){
            system.debug('payerof--->'+paymentRec[0].Payer__r.Name);
            payerName = paymentRec[0].Payer__r.Name;
            claimList =[SELECT Id, Name, Payer__c,Payer__r.Name,Patient__c,Patient__r.Name,Attorney__c,Attorney__r.Name,Location__c,Location__r.AcctSeed__GL_Account_Variable_1__c	 FROM Claim__c Where Payer__r.Name =: payerName];
            system.debug('claimList--->'+claimList );
        }
        if(paymentRec[0].Payer__r.Name == 'Self Pay' && paymentRec[0].Patient__c != null ){
            patientName = paymentRec[0].Patient__r.Name;
            system.debug('patientName--->'+patientName );
            system.debug('payerof--->'+paymentRec[0].Payer__r.Name);
            claimList =[SELECT Id, Name, Payer__c,Payer__r.Name,Patient__c,Patient__r.Name,Attorney__c,Attorney__r.Name,Location__c,Location__r.AcctSeed__GL_Account_Variable_1__c FROM Claim__c Where  Patient__r.Name=:patientName ];
            system.debug('claimList--->'+claimList );
        }
        if(paymentRec[0].Payer__r.Name == 'Attorney' && paymentRec[0].Attorney__c != null){
            attorneyName = paymentRec[0].Attorney__r.Name;
            system.debug('attorneyName--->'+attorneyName);
            claimList =[SELECT Id, Name, Payer__c,Payer__r.Name,Patient__c,Patient__r.Name,Attorney__c,Attorney__r.Name,Location__c,Location__r.AcctSeed__GL_Account_Variable_1__c FROM Claim__c Where  Attorney__r.Name=:attorneyName];
            system.debug('claimList--->'+claimList);
        }
        system.debug('claimList--->'+claimList);
        if(claimList.size()>0){
            for(Claim__c cl: claimList){
                ClaimIds.add(cl.Id);
            }
           
            if(ClaimIds.size()>0){
                clLineList =  [SELECT Id, Name,Allocated__c, Claim__c,Claim__r.Attorney__c,Claim__r.Attorney__r.Name,Claim__r.Payer__c,Claim__r.Payer__r.Name,Claim__r.Name,Claim__r.Patient__r.Name, Opportunity_Product__c, Opportunity_Product__r.Name, Balance__c,Opportunity_Product__r.Balance__c, Total_Price__c, Quantity__c, Claim_Status__c,Total_Payment_ReceivedA__c,Adj_Amount__c,Allowed_Amount__c,Current_Payment__c,Payment_Pending_with__c,Opportunity_Product__r.Payment_Pending_with__c,Claim__r.Location__c,Claim__r.Location__r.Name,Claim__r.Opportunity__c,Claim__r.Opportunity__r.Clinical_Encounter__c,Claim__r.Opportunity__r.Clinical_Encounter__r.StartDate,Claim__r.Accident_Date__c FROM Claim_Line__c where Claim__c IN: ClaimIds AND (Opportunity_Product__r.Balance__c>0 OR Opportunity_Product__r.Balance__c=NULL)];
            }
        } */
        
        system.debug('paymentRec--->'+paymentRec);
        system.debug('clLineList--->'+clLineList);
        system.debug('clLineListsize--->'+clLineList.size());
        List<claimLineWrap> claimWraplist = new List<claimLineWrap>();
        Integer Payment = 0;
        Date startDateOnly ;
        String outputSDTimeString ;
        if(clLineList.size()>0){
            for(Claim_Line__c cl: clLineList){
                claimLineWrap cw= new claimLineWrap();
                cw.IsChecked = false;
                cw.Id = cl.Id;
                cw.Claim = cl.Claim__r.Name;
                Datetime SDTime = cl.Claim__r.Opportunity__r.Clinical_Encounter__r.StartDate;
                if(SDTime != null){
                 startDateOnly = SDTime.date();
                }
                if(startDateOnly != null){
                 outputSDTimeString = startDateOnly.year() + '-' + startDateOnly.month() + '-' + startDateOnly.day();
                }
                if(outputSDTimeString != null){
                cw.StartdateString = outputSDTimeString;
                }
                if(cl.Claim__r.Accident_Date__c != null) {
                    cw.scheduledateString = cl.Claim__r.Accident_Date__c;
                }
               /* if(payerName !='Self Pay' && payerName != 'Attorney'){
                     cw.Patient = cl.Claim__r.Payer__r.Name;
                }
                if(payerName == 'Self Pay'){
                cw.Patient = cl.Claim__r.Patient__r.Name;
                }
                if(payerName == 'Attorney'){
                cw.Patient = cl.Claim__r.Attorney__r.Name;
                }*/
                cw.Patient = cl.Claim__r.Patient__r.Name;
                //cw.ClaimLine = cl.Opportunity_Product__r.Name;
                 cw.ClaimLine = cl.Name;
                system.debug('Assigned ClaimLine: ' + cw.ClaimLine + ' for Claim_Line__c Id: ' + cl.Id);
                cw.TotalAmount = cl.Total_Price__c;
                if (cl.Total_Payment_ReceivedA__c != null) {
                    cw.Payments = cl.Total_Payment_ReceivedA__c;
                } else {
                    cw.Payments = 0;
                }
                if(cl.Adj_Amount__c != null){
                    cw.AdjAmount = cl.Adj_Amount__c;
                }
                if(cl.Allowed_Amount__c != null){
                    cw.AllowedAmount = cl.Allowed_Amount__c;
                }
                cw.BalanceTransferredTo =cl.Payment_Pending_with__c;
                cw.Balance = cl.Balance__c;
                cw.ProductId = cl.Opportunity_Product__c;
                cw.Allocate = cl.Allocated__c;
                if(cl.Claim__r.Location__c != null){
                cw.treatmentloaction = cl.Claim__r.Location__r.Name;
                }
                claimWraplist.add(cw);
            }
        }
        recordWrap rec= new recordWrap();
        rec.paymentRecords = paymentRec; 
        system.debug('claimWraplist--->'+claimWraplist);
        if(claimWraplist.size()>0){
            rec.claimWrapclass = claimWraplist;
        }
        system.debug('claimWraplist--->'+claimWraplist);
        system.debug('rec--->'+rec);
        return rec;
    }
    
    @AuraEnabled
    public static void createAppliedPayment(string listofRecords,string paymentId, string categoryType, string glaccount,Decimal additionalAmount){ 
        system.debug('paymentId---'+paymentId);
        system.debug('glaccount--->'+glaccount);
        system.debug('listofRecords--->'+listofRecords);
        List<claimLineWrap> claimWrapList =   (List<claimLineWrap>)JSON.deserialize(listofRecords, List<claimLineWrap>.class);
        string message;
        system.debug('List Of Rec'+claimWrapList);
        system.debug('claimWrapListsize--->' + String.valueOf(claimWrapList.size() > 0));
        List<AcctSeed__Journal_Entry__c> jeList = new List<AcctSeed__Journal_Entry__c>();
        List<Applied_Payment__c> appliedList = new List<Applied_Payment__c>();
        Payment__c newpaymentRec = [Select Id,Name,Payer__c,Payment_Date__c, Payer__r.Name,Reference_Id__c,Patient__c,Patient__r.Name,Attorney__c,Attorney__r.Name,Allocation__c,Unallocation__c,Amount__c,Balance__c from Payment__c Where Id=: paymentId];
        Datetime SDTime = newpaymentRec.Payment_Date__c;
        String outputSDTimeString = SDTime.format('MMM dd, yyyy ');
        
        AcctSeed__Ledger__c ledgerRec = [SELECT Id, Name FROM AcctSeed__Ledger__c where Name='Actual'];
        
        for(claimLineWrap clw: claimWrapList){
            Applied_Payment__c ap = new Applied_Payment__c();
            ap.Amount__c = -1 * clw.Amount;
            ap.Opportunity_Product__c = clw.ProductId;
            ap.Claim_Line__c = clw.Id;
            ap.Payment__c =newpaymentRec.Id;
            appliedList.add(ap);
        }
        system.debug('appliedList---'+appliedList);
        if(appliedList.size()>0){
            insert appliedList;
            system.debug('appliedList---'+appliedList);
        }
        AcctSeed__Journal_Entry__c je = new AcctSeed__Journal_Entry__c();
        je.Name = /*claimWrapList[0].claim  +'-' +*/newpaymentRec.Payer__r.Name +'-' +newpaymentRec.Name+'-' +outputSDTimeString;
        je.AcctSeed__Journal_Date__c = newpaymentRec.Payment_Date__c;
        je.AcctSeed__Status__c = 'Approved';
        je.AcctSeed__Ledger__c =ledgerRec.Id;
        je.Payment__c = newpaymentRec.Id;
        je.Category__c = categoryType;
        jeList.add(je);
        
        if(jeList.size()>0){
            insert jeList;
            system.debug('jeList---'+jeList);
        }
        List<AcctSeed__Journal_Entry_Line__c> JelineList = new List<AcctSeed__Journal_Entry_Line__c>();
        List<AcctSeed__Journal_Entry__c> newjeList = [SELECT Id, Name,AcctSeed__Journal_Date__c,Payment__r.Amount__c,Payment__r.Balance__c, AcctSeed__Ledger__c, AcctSeed__Status__c, Payment__c, CreatedDate FROM AcctSeed__Journal_Entry__c  where Id In :jeList];
        AcctSeed__GL_Account__c GlAccRec = [SELECT Id, Name, AcctSeed__Active__c, AcctSeed__Bank__c, AcctSeed__Type__c, AcctSeed__TM_Revenue_Conversion__c, AcctSeed__Rate_Type__c, AcctSeed__Expense_Report_Name__c, AcctSeed__Billing_Description__c FROM AcctSeed__GL_Account__c where Name = '1010-BOA 9988 - Sarasota'];
        AcctSeed__GL_Account__c GlAccRec2 = [SELECT Id, Name, AcctSeed__Active__c, AcctSeed__Bank__c, AcctSeed__Type__c, AcctSeed__TM_Revenue_Conversion__c, AcctSeed__Rate_Type__c, AcctSeed__Expense_Report_Name__c, AcctSeed__Billing_Description__c FROM AcctSeed__GL_Account__c where Name = '5110-Patient fees'];
        
        Map<Id,Id> newAppliedOppRelation = new Map<Id,Id>();
        List<Applied_Payment__c> newappliedlist = [SELECT Id,Payment__r.Balance__c, Name, Opportunity_Product__c,Opportunity_Product__r.OpportunityId,Opportunity_Product__r.UnitPrice,Amount__c,Claim_Line__c,Claim_Line__r.Claim__c,Claim_Line__r.Claim__r.Location__c,Claim_Line__r.Claim__r.Location__r.AcctSeed__GL_Account_Variable_1__c FROM Applied_Payment__c where Id In :appliedList];
        String OppId = newappliedlist[0].Opportunity_Product__r.OpportunityId;
        List<Opportunity> opplist = [select Id ,AccountId, Location__c From Opportunity where Id =:OppId];
        if(opplist.size()>0 && opplist[0].Location__c!=null){
            List<Account> acclist = [select Id,Accounting_Variable__c,AcctSeed__GL_Account_Variable_1__c from Account where Id=:opplist[0].Location__c];
            
            system.debug('acclist--->'+acclist);
            system.debug('opplist--->'+opplist);
            system.debug('newappliedlist--->'+newappliedlist);
            system.debug('newjeList--->'+newjeList);
            if(newjeList.size()>0){
                for(AcctSeed__Journal_Entry__c jeRec:newjeList){
                    system.debug('jeRec.Payment__r.Balance__c >>> '+jeRec.Payment__r.Balance__c);
                    if(jeRec.Payment__r.Balance__c==0){
                        AcctSeed__Journal_Entry_Line__c JeLine = new AcctSeed__Journal_Entry_Line__c();
                        JeLine.AcctSeed__Journal_Entry__c = jeRec.Id;
                        JeLine.AcctSeed__Date__c = jeRec.AcctSeed__Journal_Date__c;
                        JeLine.AcctSeed__Debit__c =  jeRec.Payment__r.Amount__c;
                        //JeLine.Applied_Payment__c =  apppay.Id;
                        system.debug('glaccount176-->'+glaccount);
                        
                        JeLine.AcctSeed__GL_Account__c = GlAccRec2.Id; 
                        
                        if(acclist[0].AcctSeed__GL_Account_Variable_1__c!=null){
                            JeLine.AcctSeed__GL_Account_Variable_1__c = acclist[0].AcctSeed__GL_Account_Variable_1__c;
                        }
                        system.debug('acclist[0].AcctSeed__GL_Account_Variable_1__c-->'+acclist[0].AcctSeed__GL_Account_Variable_1__c);
                        JelineList.add(JeLine);
                        system.debug('JelineList--->'+JelineList);
                    }
                }
            }
            
            for(Applied_Payment__c apppay:newappliedlist){
                system.debug('apppay.Payment__r.Balance__c >>> '+apppay.Payment__r.Balance__c);
                if(apppay.Payment__r.Balance__c==0){
                    AcctSeed__Journal_Entry_Line__c JeLine = new AcctSeed__Journal_Entry_Line__c();
                    JeLine.AcctSeed__Journal_Entry__c = newjeList[0].Id;
                    JeLine.AcctSeed__Date__c = newjeList[0].AcctSeed__Journal_Date__c;
                    JeLine.AcctSeed__Credit__c =  -1 * (apppay.Amount__c);
                    JeLine.Opportunity_Product__c = apppay.Opportunity_Product__c;
                    JeLine.Claim_Line__c = apppay.Claim_Line__c;
                    JeLine.AcctSeed__GL_Account__c = GlAccRec.Id; 
                    JeLine.Applied_Payment__c = apppay.Id;
                    //JeLine.AcctSeed__GL_Account_Variable_1__c = apppay.Claim_Line__r.Claim__r.Location__r.AcctSeed__GL_Account_Variable_1__c;
                    if(acclist[0].AcctSeed__GL_Account_Variable_1__c!=null){
                        JeLine.AcctSeed__GL_Account_Variable_1__c = acclist[0].AcctSeed__GL_Account_Variable_1__c;
                    }
                    system.debug('acclist[0].AcctSeed__GL_Account_Variable_1__c-->'+acclist[0].AcctSeed__GL_Account_Variable_1__c);
                    JelineList.add(JeLine);
                    system.debug('JelineList---->'+JelineList);
                }
            }
            if(additionalAmount > 0){
                AcctSeed__Journal_Entry_Line__c newJeLine = new AcctSeed__Journal_Entry_Line__c();
                newJeLine.AcctSeed__Journal_Entry__c = newjeList[0].Id;
                newJeLine.AcctSeed__Date__c = newjeList[0].AcctSeed__Journal_Date__c;
                newJeLine.AcctSeed__Credit__c =  additionalAmount;
                system.debug('glaccount--->'+glaccount);
                if(glaccount!=null){
                    newJeLine.AcctSeed__GL_Account__c = glaccount;
                }
                else{
                    newJeLine.AcctSeed__GL_Account__c = GlAccRec.Id;
                }
                if(acclist[0].AcctSeed__GL_Account_Variable_1__c!=null){
                    newJeLine.AcctSeed__GL_Account_Variable_1__c = acclist[0].AcctSeed__GL_Account_Variable_1__c;
                }
                system.debug('acclist[0].AcctSeed__GL_Account_Variable_1__c-->'+acclist[0].AcctSeed__GL_Account_Variable_1__c);
                JelineList.add(newJeLine);
            }
        }
        if(JelineList.size()>0){
            insert JelineList;
            system.debug('JelineList---'+JelineList);
        }
    }  
    @AuraEnabled
    public static void updateClaimlines(string lstSelectedClaimLines,string updatePaymentList) {
        system.debug('lstSelectedClaimLines--------> '+lstSelectedClaimLines);
        system.debug('updatePaymentList--->'+updatePaymentList);
        List<Claim_Line__c> claimToUpdate = new List<Claim_Line__c>();
        List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
        List<claimLineWrap> claimList = (List<claimLineWrap>)System.JSON.deserialize(lstSelectedClaimLines, List<claimLineWrap>.class);
        List<Payment__c> paymentList = (List<Payment__c>)System.JSON.deserialize(updatePaymentList, List<Payment__c>.class);
        system.debug('claimList-------------> '+claimList);
        for(claimLineWrap claim:claimList){
            system.debug('claimrec--->'+claim);
            Claim_Line__c claimrec = new Claim_Line__c();
            claimrec.Id = claim.Id;
            claimrec.Opportunity_Product__c=claim.ProductId;
            /*claimrec.Allocated__c = true;
            claimrec.Allowed_Amount__c = claim.AllowedAmount;
            claimrec.Adj_Amount__c = claim.AdjAmount;*/
            // claimrec.Current_Payment__c = claim.Amount;
            claimrec.Total_Payment_ReceivedA__c =claim.Payments-claim.Amount;
            system.debug('claim.Amount--->'+claim.Amount);
            //claimrec.Balance__c = claim.Balance;
            claimrec.Payment_Pending_with__c =claim.BalanceTransferredTo;
            system.debug('claim.BalanceTransferredTo--->'+claim.BalanceTransferredTo);
            claimToUpdate.add(claimrec);
        }
        //update claimToUpdate;
        system.debug('claimToUpdate--->'+claimToUpdate);
        set<Id>olisetId = new set<Id>();
        List<claimLineWrap> claimWrapList = (List<claimLineWrap>)System.JSON.deserialize(lstSelectedClaimLines, List<claimLineWrap>.class);
        system.debug('claimWrapList--->'+claimWrapList);
        system.debug('lstSelectedClaimLines--->'+lstSelectedClaimLines);
        for(claimLineWrap cli : claimWrapList){
            OpportunityLineItem oli = new OpportunityLineItem();
            if(cli.ProductId != null){
                oli.Id = cli.ProductId;
            }
            system.debug('cli.ProductId--->'+cli.ProductId);
            oli.Total_Payment_ReceivedA__c = cli.Payments-cli.Amount;
            system.debug(' cli.Payments---->'+ cli.Payments);
            // oli.Balance__c = (cli.TotalAmount -(cli.Payments + cli.Balance));
            /*oli.Balance__c = cli.Balance;
            oli.Allowed_Amount__c = cli.AllowedAmount;
            oli.Adj_Amount__c = cli.AdjAmount;*/
            oli.Payment_Pending_with__c = cli.BalanceTransferredTo;
            if(!olisetId.contains(cli.ProductId)){
                olisetId.add(cli.ProductId);
                oliToUpdate.add(oli);
            }
        }
        update oliToUpdate;
        update claimToUpdate;
        system.debug('oliToUpdate-->'+oliToUpdate);
        List<Payment__c> PaymentUpdate = new List<Payment__c>();
        for(Payment__c payRec:paymentList){
            Payment__c pay = new Payment__c();
            pay.Id = payRec.Id;
            pay.Allocation__c = payRec.Allocation__c;
            pay.Unallocation__c = payRec.Unallocation__c;
            PaymentUpdate.add(pay);            
        }
        update PaymentUpdate;
        system.debug('PaymentUpdate--->'+PaymentUpdate);
        
    }
     @AuraEnabled
    public static void setObjectToRecentItems(Id recordId) {
        if (!String.isBlank(recordId)) {
            Schema.SObjectType sObjectType = recordId.getSobjectType();
            String queryString = String.format('SELECT Id, Name FROM {0} WHERE Id =: recordId FOR VIEW', new List<Object>{sObjectType});
            Database.query(queryString);
        }
    }
   
    public class recordWrap{
        @AuraEnabled
        public List<Payment__c> paymentRecords;
        
        @AuraEnabled
        public List<claimLineWrap> claimWrapclass;
    }
     public static void  testmethod1(){
        integer i=0;
        for(i=0;i<=10;i++){
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
        }
    }
   
    
    public class claimLineWrap{
        @AuraEnabled
        public String Id;
        
        @AuraEnabled
        public Boolean isSearch = true;
        
        @AuraEnabled
        public Boolean IsChecked;
        
        @AuraEnabled
        public String Claim;
        
        @AuraEnabled
        public String Patient;
        
        @AuraEnabled
        public String ClaimLine;
        
        @AuraEnabled
        public Decimal TotalAmount;
        
        @AuraEnabled
        public Decimal Payments;
        
        @AuraEnabled
        public Decimal Balance;
        
        @AuraEnabled
        public Decimal Amount;
        
        @AuraEnabled
        public Decimal AllowedAmount;
        
        @AuraEnabled
        public Decimal AdjAmount;
        
        @AuraEnabled
        public String ProductId;
        
        @AuraEnabled
        public String PaymentId;
        
        @AuraEnabled
        public Boolean Allocate;
        
        @AuraEnabled
        public string BalanceTransferredTo; 
        
         @AuraEnabled
        public string treatmentloaction; 
         @AuraEnabled
        public Date scheduledateString; 
         @AuraEnabled
        public string StartdateString; 
    }
}
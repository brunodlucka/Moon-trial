public class WebHookCobrancaRejeitadaUseCase implements IWebHookActionUseCase {
    OpportunityRepository opportunityRepo;

    public WebHookCobrancaRejeitadaUseCase() {
        this.opportunityRepo = new OpportunityRepository();
    }

    public void execute(WebHookData webHookdata) {
        Data data = (Data)JSON.deserialize(webHookData.event.data, Data.class);
        factory(data).execute(webhookData);
    }

    public IWebHookActionUseCase factory(Data data) {
        Opportunity opportunity = this.opportunityRepo.obterPor(data.charge.bill.id, data.charge.bill.code);
        
        if(opportunity != null && opportunity.StageName == OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS){
            return new WebHookFaturaVerificacaoRejeitadaUseCase();
        }else {
            return new WebHookCobrancaInadimplenciaUseCase();
        }
    }

    public class Data {
        public Charge charge { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }

    public class Charge {
        public String status { get; set; }
        public Integer attempt_count { get; set; }
        public String amount { get; set; }
        public LastTransaction last_transaction { get; set; }
        public PaymentMethod payment_method { get; set; }
        public Customer customer { get; set; }
        public Bill bill { get; set; }
        public Datetime due_at { get; set; }
    }

    public class LastTransaction {
        public String status { get; set; }
        public String gateway_message { get; set; }
    }

    public class Bill {
        public String id { get; set; }
        public String code { get; set; }
    }

    public class PaymentMethod {
        public String code { get; set; }
        public String name { get; set; }
        public String type { get; set; }
        public String public_name { get; set; }

        public Boolean isDebito() {return VindiUtils.PaymentTypeBankDebit.equalsIgnoreCase(type);}
        public Boolean isCredito() {return VindiUtils.PaymentTypeCreditCard.equalsIgnoreCase(type);}
    }
}
public class WebHookFaturaPagaUseCase implements IWebHookActionUseCase {
    private static final String PAID = 'paid';
    private OpportunityRepository opportunityRepo;
    private OpportunityCallOut oppCallOut;
    private CaseRepository caseRepo;
    private Data data;
    Log log;

    public WebHookFaturaPagaUseCase() {
        this.log = new Log();
        this.oppCallOut = new OpportunityCallOut(this.log);
        this.opportunityRepo = new OpportunityRepository();
        this.caseRepo = new CaseRepository();
    }

    public void execute(WebHookData webhookData) {
        data = (Data)Json.deserialize(webhookData.event.data, Data.class);
        factory()?.execute(data);
    }

    public IWebhookFaturaPaga factory() {
        IWebhookFaturaPaga faturaPagaAction;
        if(data.isPagamentoDeFaturaRecorrente()) {
            faturaPagaAction = new WebhookFaturaPagaRecorrente();
        }
        else if(data.isPagamentoDeTaxaVerificacao()) {
            faturaPagaAction = new WebhookFaturaPagaTaxaVerificacao();
        }
        return faturaPagaAction;
    }

    public class Data {
        public Bill bill;

        public Boolean isPagamentoDeTaxaVerificacao() {
            return !String.isBlank(bill?.id) && !String.isBlank(bill?.code) && String.isBlank(bill?.subscription?.id); // && sub null
        }

        public Boolean isPagamentoDeFaturaRecorrente(){
            return !String.isBlank(bill?.subscription?.id);
        }
    }

    public class Bill {
        public String id { get; set; }
        public String code { get; set; }
        public String status { get; set; }
        public String installments { get; set; }
        public Subscription subscription {get; set;}
    }

    public class Subscription {
        public String id { get; set; }
        public String code { get; set; }
    }
}
/**
 * @Author: John Lima
 * @Descrição: Webhook que registra a execução do envio da cobrança ao banco.
 * @Data: 09/11/21
 */

public class WebHookFaturaEmitidaUseCase implements IWebHookActionUseCase {
    private OpportunityRepository opportunityRepo;
    Log log;

    public WebHookFaturaEmitidaUseCase() {
        this.opportunityRepo = new OpportunityRepository();
        this.log = new Log();
    }

    public void execute(WebHookData webhookData) {
        Data data = (Data)Json.deserialize(webhookData.event.data, Data.class);
        if(data.NaoRetornouInformacoesParaRecuperacaoDaOportunidade()) {
            this.log.add(LogTipo.WEBHOOK_FATURA_EMITIDA, JSON.serialize(data), null, '***');
            this.log.salvar();
            return;
        }

        Opportunity opportunity = this.opportunityRepo.obterPor(data.bill.id, data.bill.code);
        this.log.add(LogTipo.WEBHOOK_FATURA_EMITIDA, JSON.serialize(data), opportunity?.SBQQ__PrimaryQuote__c, '');
        this.log.salvar();
    }

    public class Data {
        public Bill bill;

        public Boolean NaoRetornouInformacoesParaRecuperacaoDaOportunidade() {
            return String.isBlank(bill?.id) || String.isBlank(bill?.code);
        }
    }

    public class Bill {
        public String id { get; set; }
        public String code { get; set; }
        public String status { get; set; }
        public List<BillItem> bill_items { get; set; }
    }

    public class BillItem {
        public Discount discount { get; set; }
        public Product product { get; set; }
        public String description { get; set; }
        public String pricing_range_id { get; set; }
        public String quantity { get; set; }
        public String amount { get; set; }
    }

    public class Product {
        public String name { get; set; }
        public String id { get; set; }
    }

    public class Discount {
        public String amount { get; set; }
    }
}
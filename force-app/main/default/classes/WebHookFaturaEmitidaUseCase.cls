/**
 * UseCase utilizada pelo WebHook da Vindi de Fatura Emitida (bill_created).
 * Essa UseCase tem a finalidade de incrementar os ciclos utilizados do item de manutenção de desconto.
 * Autor: Junior Zandrowski
 * Data: 23/12/2024
 */

public class WebHookFaturaEmitidaUseCase implements IWebHookActionUseCase {

    AccountRepository accountRepo;
    Log log;
    ItemDeManutencaoRepository itemManutencaoRepo;

    public WebHookFaturaEmitidaUseCase() {
        this.log = new Log();
        this.accountRepo = new AccountRepository();
        this.itemManutencaoRepo = new ItemDeManutencaoRepository();
    }

    public void execute(WebHookData webhookData) {
        Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
        Account conta = this.accountRepo.obterPorIdVindi(data.bill.customer.id);
        Map<String,Decimal> idDescontoMap = new  Map<String,Decimal>();
        String mensagemRetorno;

        try {

            for(BillItem item : data.bill.bill_items){
                if(item.discount != null){
                    idDescontoMap.put(String.valueOf(item.discount.id), Decimal.valueOf(item.amount));
                }
            }

            if(!idDescontoMap.isEmpty()){
                atualizarItemDeManutencaoDesconto(idDescontoMap);
                mensagemRetorno = 'Encaminhado para atualização de itens de manutenção.';
            }else {
                mensagemRetorno = 'Sem descontos para atualizar itens de manutenção.';
            }

            this.log.add(LogTipo.WEBHOOK_FATURA_EMITIDA, webhookData.event.data, mensagemRetorno);
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaEmitidaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
            this.log.salvar();
        }
    }

    private void atualizarItemDeManutencaoDesconto(Map<String,Decimal> idDescontoMap){
        List<Item_de_manutencao__c> itensDeManutencao = itemManutencaoRepo.obterItensDeManutencaoPorIdVindi(idDescontoMap.keySet());
        Map<Id,SBQQ__Subscription__c> assinaturasParaAtualizarMap = new Map<Id,SBQQ__Subscription__c>();
        List<SBQQ__Subscription__c> assinaturasParaAtualizar = new List<SBQQ__Subscription__c>();

        for(Item_de_manutencao__c item : itensDeManutencao){
            
            Decimal valorDesconto = (idDescontoMap.get(item.IdVindi__c) * -1);
            item.CiclosUtilizados__c = (item.CiclosUtilizados__c ?? 0) + 1;
            item.ValorUtilizado__c = (item.ValorUtilizado__c ?? 0) + valorDesconto;

            if(assinaturasParaAtualizarMap.containsKey(item.Assinatura__c)){
                assinaturasParaAtualizarMap.get(item.Assinatura__c).SBQQ__AdditionalDiscountAmount__c += valorDesconto;
            }else {
                SBQQ__Subscription__c assinaturaParaAtualizar = new SBQQ__Subscription__c();
                assinaturaParaAtualizar.Id = item.Assinatura__c;
                assinaturaParaAtualizar.SBQQ__AdditionalDiscountAmount__c = (item.Assinatura__r.SBQQ__AdditionalDiscountAmount__c ?? 0) + valorDesconto;
                assinaturasParaAtualizarMap.put(item.Assinatura__c, assinaturaParaAtualizar);
            }
        }

        if(itensDeManutencao.size() > 0) itemManutencaoRepo.atualizar(itensDeManutencao);
        if(!assinaturasParaAtualizarMap.isEmpty()){
            assinaturasParaAtualizar.addAll(assinaturasParaAtualizarMap.values());
            update assinaturasParaAtualizar;
        }

    }

    public class Data {
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
        public Customer customer { get; set; }
        public List<BillItem> bill_items { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }

    public class BillItem{
        public String id { get; set; }
        public Discount discount { get; set; }
        public String amount { get; set; }
    }
    
    public class Discount {
        public String id { get; set; }
        public String discount_type { get; set; }
        public string amount { get; set; }
    }

}
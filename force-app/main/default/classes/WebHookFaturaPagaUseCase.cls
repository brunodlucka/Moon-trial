/**
 * UseCase utilizada pelo WebHook da Vindi de Fatura Paga (bill_paid).
 * Essa UseCase tem a finalidade de chamar uma API para ganhar a oportunidade de Adesão/Reativação quando o ciclo for = 1.
 * Também é verificado se possui algum caso de inadimplencia com esse Id de fatura para ser finalizado.
 * Autor: Leonardo Barão
 * Data: 10/04/2024
 */
public class WebHookFaturaPagaUseCase implements IWebHookActionUseCase {
    AccountRepository accountRepo;
    OpportunityRepository opportunityRepo;
    CaseRepository caseRepo;
    GanharOportunidadeCallOut ganharOpCallout;
    Log log;
    ItemDeManutencaoRepository itemManutencaoRepo;

    public WebHookFaturaPagaUseCase() {
        this.log = new Log();
        this.ganharOpCallout = new GanharOportunidadeCallOut(this.log);
        this.accountRepo = new AccountRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.caseRepo = new CaseRepository();
        this.itemManutencaoRepo = new ItemDeManutencaoRepository();
    }

    public void execute(WebHookData webhookData) {

        Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
        Account conta = this.accountRepo.obterPorIdVindi(data.bill.customer.id);
        List<String> retornoProcessos = new List<String>();

        try {
            CobrancaRejeitadaVindiUseCase cobrancaRejeitadaUseCase = new CobrancaRejeitadaVindiUseCase();
            cobrancaRejeitadaUseCase.buscarRegistrosDeCobrancaParaExcluir(data.bill.id);
            
            if (data?.bill?.period?.cycle == 1) {
                List<Opportunity> opAdesaoOuReativacao = this.opportunityRepo.buscarOportunidadeParaGanhar(data.bill.subscription.id, data.bill.customer.id);
                if (!opAdesaoOuReativacao.isEmpty()) {

                    String periodo = JSON.serialize(data.bill.period);
                    System.debug('WebHookFaturaPagaUseCase | data.bill.period >>> ' + data.bill.period);
                    System.debug('WebHookFaturaPagaUseCase | periodo >>> ' + periodo);

                    Boolean sucessoGanharOp = this.ganharOpCallout.ganharOportunidade(opAdesaoOuReativacao[0].Id, periodo);
                    if (sucessoGanharOp) {
                        retornoProcessos.add('Oportunidade ganha com sucesso.');
                    } else {
                        retornoProcessos.add('Não foi possível ganhar a oportunidade.');
                    }
                } else {
                    retornoProcessos.add('Não foi encontrada nenhuma oportunidade para ganhar.');
                }
            }

            if(conta != null){
                AgregarInformacoesDeCobrancaUseCase agregadorDeCobrancas = new AgregarInformacoesDeCobrancaUseCase(webhookData.event.data, conta.Id);

                if (agregadorDeCobrancas.possuiCasoDeCobrancaAberto && agregadorDeCobrancas.faturaJaAgregada) {
                    agregadorDeCobrancas.deduzirInformacoesDeCobranca();

                    retornoProcessos.add('Fatura deduzida do caso de inadimplência.');
                    this.log.setCasoId(agregadorDeCobrancas.casoAbertoDeCobranca.Id);
                }
            }

            Map<String,Decimal> idValorMap = new  Map<String,Decimal>();

            for(BillItem item : data.bill.bill_items){
                if(item.product_item != null){
                    idValorMap.put(String.valueOf(item.product_item.Id), Decimal.valueOf(item.amount));
                }
                
            }

            if(!idValorMap.isEmpty()){
                atualizarItensDeManutencao(idValorMap);
                retornoProcessos.add('Encaminhado para atualização de itens de manutenção.');
            }


            this.log.add(LogTipo.WEBHOOK_FATURA_PAGA, webhookData.event.data, String.join(retornoProcessos, ' '));
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaPagaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
            this.log.salvar();
        }
    }

    private void atualizarItensDeManutencao(Map<String,Decimal> idValorMap){
        List<Id> tiposDeRegistro = new List<Id>{ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA, ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO};
        List<Item_de_manutencao__c> itensDeManutencao = itemManutencaoRepo.obterItensDeManutencaoPorTiposDeRegistro(tiposDeRegistro,idValorMap.keySet());

        for(Item_de_manutencao__c item : itensDeManutencao){
            item.CiclosUtilizados__c = (item.CiclosUtilizados__c ?? 0) + 1;
            item.ValorUtilizado__c = (item.ValorUtilizado__c ?? 0) + idValorMap.get(item.IdVindi__c);
        }

        if(itensDeManutencao.size() > 0) itemManutencaoRepo.atualizar(itensDeManutencao);

    }

    public class Data {
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
        public Subscription subscription { get; set; }
        public Period period { get; set; }
        public Customer customer { get; set; }
        public List<BillItem> bill_items { get; set; }
    }

    public class BillItem{
        public String id { get; set; }
        public String amount { get; set; }
        public ProductItem product_item { get; set;}
    }

    public class ProductItem{
        public String id { get; set; }
    }

    public class Period {
        public Integer cycle { get; set; }
        public String start_at { get; set; }
    }

    public class Subscription {
        public String id { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }
}
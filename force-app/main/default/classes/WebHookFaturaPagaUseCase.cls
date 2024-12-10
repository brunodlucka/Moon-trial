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
        Map<String,Decimal> idDescontoMap = new  Map<String,Decimal>();

        try {
            CobrancaRejeitadaVindiUseCase cobrancaRejeitadaUseCase = new CobrancaRejeitadaVindiUseCase();
            cobrancaRejeitadaUseCase.buscarRegistrosDeCobrancaParaExcluir(data.bill.id);
            
            if (data.bill.period.cycle == 1) {
                List<Opportunity> opAdesaoOuReativacao = this.opportunityRepo.buscarOportunidadeParaGanhar(data.bill.subscription.id, data.bill.customer.id);
                if (!opAdesaoOuReativacao.isEmpty()) {
                    Boolean sucessoGanharOp = this.ganharOpCallout.ganharOportunidade(opAdesaoOuReativacao[0].Id);
                    if (sucessoGanharOp) {
                        retornoProcessos.add('Oportunidade ganha com sucesso.');
                    } else {
                        retornoProcessos.add('Não foi possível ganhar a oportunidade.');
                    }
                } else {
                    retornoProcessos.add('Não foi encontrada nenhuma oportunidade para ganhar.');
                }
            }

            Case casoAbertoDeInadimplencia = this.caseRepo.obterCasoDeInadimplenciaViaIdFatura(data.bill.id);

            if (casoAbertoDeInadimplencia != null) {
                casoAbertoDeInadimplencia.Status = CasePickListsValues.FINALIZADO;
                casoAbertoDeInadimplencia.Caso_finalizado_pelo_webhook__c = true;
                casoAbertoDeInadimplencia.OwnerId = casoAbertoDeInadimplencia?.OwnerId ?? new UserRepository().obterUsuarioParaFinalizarCaso().Id;
                this.caseRepo.atualizar(casoAbertoDeInadimplencia);

                retornoProcessos.add(String.format('O caso {0} de inadimplência foi finalizado com sucesso.', new List<String> { casoAbertoDeInadimplencia.CaseNumber }));
            } else {
                retornoProcessos.add('Não foi encontrado nenhum caso de inadimplência em aberto para finalização.');
            }

            for(BillItem item : data.bill.bill_items){
                if(item.discount != null){
                    idDescontoMap.put(String.valueOf(item.discount.id), Decimal.valueOf(item.amount));
                }
            }

            if(!idDescontoMap.isEmpty()){
                atualizarItemDeManutencaoDesconto(idDescontoMap);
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

    private void atualizarItemDeManutencaoDesconto(Map<String,Decimal> idDescontoMap){
        List<Item_de_manutencao__c> itensDeManutencao = itemManutencaoRepo.obterItensDeManutencaoPorIdVindi(idDescontoMap.keySet());
        Map<Id,SBQQ__Subscription__c> assinaturasParaAtualizarMap = new Map<Id,SBQQ__Subscription__c>();
        List<SBQQ__Subscription__c> assinatuurasParaAtualizar = new List<SBQQ__Subscription__c>();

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
            assinatuurasParaAtualizar.addAll(assinaturasParaAtualizarMap.values());
            update assinatuurasParaAtualizar;
        }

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

    public class Period {
        public Integer cycle { get; set; }
    }

    public class Subscription {
        public String id { get; set; }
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
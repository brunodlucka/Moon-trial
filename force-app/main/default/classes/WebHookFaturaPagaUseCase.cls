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
    ResgateRepository resgateRepo;
    GanharOportunidadeCallOut ganharOpCallout;
    Log log;

    public WebHookFaturaPagaUseCase() {
        this.log = new Log();
        this.ganharOpCallout = new GanharOportunidadeCallOut(this.log);
        this.accountRepo = new AccountRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.caseRepo = new CaseRepository();
        this.resgateRepo = new ResgateRepository();
    }

    public void execute(WebHookData webhookData) {
        Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
        Account conta = this.accountRepo.obterPorIdVindi(data.bill.customer.id);
        List<String> retornoProcessos = new List<String>();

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

            registrarPagamentoRecebidoComplemento(data);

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

            this.log.add(LogTipo.WEBHOOK_FATURA_PAGA, webhookData.event.data, String.join(retornoProcessos, ' '));
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaPagaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
            this.log.salvar();
        }
    }

    private void registrarPagamentoRecebidoComplemento(Data data) {
        List<ComplementoReservaAsync__e> eventsAsync = new List<ComplementoReservaAsync__e>();
        Product2 produtoComplemento = new ProductRepository().obterPorProductCode('COMPLEMENTO_RESERVA');

        for (BillItem billItem : data.bill.bill_items) {
            if (billItem.product.id == produtoComplemento.IdVindi__c) {
                String idVindiComplemento = billItem.product_item.id;
                List<Resgate__c> resgates = this.resgateRepo.obterResgatePeloIdVindiComplemento(idVindiComplemento);
                if (!resgates.isEmpty()) {
                    ComplementoReservaAsync__e event = new ComplementoReservaAsync__e();
                    event.ResgateId__c = resgates[0].Id;
                    event.ValorPagoComplemento__c = Decimal.valueOf(billItem.amount);
                    eventsAsync.add(event);
                }
            }
        }

        if (!eventsAsync.isEmpty()) { EventBus.publish(eventsAsync); }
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

    public class BillItem {
        public String id { get; set; }
        public String amount { get; set; }
        public Product product { get; set; }
        public ProductItem product_item { get; set; }
    }

    public class Product {
        public String id { get; set; }
        public String name { get; set; }
        public String code { get; set; }
    }

    public class ProductItem {
        public String id { get; set; }
        public Product product { get; set; }
    }
}
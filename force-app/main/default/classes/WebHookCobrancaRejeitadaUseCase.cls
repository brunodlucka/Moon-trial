/**
 * UseCase utilizada pelo WebHook da Vindi de Cobrança rejeitada (charge_rejected).
 * Essa UseCase tem a finalidade pendenciar uma Oportunidade de Adesão/Reativação e também cancelar a assinatura na Vindi.
 * Também é verificado se possui algum caso de inadimplencia com esse Id de fatura em aberto, se não tiver, um caso é criado.
 * Autor: Leonardo Barão
 * Data: 17/04/2024
 */
public class WebHookCobrancaRejeitadaUseCase implements IWebHookActionUseCase {

    public void execute(WebHookData webHookdata) {
        realizarOperacoesCobrancaRejeitadaAsync(webHookdata.event.data);
    }

    @future(callout=true)
    public static void realizarOperacoesCobrancaRejeitadaAsync(String jsonWebHook) {
        new WebHookCobrancaRejeitada(jsonWebHook).executar();
    }

    public class WebHookCobrancaRejeitada {
        String jsonWebHook;
        Log log;
        Data data;
        Account conta;
        List<String> retornoProcessos;

        AccountRepository accountRepo;
        OpportunityRepository opportunityRepo;
        CaseRepository caseRepo;
        AdministracaodeAssuntosRepository admAssuntoRepo;

        public WebHookCobrancaRejeitada(String jsonWebHook) {
            this.jsonWebHook = jsonWebHook;
            this.log = new Log();
            this.retornoProcessos = new List<String>();
            this.accountRepo = new AccountRepository();
            this.opportunityRepo = new OpportunityRepository();
            this.caseRepo = new CaseRepository();
            this.admAssuntoRepo = new AdministracaodeAssuntosRepository();
        }

        public void executar() {
            this.data = (Data) JSON.deserialize(this.jsonWebHook, Data.class);
            this.conta = this.accountRepo.obterPorIdVindi(this.data.charge.customer.id);
            
            if (this.conta != null) {
                try {
                    criarCasoDeInadimplencia();
                    pendenciarOportunidade();
                    this.log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(this.data), String.join(this.retornoProcessos, ' '));
                } catch (Exception ex) {
                    System.debug('Exception WebHookCobrancaRejeitadaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
                    this.log.excecaoSemSalvar(ex);
                } finally {
                    this.log.setContaId(this.conta?.Id);
                    this.log.salvar();
                }
            }
        }

        private void pendenciarOportunidade() {
            List<Opportunity> opAdesaoOuReativacao = this.opportunityRepo.buscarOportunidadeParaPendenciar(this.conta.Id_Vindi__c);
            if (!opAdesaoOuReativacao.isEmpty()) {
                /** Dispara evento de plataforma para pendenciar oportunidade no SF e deletar assinatura na Vindi */
                ReRun_WebHook_Vindi__e event = new ReRun_WebHook_Vindi__e();
                event.Tentativa__c = 1;
                event.TipoWebHook__c = WebHookEventType.CHARGE_REJECTED;
                event.CustomerId__c = this.conta.Id_Vindi__c;
                event.JSONWebHook__c = JSON.serialize(this.data);
                EventBus.publish(event);    
                this.retornoProcessos.add(String.format('Foi criado um evento de plataforma para pendenciar a Oportunidade {0} de {1}.', new List<String> { opAdesaoOuReativacao[0].Name, opAdesaoOuReativacao[0].Tipo_da_Oportunidade__c }));      
            } else {
                this.retornoProcessos.add('Não possui oportunidade de Adesão/Reativação para pendenciar.');
            }
        }
    
        private void criarCasoDeInadimplencia() {

            AgregarInformacoesDeCobrancaUseCase agregadorDeCobrancas = new AgregarInformacoesDeCobrancaUseCase(jsonWebHook, conta.Id);
            CobrancaRejeitadaVindiUseCase cobrancaRejeitadaVindiUseCase = new CobrancaRejeitadaVindiUseCase();

            if (agregadorDeCobrancas.possuiCasoDeCobrancaAberto && !agregadorDeCobrancas.faturaJaAgregada) {
                agregadorDeCobrancas.agregarInformacoesDeCobranca();
                this.retornoProcessos.add('Dados da cobrança foram agregados ao caso existente.');
            }
    
            else if (atingiuLimiteCobranca() && !agregadorDeCobrancas.possuiCasoDeCobrancaAberto && !cobrancaRejeitadaVindiUseCase.possuiRegistroCobrancaRejeitadaVindi(this.data.charge.bill.id)) {

                CobrancaRejeitadaVindi__b cobrancaRejeitadaVindi = new CobrancaRejeitadaVindi__b(); 
                cobrancaRejeitadaVindi.DataParaCriacaoDoCaso__c  = System.today().addDays(15);
                cobrancaRejeitadaVindi.VencimentoDaFatura__c     = this.data.charge.due_at.date();
                cobrancaRejeitadaVindi.MensagemDoGateway__c      = this.data.charge.last_transaction.gateway_message;
                cobrancaRejeitadaVindi.FormaDePagamento__c       = this.data.charge.payment_method.public_name;
                cobrancaRejeitadaVindi.DataDaCobranca__c         = System.today();
                cobrancaRejeitadaVindi.IdVindiFatura__c          = this.data.charge.bill.id;
                cobrancaRejeitadaVindi.ValorDaFatura__c          = Decimal.valueOf(this.data.charge.amount);
                cobrancaRejeitadaVindi.Conta__c                  = this.conta.Id;
                if(!Test.isRunningTest()) Database.insertImmediate(cobrancaRejeitadaVindi);
    
                this.retornoProcessos.add('Um caso de inadimplência será criado em 15 dias para essa fatura!');
            } else {
                this.retornoProcessos.add('Não atendeu os requisitos para criar um caso de inadimplência.');
            }
        }

        // private Boolean possuiRegistroCobrancaRejeitadaVindi(String idVindi){
        //     List<CobrancaRejeitadaVindi__b> cobrancaRegeitadaVindi = [SELECT IdVindiFatura__c FROM CobrancaRejeitadaVindi__b WHERE IdVindiFatura__c = :idVindi];
        //     return (cobrancaRegeitadaVindi.size() > 0);
        // }
    
        private Boolean atingiuLimiteCobranca() {
            WebHookCobrancaRejeitadaUseCase.PaymentMethod paymentMethod = this.data.charge.payment_method;
            Integer tentativas = this.data.charge.attempt_count;
    
            return (paymentMethod.isCredito() && tentativas >= ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookCartaoCredito())
                || (paymentMethod.isDebito() && tentativas >= ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookDebitoConta());
        }
    }

    public class Data {
        public Charge charge { get; set; }
    }

    public class Charge {
        public Integer attempt_count { get; set; }
        public String amount { get; set; }
        public Datetime due_at { get; set; }
        public LastTransaction last_transaction { get; set; }
        public PaymentMethod payment_method { get; set; }
        public Customer customer { get; set; }
        public Bill bill { get; set; }
    }

    public class LastTransaction {
        public String gateway_message { get; set; }
    }

    public class PaymentMethod {
        public String type { get; set; }
        public String public_name { get; set; }

        public Boolean isDebito() {return VindiUtils.PaymentTypeBankDebit.equalsIgnoreCase(type);}
        public Boolean isCredito() {return VindiUtils.PaymentTypeCreditCard.equalsIgnoreCase(type);}
    }

    public class Customer {
        public String id { get; set; }
    }

    public class Bill {
        public String id { get; set; }
    }
}
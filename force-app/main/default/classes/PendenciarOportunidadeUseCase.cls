/**
 * UseCase utilizada pelo WebHook da Vindi de cobrança rejeitada (charge_rejected).
 * Essa UseCase tem a finalidade pendenciar uma Oportunidade de Adesão/Reativação e também cancelar a assinatura na Vindi.
 * Além de ser utilizada pelo WebHook da Vindi de Cobrança rejeitada, também é utilizada pela trigger do evento de plataforma [ReRun WebHook Vindi].
 * Pelo processo de ReRun, será realizado até 5 tentativa para cancelar a assinatura na Vindi, por conta do retorno do campo Id Assinatura Vindi da conta.
 * Autor: Leonardo Barão
 * Data: 23/04/2024
 */
public class PendenciarOportunidadeUseCase {
    Decimal tentativa;
    String customerVindiId;
    String jsonWebHook;

    public PendenciarOportunidadeUseCase(String customerVindiId, String jsonWebHook, Decimal tentativa) {
        this.customerVindiId = customerVindiId;
        this.jsonWebHook = jsonWebHook;
        this.tentativa = tentativa;
    }

    public void executar() {
        pendenciarOportunidadeAsync(this.customerVindiId, this.jsonWebHook, this.tentativa);
    }

    @future(callout=true)
    public static void pendenciarOportunidadeAsync(String customerVindiId, String jsonWebHook, Decimal tentativa) {
        new PendenciarOportunidade(customerVindiId, jsonWebHook, tentativa).iniciar();
    }

    public class PendenciarOportunidade {
        AccountRepository accountRepo;
        OpportunityRepository opportunityRepo;

        Decimal tentativa;
        String customerVindiId;
        String jsonWebHook;

        Account conta;
        Log log;
        WebHookCobrancaRejeitadaUseCase.Data data;

        public PendenciarOportunidade(String customerVindiId, String jsonWebHook, Decimal tentativa) {
            this.customerVindiId = customerVindiId;
            this.jsonWebHook = jsonWebHook;
            this.tentativa = tentativa;
            this.accountRepo = new AccountRepository();
            this.opportunityRepo = new OpportunityRepository();
            this.log = new Log();
        }

        public void iniciar() {
            if (this.tentativa < 6) {
                this.data = (WebHookCobrancaRejeitadaUseCase.Data) JSON.deserialize(this.jsonWebHook, WebHookCobrancaRejeitadaUseCase.Data.class);
                this.conta = this.accountRepo.obterPorIdVindi(this.customerVindiId);
                
                try {
                    if (!String.isEmpty(this.conta.Id_Assinatura_Vindi__c)) {
                        verificaOportunidadeParaPendenciar();
                    } else {
                        ReRun_WebHook_Vindi__e event = new ReRun_WebHook_Vindi__e();
                        event.TipoWebHook__c = WebHookEventType.CHARGE_REJECTED;
                        event.Tentativa__c = this.tentativa++;
                        event.CustomerId__c = this.conta.Id_Vindi__c;
                        event.JSONWebHook__c = this.jsonWebHook;
                        EventBus.publish(event);

                        this.log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(this.data), 'Retentativa por falta de Id Assinatura Vindi na conta: ' + String.valueOf(this.tentativa));
                    }
                } catch (Exception ex) {
                    this.log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(this.data), 'Retentativa por falha na Vindi: ' + String.valueOf(this.tentativa));
                    this.log.excecaoSemSalvar(ex);
                } finally {
                    this.log.setContaId(this.conta.Id);
                    this.log.salvar();
                }
            }
        }

        private void verificaOportunidadeParaPendenciar() {
            Boolean cancelouAssinaturaVindi = false;
            List<Opportunity> opAdesaoOuReativacao = this.opportunityRepo.buscarOportunidadeParaPendenciar(this.conta.Id_Vindi__c);
            if (!opAdesaoOuReativacao.isEmpty()) {
                Opportunity opRetornada = opAdesaoOuReativacao[0];

                try {
                    cancelouAssinaturaVindi = deletarAssinaturaVindi(this.conta.Id_Assinatura_Vindi__c);
                } catch (Exception ex) {
                    ReRun_WebHook_Vindi__e event = new ReRun_WebHook_Vindi__e();
                    event.TipoWebHook__c = WebHookEventType.CHARGE_REJECTED;
                    event.Tentativa__c = this.tentativa++;
                    event.CustomerId__c = this.conta.Id_Vindi__c;
                    event.JSONWebHook__c = this.jsonWebHook;
                    EventBus.publish(event);
                    throw ex;
                }
                
                if (cancelouAssinaturaVindi) {
                    pendenciarOportunidade(opRetornada);
                    this.log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(this.data), String.format('A oportunidade {0} de {1} foi pendenciada com sucesso.', new List<String> { opRetornada.Name, opRetornada.Tipo_da_Oportunidade__c }));
                }
            }
        }
    
        private Boolean deletarAssinaturaVindi(String subscriptionVindiId) {
            String comentariosVindi = EncodingUtil.urlEncode('Assinatura cancelada automaticamente devido ao não-pagamento da primeira parcela', 'UTF-8');
            AssinaturaVindiCallout.SubscriptionResponse deletarAssinaturaVindiResponse = new AssinaturaVindiCallout(this.log, comentariosVindi).deletarAssinatura(subscriptionVindiId);
            return !deletarAssinaturaVindiResponse.falhaNaChamada();
        }
    
        private void pendenciarOportunidade(Opportunity op) {
            op.StageName = OpportunityPickListsValues.PENDENTE;
            op.Tipo_de_Pendencia__c = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
            op.Retorno_Vindi__c = this.data.charge.last_transaction.gateway_message;
            op.Bypass_Validacao__c = true;
            this.opportunityRepo.atualizar(op);
    
            this.opportunityRepo.atualizar(new Opportunity(Id = op.Id, Bypass_Validacao__c = false));
    
            Account acc = new Account(Id = op.AccountId, Id_Assinatura_Vindi__c = null);
            this.accountRepo.atualizar(acc);
        }
    }
}
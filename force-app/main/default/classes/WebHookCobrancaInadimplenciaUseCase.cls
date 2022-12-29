/**
 * @Author: Gabriel Oliveira
 * @Descrição: WebHook de Cobrança de Inadimplencia.
 * @Data: 09/11/2021
 */

public class WebHookCobrancaInadimplenciaUseCase implements IWebHookActionUseCase {

    public static final String PENDENTE = 'pending';
    public static final String REJEITADA = 'rejected';

    Log log;
    AccountRepository accountRepo;
    ContactRepository contactRepo;
    CaseRepository caseRepo;
    ProtocoloRepository protocoloRepo;
    AdministracaodeAssuntosRepository admAssuntosRepo;

    public WebHookCobrancaInadimplenciaUseCase() {
        this.log = new Log();
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
        this.caseRepo = new CaseRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.admAssuntosRepo = new AdministracaodeAssuntosRepository();
    }

    public void execute(WebHookData webHookdata) {
        WebHookCobrancaRejeitadaUseCase.Data data = (WebHookCobrancaRejeitadaUseCase.Data)JSON.deserialize(WebHookData.event.data, WebHookCobrancaRejeitadaUseCase.Data.class);

        if (data.charge.status != PENDENTE || data.charge.last_transaction.status != REJEITADA) {
            gravarLog(data, null);
            return; 
        }

        Account conta = accountRepo.obterPorIdVindi(data.charge.customer.id);

        if(conta == null) {
            gravarLog(data, null);
            return; 
        }

        if (conta.Id_Assinatura_Vindi__c == null) { 
            gravarLog(data, conta);
            return; 
        }

        Administracao_de_Assuntos__c assunto = admAssuntosRepo.obterPor(WebHookEventType.CHARGE_REJECTED);

        Case casoAbertoPorFatura = caseRepo.obterCasoAbertoPor(data.charge.bill.id);

        if (casoAbertoPorFatura != null) {
            gravarLog(data, conta);
            return; 
        }

        Contact contato = contactRepo.obterContatoPrincipalDa(conta);

        if (atingiuLimiteCobranca(data)) {
            criarCaso(conta, contato, data, assunto);
        }

        gravarLog(data, conta);
    }

    private Boolean atingiuLimiteCobranca (WebHookCobrancaRejeitadaUseCase.Data data) {
        WebHookCobrancaRejeitadaUseCase.PaymentMethod paymentMethod = data.charge.payment_method;
        Integer tentativas = data.charge.attempt_count;

        return (paymentMethod.isCredito() && tentativas == ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookCartaoCredito())
            || (paymentMethod.isDebito() && tentativas == ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookDebitoConta());
    }

    private Case criarCaso(Account conta, Contact contato, WebHookCobrancaRejeitadaUseCase.Data data, Administracao_de_Assuntos__c assunto) {

        // procura algum caso aberto de cobranca manual para fazer correlacao pelo mesmo protocolo
        Case casoAberto = this.caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(conta.Id);
        List<QueueSobject> filaCobranca = [SELECT QueueId, Queue.Name, SobjectType FROM QueueSobject WHERE Queue.Name = 'Fila Cobrança' AND SobjectType = 'Case'];

        Case c = new Case();
        c.Status = CasePickListsValues.NOVO;
        c.Origin = CasePickListsValues.AUTOMATICO;
        c.Tipo_de_atendimento__c = CasePickListsValues.ATIVO;
        c.Categoria__c = CasePickListsValues.AUTOMATICO;
        c.Assunto__c = assunto.Id;
        c.AccountId = conta.Id;
        c.ContactId = contato.Id;
        c.Id_Fatura_Vindi__c = data.charge.bill.id;
        String valor = data.charge.amount;
        Decimal strToDec = decimal.valueOf(valor);
        c.Valor_da_Fatura__c = strToDec;
        Datetime dataVencimento = data.charge.due_at;
        c.Vencimento_da_fatura__c = date.newinstance(dataVencimento.year(), dataVencimento.month(), dataVencimento.day());
        c.Forma_de_pagamento__c = data.charge.payment_method.public_name;
        c.Description = data.charge.last_transaction.gateway_message;

        if (casoAberto != null) {
            c.OwnerId = casoAberto.OwnerId;
            c.Protocolo__c = casoAberto.Protocolo__c;
        } else {
            Protocolo__c p = new Protocolo__c();
            p.Conta__c = conta.Id;
            protocoloRepo.cadastrar(p);
            c.Protocolo__c = p.Id;
            c.OwnerId = filaCobranca[0].QueueId;
        }

        c.EntitlementId = assunto.Direito__c;
        c.Comments = JSON.serialize(data);
        c.RecordTypeId = ConfiguracaoEmpresaUtils.COBRANCA_RT;
        caseRepo.cadastrar(c);
        return c;
    }

    private void gravarLog(WebHookCobrancaRejeitadaUseCase.Data data, Account conta) {
        if(conta == null){
            log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(data), '');
        } else {
            log.add(conta, LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(data), '');
        }
        log.salvar();
    }
}
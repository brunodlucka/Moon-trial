/**
 * UseCase utilizada para interceptar requisições de cobrança cancelada da Vindi pelo Webhook.
 * Um caso de cobrança cancelada é criado se não existir caso de cobrança manual em aberto da fatura recebida.
 * Autor: Leonardo Barão
 * Data: 09/10/2023
 */
public class WebHookCobrancaCanceladaUseCase implements IWebHookActionUseCase {
    Log log;
    
    AccountRepository accountRepo;
    AdministracaodeAssuntosRepository admAssuntoRepo;
    ProtocoloRepository protoRepo;
    CaseRepository caseRepo;
    FilaRepository filaRepo;

<<<<<<< HEAD
=======
    Id idCasoVinculado;

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public WebHookCobrancaCanceladaUseCase() {
        this.log = new Log();
        this.accountRepo = new AccountRepository();
        this.admAssuntoRepo = new AdministracaodeAssuntosRepository();
        this.protoRepo = new ProtocoloRepository();
        this.caseRepo = new CaseRepository();
        this.filaRepo = new FilaRepository();
    }

    public void execute(WebHookData webHookdata) {
        Data data = (Data) JSON.deserialize(webHookData.event.data, Data.class);
        Account conta = obterContaComContatoPrincipal(data?.charge?.customer?.id);

        this.log.add(LogTipo.WEBHOOK_COBRANCA_CANCELADA, JSON.serialize(data), '');
        
        try {
            if (conta == null) { 
<<<<<<< HEAD
                throw new GenericException(String.format('Não foi possível identificar uma conta referente à fatura de id [{0}].', 
                                                            new List<String> { data?.charge?.customer?.id }));
            }
=======
                throw new GenericException(String.format('Não foi possível criar o caso de cobrança cancelada, pois a conta com Id Vindi [{0}] não foi encontrada.', 
                                                            new List<String> { data?.charge?.customer?.id }));
            }

            if (podeGerarCasoDeCobrancaCancelada(data)) {

                AgregarInformacoesDeCobrancaUseCase agregadorDeCobrancas = new AgregarInformacoesDeCobrancaUseCase(webHookdata.event.data, conta);

                if (agregadorDeCobrancas.possuiCasoDeCobrancaAberto && !agregadorDeCobrancas.faturaJaAgregada) {
                    agregadorDeCobrancas.agregarInformacoesDeCobranca();
                } else {
                    criarCasoDeCobrancaCancelada(data, conta);
                }
            }
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
<<<<<<< HEAD
=======
            this.log.setCasoId(this.idCasoVinculado);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            this.log.salvar();
        }
    }

<<<<<<< HEAD
=======
    private Boolean podeGerarCasoDeCobrancaCancelada(Data data) {
        return data?.charge?.payment_method?.public_name == 'Débito em conta' && Decimal.valueOf(data?.charge?.amount) > 1;
    }

    private void criarCasoDeCobrancaCancelada(Data data, Account conta) {
        Case casoCobrancaCancelada = new Case();
        casoCobrancaCancelada.Id_Fatura_Vindi__c = data?.charge?.bill?.id;
        casoCobrancaCancelada.Vencimento_da_fatura__c = data?.charge?.due_at?.date();
        casoCobrancaCancelada.Forma_de_pagamento__c = data?.charge?.payment_method?.public_name;
        casoCobrancaCancelada.Valor_da_Fatura__c = Decimal.valueOf(data?.charge?.amount);
        casoCobrancaCancelada.Description = 'Cobrança cancelada';
        casoCobrancaCancelada.AccountId = conta?.Id;
        casoCobrancaCancelada.ContactId = conta?.Contacts?.Id;
        casoCobrancaCancelada.Origin = 'Automático';
        casoCobrancaCancelada.Tipo_de_atendimento__c = 'Ativo';
        casoCobrancaCancelada.Assunto__c = obterIdAdministracaoDeAssuntoCobrancaManual();
        casoCobrancaCancelada.Protocolo__c = obterProtocoloId(conta);
        casoCobrancaCancelada.OwnerId = obterOwnerId(conta?.Id);
        casoCobrancaCancelada.QuantidadeDeFaturas__c  = 1;
        casoCobrancaCancelada.ValorTotalEmAtraso__c   = casoCobrancaCancelada.Valor_da_Fatura__c;
        casoCobrancaCancelada.VencimentoDaFaturaMaisAntiga__c = casoCobrancaCancelada.Vencimento_da_fatura__c;
        casoCobrancaCancelada.Ids_Faturas_Inadimplentes_Vindi__c = casoCobrancaCancelada.Id_Fatura_Vindi__c + '#' + String.valueOf(casoCobrancaCancelada.Vencimento_da_fatura__c).removeEnd(' 00:00:00') + ',';
        this.caseRepo.cadastrar(casoCobrancaCancelada);
        this.idCasoVinculado = casoCobrancaCancelada.Id;
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    private Account obterContaComContatoPrincipal(String idVindi) {
        return this.accountRepo.obterPorIdVindi(idVindi);
    }

<<<<<<< HEAD
=======
    private Id obterIdAdministracaoDeAssuntoCobrancaManual() {
        return this.admAssuntoRepo.obterPorIdExterno('AS-0083')?.Id;
    }

    private Case obterCasoDeCobrancaManualEmAbertoDaConta(Id idConta) {
        return this.caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(idConta);
    }

    private Id obterOwnerId(Id idConta) {
        Case casoEmAberto = obterCasoDeCobrancaManualEmAbertoDaConta(idConta);
        if (casoEmAberto != null && casoEmAberto.OwnerId != null) { return casoEmAberto.OwnerId; }
        return this.filaRepo.obterFila('Fila Cobrança')?.QueueId;
    }

    private Id obterProtocoloId(Account conta) {
        Case casoEmAberto = obterCasoDeCobrancaManualEmAbertoDaConta(conta.Id);
        if (casoEmAberto != null && casoEmAberto.Protocolo__c != null) { return casoEmAberto.Protocolo__c; }
        return criarProtocolo(conta);
    }

    private Id criarProtocolo(Account conta) {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta?.Id;
        protocolo.Contato__c = conta?.Contacts?.Id;
        protocolo.Origem__c = 'Automação';
        this.protoRepo.cadastrar(protocolo);
        
        return protocolo.Id;
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public class Data {
        public Charge charge { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }

    public class Charge {
        public String amount { get; set; }
        public PaymentMethod payment_method { get; set; }
        public Customer customer { get; set; }
        public Bill bill { get; set; }
        public Datetime due_at { get; set; }
    }

    public class Bill {
        public String id { get; set; }
    }

    public class PaymentMethod {
        public String public_name { get; set; }
    }
}
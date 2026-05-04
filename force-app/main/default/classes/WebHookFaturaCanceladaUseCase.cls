/**
 * UseCase utilizada pelo WebHook da Vindi de Fatura Cancelada (bill_canceled).
 * Essa UseCase tem a finalidade de finalizar o caso de cobrança que possui o Id de fatura recebido.
 * Autor: Leonardo Barão
 * Data: 10/04/2024
 */
public class WebHookFaturaCanceladaUseCase implements IWebHookActionUseCase {
    private CaseRepository caseRepo;
<<<<<<< HEAD
    private AccountRepository accountRepo;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    Log log;

    public WebHookFaturaCanceladaUseCase() {
        this.caseRepo = new CaseRepository();
<<<<<<< HEAD
        this.accountRepo = new AccountRepository();
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        this.log = new Log();
    }

    public void execute(WebHookData webhookData) {
<<<<<<< HEAD
        Account conta;
        Case caso;

        try {
            Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
            conta = this.accountRepo.obterPorIdVindi(data.bill.customer.id);
            List<String> retornoProcessos = new List<String>();

            CobrancaRejeitadaVindiUseCase cobrancaRejeitadaUseCase = new CobrancaRejeitadaVindiUseCase();

            if (cobrancaRejeitadaUseCase.possuiRegistroCobrancaRejeitadaVindi(data.bill.id)) {
                retornoProcessos.add('Cliente possuía uma cobrança que geraria caso em até 15 dias. O registro foi removido com sucesso.');
                cobrancaRejeitadaUseCase.buscarRegistrosDeCobrancaParaExcluir(data.bill.id);
            }

            if(conta != null) {

                AgregarInformacoesDeCobrancaUseCase agregadorDeCobrancas = new AgregarInformacoesDeCobrancaUseCase(
                    webhookData.event.data, 
                    conta.Id
                );

                if (agregadorDeCobrancas.possuiCasoDeCobrancaAberto) {

                    if (agregadorDeCobrancas.faturaJaAgregada) {
                        agregadorDeCobrancas.cancelarInformacoesDeCobranca();
                        retornoProcessos.add('A fatura cancelada foi deduzida do caso de cobrança com sucesso.');
                        caso = agregadorDeCobrancas.casoAbertoDeCobranca;
                    } else {
                        retornoProcessos.add('A fatura cancelada não fazia parte de um caso de cobrança existente.');
                    }

                    
                } else {
                    retornoProcessos.add('Não há caso de cobrança aberto para o cliente.');
                }
            }
            this.log.add(LogTipo.WEBHOOK_FATURA_CANCELADA, webhookData.event.data, String.join(retornoProcessos, ' '));
=======
        Case casoAberto;

        try {
            Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
            casoAberto = this.caseRepo.obterCasoDeCobrancaManualViaIdFatura(data.bill.id);

            CobrancaRejeitadaVindiUseCase cobrancaRejeitadaUseCase = new CobrancaRejeitadaVindiUseCase();
            cobrancaRejeitadaUseCase.buscarRegistrosDeCobrancaParaExcluir(data.bill.id);

            if (casoAberto == null) { 
                throw new GenericException(String.format('Não foi encontrado nenhum caso aberto de cobrança manual com o Id de fatura {0}', 
                                                        new List<String> { data.bill.id })); 
            }

            casoAberto.Status = CasePickListsValues.FINALIZADO;
            casoAberto.Caso_finalizado_pelo_webhook__c = true;
            casoAberto.OwnerId = casoAberto?.OwnerId ?? new UserRepository().obterUsuarioParaFinalizarCaso().Id;
            casoAberto.Motivo_da_finalizacao__c = CasePickListsValues.MOTIVO_FINALIZACAO_FATURA_CANCELADA;
            this.caseRepo.atualizar(casoAberto);

            this.log.add(LogTipo.WEBHOOK_FATURA_CANCELADA, webhookData.event.data, 'O caso foi finalizado com sucesso');
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaCanceladaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
<<<<<<< HEAD
            this.log.setContaId(conta?.Id);
            this.log.setCasoId(caso?.Id);
=======
            this.log.setCasoId(casoAberto?.Id);
            this.log.setContaId(casoAberto?.AccountId);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            this.log.salvar();
        }
    }

    public class Data {
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
<<<<<<< HEAD
        public Customer customer { get; set; }
    }

    public class Customer {
        public String id { get; set; }
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}
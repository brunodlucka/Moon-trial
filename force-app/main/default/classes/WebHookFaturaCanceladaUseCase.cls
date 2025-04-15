/**
 * UseCase utilizada pelo WebHook da Vindi de Fatura Cancelada (bill_canceled).
 * Essa UseCase tem a finalidade de finalizar o caso de cobrança que possui o Id de fatura recebido.
 * Autor: Leonardo Barão
 * Data: 10/04/2024
 */
public class WebHookFaturaCanceladaUseCase implements IWebHookActionUseCase {
    private CaseRepository caseRepo;
    private AccountRepository accountRepo;
    Log log;

    public WebHookFaturaCanceladaUseCase() {
        this.caseRepo = new CaseRepository();
        this.accountRepo = new AccountRepository();
        this.log = new Log();
    }

    public void execute(WebHookData webhookData) {
        System.debug('Webhook Data::: ' + webhookData);
        Account conta;

        try {
            Data data = (Data) Json.deserialize(webhookData.event.data, Data.class);
            System.debug('DATA::: ' + data);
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
                    } else {
                        retornoProcessos.add('A fatura cancelada não fazia parte de um caso de cobrança existente.');
                    }

                    this.log.setCasoId(agregadorDeCobrancas.casoAbertoDeCobranca.Id);
                } else {
                    retornoProcessos.add('Não há caso de cobrança aberto para o cliente.');
                }
            }
            this.log.add(LogTipo.WEBHOOK_FATURA_CANCELADA, webhookData.event.data, String.join(retornoProcessos, ' '));
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaCanceladaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
            this.log.salvar();
        }
    }

    public class Data {
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
        public Customer customer { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }
}
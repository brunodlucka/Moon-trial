/**
 * UseCase utilizada pelo WebHook da Vindi de Fatura Cancelada (bill_canceled).
 * Essa UseCase tem a finalidade de finalizar o caso de cobrança que possui o Id de fatura recebido.
 * Autor: Leonardo Barão
 * Data: 10/04/2024
 */
public class WebHookFaturaCanceladaUseCase implements IWebHookActionUseCase {
    private CaseRepository caseRepo;
    Log log;

    public WebHookFaturaCanceladaUseCase() {
        this.caseRepo = new CaseRepository();
        this.log = new Log();
    }

    public void execute(WebHookData webhookData) {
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
        } catch (Exception ex) {
            System.debug('Exception WebHookFaturaCanceladaUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setCasoId(casoAberto?.Id);
            this.log.setContaId(casoAberto?.AccountId);
            this.log.salvar();
        }
    }

    public class Data {
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
    }
}
public without sharing class CancelarReservaOmnibeesController {

    private static final String MSG_ERRO = 'Ocorreu um erro inesperado. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    @AuraEnabled
    public static SaidaDTO verificarTipoDeCancelamento(Id resgateId) {
        SaidaDTO saida = new SaidaDTO();
        try {
            ResgateWrapper resgateEncapsulado = new ResgateWrapper(new ResgateRepository().obterPorId(resgateId));

            if(dataAtualMaiorOuIgualDataDeCheckInEStatusDiferenteDeConfirmado(resgateEncapsulado)) {
                saida.cancelamentoBloqueado = true;
                return saida;
            }

            if(dataAtualMaiorQueDataDeCancelamentoGratis(resgateEncapsulado)) {
                saida.cancelamentoComMulta = true;
                return saida;
            }

            saida.cancelamentoComMulta = false;

        } catch (Exception ex) {
            new Log().excecao(ex);
            saida.definirErro();
        }

        return saida;
    }

    private static Boolean dataAtualMaiorOuIgualDataDeCheckInEStatusDiferenteDeConfirmado(ResgateWrapper resgateEncapsulado) {
        return (Date.today() >= resgateEncapsulado.obterDataHoraDeCheckIn().date()) && resgateEncapsulado.obterStatusDaReserva() != ItemDeResgatePickListsValues.STATUS_CONFIRMADO; 
    }

    private static Boolean dataAtualMaiorQueDataDeCancelamentoGratis(ResgateWrapper resgateEncapsulado) {
        return Date.today() > resgateEncapsulado.obterDataDeCancelamentoGratis();
    }

    @AuraEnabled
    public static SaidaDTO executar(Id resgateId, Boolean semMulta, Decimal valorPagoComplemento) {
        SaidaDTO saida = new SaidaDTO();
        try {
            Log log = new Log();
            CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
                log,
                new ObterReservaOmnibeesCallout(log), 
                new CancelarReservaOmnibeesCallout(log), 
                resgateId,
                semMulta,
                valorPagoComplemento).executar();

            saida.converterDa(resposta);

        } catch (Exception ex) {
            new Log().excecao(ex);

            if (ex.getMessage().contains('Erro no cancelamento do complemento na Vindi')) {
                saida.definirSucesso();
            } else {
                saida.definirErro();
            }
        }

        return saida;
    }

    @AuraEnabled
    public static Integer obterQuantidadeDeDiariasUtilizadas(String idResgate) {
        try {
            List<Asset> ativosDoResgate = new AssetRepository().obterPor(new Resgate__c(Id = idResgate), new List<String> { AssetPickListsValues.RESERVADO });
            return ativosDoResgate.size();
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static RetornoValorPagoDTO obterValorPagoComplemento(String idVindiComplemento, String idAssinaturaVindi, String idConta) {
        Log log = new Log();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(log);
        RetornoValorPagoDTO retorno = new RetornoValorPagoDTO();
        retorno.valorPagoComplemento = 0;
        retorno.dataValidadeCreditoFormatada = Datetime.now().addMonths(12).format('dd/MM/yyyy');

        try {
            String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { idAssinaturaVindi });
            FaturaVindiCallout.BillResponse response = faturaVindiCallout.consultarFaturasVindi(consultaUrl);
            
            for (FaturaVindiCallout.Bill bill : response.bills) {
                for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                    if (billItem.product_item.id == idVindiComplemento) {
                        retorno.valorPagoComplemento += Decimal.valueOf(billItem.amount);
                    }
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        } finally {
            log.setContaId(idConta);
            log.salvar();
        }

        return retorno;
    }

    public class RetornoValorPagoDTO {
        @AuraEnabled public Decimal valorPagoComplemento {get;set;}
        @AuraEnabled public String dataValidadeCreditoFormatada {get;set;}
    }

    public class SaidaDTO {
        @AuraEnabled
        public Boolean cancelouComSucesso;

        @AuraEnabled
        public String descricaoDoErro;

        @AuraEnabled
        public Boolean cancelamentoBloqueado;

        @AuraEnabled
        public Boolean cancelamentoComMulta;

        public void converterDa(CancelarReservaOmnibeesUseCase.Resposta resposta) {
            this.cancelouComSucesso = resposta.cancelouComSucesso;
            this.descricaoDoErro = resposta.descricaoDoErro;
        }

        public void definirErro() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_ERRO;
        }

        public void definirSucesso() {
            this.cancelouComSucesso = true;
        }
    }
}
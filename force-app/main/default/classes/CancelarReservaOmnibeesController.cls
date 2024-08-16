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
    public static SaidaDTO executar(Id resgateId, Boolean semMulta) {
        SaidaDTO saida = new SaidaDTO();
        try {
            Log log = new Log();
            CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
                log,
                new ObterReservaOmnibeesCallout(log), 
                new CancelarReservaOmnibeesCallout(log), 
                resgateId,
                semMulta).executar();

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
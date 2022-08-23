public class CancelarReservaOmnibeesController {

    public static final String MSG_ERRO = 'Ocorreu um erro inesperado. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    @InvocableMethod
    public static List<FlowOutput> executar(List<FlowInput> inputs) {
        FlowOutput output = new FlowOutput();
        Log log = new Log();

        try {
            CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = inputs.get(0).converterPara();

            CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
                new ObterReservaOmnibeesCallout(log), new CancelarReservaOmnibeesCallout(log), parametrosEntrada).executar();

            output.converterDa(resposta);

        } catch (Exception ex) {
            new Log().excecao(ex);
            output.definirErro();
        }

        return new List<FlowOutput> {output};
    }

    public class FlowInput {
        @InvocableVariable (label = 'Número da reserva')
        public String numeroDaReserva;

        @InvocableVariable (label = 'Id do caso de cancelamento de reserva')
        public Id casoCancelamentoId;

        public CancelarReservaOmnibeesUseCase.ParametrosEntrada converterPara() {
            CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
            parametrosEntrada.numeroDaReserva = this.numeroDaReserva;
            parametrosEntrada.casoCancelamentoId = this.casoCancelamentoId;

            return parametrosEntrada;
        }
    }

    public class FlowOutput {

        @InvocableVariable (label = 'Cancelou a reserva com sucesso?')
        public Boolean cancelouComSucesso;

        @InvocableVariable (label = 'Custo do cancelamento')
        public Decimal custoDoCancelamento;

        @InvocableVariable (label = 'Descrição do erro')
        public String descricaoDoErro;

        public void converterDa(CancelarReservaOmnibeesUseCase.Resposta resposta) {
            this.cancelouComSucesso = resposta.cancelouComSucesso;
            this.custoDoCancelamento = resposta.custoDoCancelamento;
            this.descricaoDoErro = resposta.descricaoDoErro;
        }

        public void definirErro() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_ERRO;
        }
    }
}
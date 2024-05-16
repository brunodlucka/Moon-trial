public class CalculadoraAntecipacaoParcelasController {
    @InvocableMethod(label='Calcular antecipação de parcelas' description='Calcular a antecipação de parcelas na Vindi')
    public static List<CalculadoraAntecipacaoDeParcelasOutput> executar(List<CalculadoraAntecipacaoDeParcelasInput> entradas) {
        Log log = new Log();
        CalculadoraAntecipacaoDeParcelasOutput saidaDaController = new CalculadoraAntecipacaoDeParcelasOutput();
        CalculadoraAntecipacaoDeParcelasInput entrada = entradas.get(0);

        try {
            CalculadoraAntecipacaoDeParcelasUseCase useCase = new CalculadoraAntecipacaoDeParcelasUseCase(log, entrada.idDaConta, entrada.quantidadeDeParcelas);
            CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saidaDaUseCase = useCase.executar();

            saidaDaController.valorTotalDaProximaParcela = saidaDaUsecase.obterValorTotalDaProximaParcela();
            saidaDaController.valorTotalDaAntecipacao = saidaDaUseCase.obterValorTotalDaAntecipacao();                
        } catch (Exception ex) {
            saidaDaController.mensagemDeErro = ex.getMessage();
            log.excecaoSemSalvar(ex);
        } finally {
            log.setContaId(entrada.idDaConta);
            log.salvar();
        }

        return new List<CalculadoraAntecipacaoDeParcelasOutput> { saidaDaController };
    }

    public class CalculadoraAntecipacaoDeParcelasInput {
        @InvocableVariable(label='ID da conta' description='ID da conta para calcular a antecipação de parcelas na Vindi' required=true)
        public Id idDaConta;

        @InvocableVariable(label='Quantidade de parcelas' description='Quantidade de parcelas a serem antecipadas na Vindi' required=true)
        public Integer quantidadeDeParcelas;
    }

    public class CalculadoraAntecipacaoDeParcelasOutput {
        @InvocableVariable(label='Mensagem de erro' description='Mensagem de erro preenchida quando ocorre um erro durante o cálculo da antecipação das parcelas')
        public String mensagemDeErro;

        @InvocableVariable(label='Valor total da próxima mensalidade' description='Valor total que seria cobrado na próxima parcela' required=true)
        public Decimal valorTotalDaProximaParcela;

        @InvocableVariable(label='Valor total da antecipação' description='Valor total que será cobrado na antecipação das parcelas' required=true)
        public Decimal valorTotalDaAntecipacao;
    }
}
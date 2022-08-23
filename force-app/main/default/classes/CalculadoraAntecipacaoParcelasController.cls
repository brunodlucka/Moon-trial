public class CalculadoraAntecipacaoParcelasController {
    @InvocableMethod(label='Calcular antecipação de parcelas' description='Calcular a antecipação de parcelas na Vindi')
    public static List<CalculadoraAntecipacaoDeParcelasOutput> executar (List<CalculadoraAntecipacaoDeParcelasInput> entradas) {
        CalculadoraAntecipacaoDeParcelasUseCase calculadoraAntecipacaoDeParcelasUseCase = new CalculadoraAntecipacaoDeParcelasUseCase(
            new AccountRepository(),
            new ProdutoAssinaturaVindiCallout()
        );

        List<CalculadoraAntecipacaoDeParcelasOutput> saidas = new List<CalculadoraAntecipacaoDeParcelasOutput>();

        for (CalculadoraAntecipacaoDeParcelasInput entrada : entradas) {
            CalculadoraAntecipacaoDeParcelasOutput saidaDaController = new CalculadoraAntecipacaoDeParcelasOutput();

            try {
                CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saidaDaUseCase = calculadoraAntecipacaoDeParcelasUseCase.executar(
                    entrada.idDaConta,
                    entrada.quantidadeDeParcelas
                );

                saidaDaController.definirValorTotalDaProximaParcela(saidaDaUsecase.obterValorTotalDaProximaParcela());
                saidaDaController.definirValorTotalDaAntecipacao(saidaDaUseCase.obterValorTotalDaAntecipacao());                
            } catch (Exception ex) {
                saidaDaController.definirMensagemDeErro(ex.getMessage());
            }

            saidas.add(saidaDaController);
        }

        return saidas;
    }

    public class CalculadoraAntecipacaoDeParcelasInput {
        @InvocableVariable(label='ID da conta' description='ID da conta para calcular a antecipação de parcelas na Vindi' required=true)
        public Id idDaConta;

        @InvocableVariable(label='Quantidade de parcelas' description='Quantidade de parcelas a serem antecipadas na Vindi' required=true)
        public Integer quantidadeDeParcelas;

        public void definirIdDaConta (Id idDaConta) {
            this.idDaConta = idDaConta;
        }

        public void definirQuantidadeDeParcelas (Integer quantidadeDeParcelas) {
            this.quantidadeDeParcelas = quantidadeDeParcelas;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasOutput {
        @InvocableVariable(label='Mensagem de erro' description='Mensagem de erro preenchida quando ocorre um erro durante o cálculo da antecipação das parcelas')
        public String mensagemDeErro;

        @InvocableVariable(label='Valor total da próxima mensalidade' description='Valor total que seria cobrado na próxima parcela' required=true)
        public Decimal valorTotalDaProximaParcela;

        @InvocableVariable(label='Valor total da antecipação' description='Valor total que será cobrado na antecipação das parcelas' required=true)
        public Decimal valorTotalDaAntecipacao;

        private void definirMensagemDeErro (String mensagemDeErro) {
            this.mensagemDeErro = mensagemDeErro;
        }

        private void definirValorTotalDaProximaParcela (Decimal valorTotalDaProximaParcela) {
            this.valorTotalDaProximaParcela = valorTotalDaProximaParcela;
        }

        private void definirValorTotalDaAntecipacao (Decimal valorTotalDaAntecipacao) {
            this.valorTotalDaAntecipacao = valorTotalDaAntecipacao;
        }

        public String obterMensagemDeErro () {
            return mensagemDeErro;
        }

        public Decimal obterValorTotalDaProximaParcela () {
            return valorTotalDaProximaParcela;
        }

        public Decimal obterValorTotalDaAntecipacao () {
            return valorTotalDaAntecipacao;
        }
    }
}
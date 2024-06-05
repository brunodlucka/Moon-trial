public class AnteciparParcelasController {
    @InvocableMethod(label='Antecipar parcelas' description='Antecipar parcelas na Vindi')
    public static List<AnteciparParcelasOutput> executar(List<AnteciparParcelasInput> entradas) {
        AnteciparParcelasOutput saida = new AnteciparParcelasOutput();
        AnteciparParcelasInput entrada = entradas.get(0);

        AnteciparParcelasUseCase useCase = new AnteciparParcelasUseCase(entrada.contaId, entrada.idDaAssinaturaVindi, entrada.quantidadeDeParcelas);
        saida.definirSucesso(useCase.executar());

        return new List<AnteciparParcelasOutput> { saida };
    }

    public class AnteciparParcelasInput {
        @InvocableVariable(label='ID da conta' description='ID da conta relacionada' required=true)
        public Id contaId;

        @InvocableVariable(label='ID da assinatura Vindi' description='ID da assinatura Vindi para antecipar parcelas' required=true)
        public String idDaAssinaturaVindi;

        @InvocableVariable(label='Quantidade de parcelas' description='Quantidade de parcelas a serem antecipadas na Vindi' required=true)
        public Integer quantidadeDeParcelas;
    }

    public class AnteciparParcelasOutput {
        @InvocableVariable(label='Sucesso' description='Houve sucesso na antecipação de parcelas?' required=true)
        public Boolean sucesso;

        private void definirSucesso (Boolean sucesso) {
            this.sucesso = sucesso;
        }

        public Boolean obterSucesso () {
            return sucesso;
        }
    }
}
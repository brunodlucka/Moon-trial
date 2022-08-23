public class AnteciparParcelasController {
    @InvocableMethod(label='Antecipar parcelas' description='Antecipar parcelas na Vindi')
    public static List<AnteciparParcelasOutput> executar (List<AnteciparParcelasInput> entradas) {
        AnteciparParcelasUseCase anteciparParcelasUseCase = new AnteciparParcelasUseCase(
            new AssinaturaVindiCallout(),
            new FaturaVindiCallout()
        );

        List<AnteciparParcelasOutput> saidas = new List<AnteciparParcelasOutput>();

        for (AnteciparParcelasInput entrada : entradas) {
            AnteciparParcelasOutput saida = new AnteciparParcelasOutput();

            try {
                anteciparParcelasUseCase.executar(
                    entrada.obterIdDaAssinaturaVindi(),
                    entrada.obterQuantidadeDeParcelas()
                );

                saida.definirSucesso(true);
            } catch (Exception ex) {
                saida.definirSucesso(false);
            }            

            saidas.add(saida);
        }

        anteciparParcelasUseCase.salvarLogs();

        return saidas;
    }

    public class AnteciparParcelasInput {
        @InvocableVariable(label='ID da assinatura Vindi' description='ID da assinatura Vindi para antecipar parcelas' required=true)
        public String idDaAssinaturaVindi;

        @InvocableVariable(label='Quantidade de parcelas' description='Quantidade de parcelas a serem antecipadas na Vindi' required=true)
        public Integer quantidadeDeParcelas;

        public String obterIdDaAssinaturaVindi () {
            return idDaAssinaturaVindi;
        }

        public Integer obterQuantidadeDeParcelas () {
            return quantidadeDeParcelas;
        }

        public void definirIdDaAssinaturaVindi (String idDaAssinaturaVindi) {
            this.idDaAssinaturaVindi = idDaAssinaturaVindi;
        }

        public void definirQuantidadeDeParcelas (Integer quantidadeDeParcelas) {
            this.quantidadeDeParcelas = quantidadeDeParcelas;
        }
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
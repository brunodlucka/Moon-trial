public class QuantMaxAntecipacaoParcelasController {
    @InvocableMethod(label='Quantidade máxima de antecipação de parcelas' description='Obtém a quantidade máxima de parcelas que podem ser antecipadas na Vindi')
    public static List<Integer> executar (List<Id> idsDeConta) {
        QuantMaxAntecipacaoParcelasUseCase quantMaxAntecipacaoParcelasUseCase = new QuantMaxAntecipacaoParcelasUseCase(
            new AccountRepository(),
            new ProdutoAssinaturaVindiCallout()
        );

        List<Integer> quantidadesMaximas = new List<Integer>();

        for (Id idDeConta : idsDeConta) {
            Integer quantidadeMaxima = quantMaxAntecipacaoParcelasUseCase.executar(idDeConta);

            quantidadesMaximas.add(quantidadeMaxima);
        }

        return quantidadesMaximas;
    }
}
public class QuantMaxAntecipacaoParcelasController {
    @InvocableMethod(label='Quantidade máxima de antecipação de parcelas' description='Obtém a quantidade máxima de parcelas que podem ser antecipadas na Vindi')
    public static List<Integer> executar (List<Id> idsDeConta) {
        QuantMaxAntecipacaoParcelasUseCase useCase = new QuantMaxAntecipacaoParcelasUseCase(idsDeConta.get(0));
        Integer quantidadeMaxima = useCase.executar();
        return new List<Integer> { quantidadeMaxima };
    }
}
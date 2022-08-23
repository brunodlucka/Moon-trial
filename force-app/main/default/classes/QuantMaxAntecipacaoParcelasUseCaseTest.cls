@IsTest
public class QuantMaxAntecipacaoParcelasUseCaseTest {
    @IsTest
    public static void deveObterQuantidadeMaximaQuandoHouverItensDeProduto () {
        Account conta = QuantMaxAntecipParcelasUseCaseFixtures.criarConta();

        insert conta;

        QuantMaxAntecipacaoParcelasUseCase quantMaxAntecipacaoParcelasUseCase = new QuantMaxAntecipacaoParcelasUseCase(
            new AccountRepository(),
            QuantMaxAntecipParcelasUseCaseFixtures.criarCalloutStubComItensDeProduto()
        );

        Integer quantidadeMaxima = quantMaxAntecipacaoParcelasUseCase.executar(conta.Id);

        System.assertEquals(5, quantidadeMaxima);
    }

    @IsTest
    public static void deveObterQuantidadeMaximaComoZeroQuandoNaoHouverItemDeProduto () {
        Account conta = QuantMaxAntecipParcelasUseCaseFixtures.criarConta();

        insert conta;

        QuantMaxAntecipacaoParcelasUseCase quantMaxAntecipacaoParcelasUseCase = new QuantMaxAntecipacaoParcelasUseCase(
            new AccountRepository(),
            QuantMaxAntecipParcelasUseCaseFixtures.criarCalloutStubSemItensDeProduto()
        );

        Integer quantidadeMaxima = quantMaxAntecipacaoParcelasUseCase.executar(conta.Id);

        System.assertEquals(0, quantidadeMaxima);
    }
}
@IsTest
public class CalcAntecipacaoParcelasUseCaseTest {
    @IsTest
    public static void deveAnteciparParcelas () {
        Account conta = CalcAntecipacaoParcelasUseCaseFixtures.criarConta();

        insert conta;

        CalculadoraAntecipacaoDeParcelasUseCase calculadoraAntecipacaoDeParcelasUseCase = new CalculadoraAntecipacaoDeParcelasUseCase(
            new AccountRepository(),
            CalcAntecipacaoParcelasUseCaseFixtures.criarCalloutStubComItensDeProduto()
        );

        Integer quantidadeParaAntecipar = 2;

        CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saida = calculadoraAntecipacaoDeParcelasUseCase.executar(
            conta.Id,
            quantidadeParaAntecipar
        );

        System.assertEquals(1300.0, saida.obterValorTotalDaProximaParcela());
        System.assertEquals(1800.0, saida.obterValorTotalDaAntecipacao());
    }

    @IsTest
    public static void deveAnteciparQuantidadeMaximaDeParcelas () {
        Account conta = CalcAntecipacaoParcelasUseCaseFixtures.criarConta();

        insert conta;

        CalculadoraAntecipacaoDeParcelasUseCase calculadoraAntecipacaoDeParcelasUseCase = new CalculadoraAntecipacaoDeParcelasUseCase(
            new AccountRepository(),
            CalcAntecipacaoParcelasUseCaseFixtures.criarCalloutStubComItensDeProduto()
        );

        Integer quantidadeMaximaParaAntecipar = 7;

        CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saida = calculadoraAntecipacaoDeParcelasUseCase.executar(
            conta.Id,
            quantidadeMaximaParaAntecipar
        );

        System.assertEquals(1300.0, saida.obterValorTotalDaProximaParcela());
        System.assertEquals(2700.0, saida.obterValorTotalDaAntecipacao());
    }

    @IsTest
    public static void osValoresDevemSerZeroQuandoNaoHouverItensDeProduto () {
        Account conta = CalcAntecipacaoParcelasUseCaseFixtures.criarConta();

        insert conta;

        CalculadoraAntecipacaoDeParcelasUseCase calculadoraAntecipacaoDeParcelasUseCase = new CalculadoraAntecipacaoDeParcelasUseCase(
            new AccountRepository(),
            CalcAntecipacaoParcelasUseCaseFixtures.criarCalloutStubSemItensDeProduto()
        );

        Integer quantidadeParaAntecipar = 1;

        CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saida = calculadoraAntecipacaoDeParcelasUseCase.executar(
            conta.Id,
            quantidadeParaAntecipar
        );

        System.assertEquals(0.0, saida.obterValorTotalDaProximaParcela());
        System.assertEquals(0.0, saida.obterValorTotalDaAntecipacao());
    }
}
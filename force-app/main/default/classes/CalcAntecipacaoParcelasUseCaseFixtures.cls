public class CalcAntecipacaoParcelasUseCaseFixtures {
    public static Account criarConta () {
        Account conta = TestUtils.criarConta(false);

        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';
        conta.Id_Assinatura_Vindi__c = '123456';

        return conta;
    }

    public static ItemDeProduto criarItemDeProduto (Decimal valorDaParcela, Integer quantidadeDeParcelasRestantes) {
        ItemDeProduto itemDeProduto = new ItemDeProduto();

        itemDeProduto.definirValorDaParcela(valorDaParcela);
        itemDeProduto.definirQuantidadeDeParcelasRestantes(quantidadeDeParcelasRestantes);

        return itemDeProduto;
    }

    public static ObterItensDeProdutoPorAssinaturaCalloutStub criarCalloutStubComItensDeProduto () {
        return new ObterItensDeProdutoPorAssinaturaCalloutStub(
            new ObterItensDeProdutoPorAssinaturaResponseStub(
                new List<ItemDeProduto> {
                    criarItemDeProduto(100.0, 7),
                    criarItemDeProduto(800.0, 1),
                    criarItemDeProduto(400.0, 3)
                }
            )
        );
    }

    public static ObterItensDeProdutoPorAssinaturaCalloutStub criarCalloutStubSemItensDeProduto () {
        return new ObterItensDeProdutoPorAssinaturaCalloutStub(
            new ObterItensDeProdutoPorAssinaturaResponseStub(
                new List<ItemDeProduto>()
            )
        );
    }

    public class ObterItensDeProdutoPorAssinaturaCalloutStub implements CalculadoraAntecipacaoDeParcelasUseCase.ObterItensDeProdutoPorAssinaturaCallout {
        private ObterItensDeProdutoPorAssinaturaResponseStub resposta;

        public ObterItensDeProdutoPorAssinaturaCalloutStub (ObterItensDeProdutoPorAssinaturaResponseStub resposta) {
            this.resposta = resposta;
        }

        public ObterItensDeProdutoPorAssinaturaResponseStub obterPorAssinatura (String idDaAssinaturaVindi) {
            return resposta;
        }
    }

    public class ObterItensDeProdutoPorAssinaturaResponseStub implements CalculadoraAntecipacaoDeParcelasUseCase.ObterItensDeProdutoPorAssinaturaResponse {
        private List<ItemDeProduto> itensDeProduto;

        public ObterItensDeProdutoPorAssinaturaResponseStub (List<ItemDeProduto> itensDeProduto) {
            this.itensDeProduto = itensDeProduto;
        }

        public List<ItemDeProduto> obterItensDeProduto () {
            return itensDeProduto;
        }
    }
    
    public class ItemDeProduto implements CalculadoraAntecipacaoDeParcelasUseCase.ItemDeProduto {
        private Decimal valorDaParcela;
        private Integer quantidadeDeParcelasRestantes;

        private void definirValorDaParcela (Decimal valorDaParcela) {
            this.valorDaParcela = valorDaParcela;
        }

        private void definirQuantidadeDeParcelasRestantes (Integer quantidadeDeParcelasRestantes) {
            this.quantidadeDeParcelasRestantes = quantidadeDeParcelasRestantes;
        }        

        public Decimal obterValorDaParcela () {
            return valorDaParcela;
        }

        public Integer obterQuantidadeDeParcelasRestantes () {
            return quantidadeDeParcelasRestantes;
        }
    }
}
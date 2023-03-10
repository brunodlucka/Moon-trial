public class QuantMaxAntecipParcelasUseCaseFixtures {
    public static Account criarConta () {
        Account conta = TestUtils.criarConta(false);

        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';
        conta.Id_Assinatura_Vindi__c = '123456';

        return conta;
    }

    public static ItemDeProduto criarItemDeProduto (Integer quantidadeDeParcelasRestantes) {
        ItemDeProduto itemDeProduto = new ItemDeProduto();

        itemDeProduto.definirQuantidadeDeParcelasRestantes(quantidadeDeParcelasRestantes);

        return itemDeProduto;
    }

    public static ObterItensDeProdutoPorAssinaturaCalloutStub criarCalloutStubComItensDeProduto () {
        return new ObterItensDeProdutoPorAssinaturaCalloutStub(
            new ObterItensDeProdutoPorAssinaturaResponseStub(
                new List<ItemDeProduto> {
                    criarItemDeProduto(2),
                    criarItemDeProduto(5),
                    criarItemDeProduto(3)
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

    public class ObterItensDeProdutoPorAssinaturaCalloutStub implements QuantMaxAntecipacaoParcelasUseCase.ObterItensDeProdutoPorAssinaturaCallout {
        private ObterItensDeProdutoPorAssinaturaResponseStub resposta;

        private ObterItensDeProdutoPorAssinaturaCalloutStub (ObterItensDeProdutoPorAssinaturaResponseStub resposta) {
            this.resposta = resposta;
        }

        public ObterItensDeProdutoPorAssinaturaResponseStub obterPorAssinatura (String idDaAssinaturaVindi) {
            return resposta;
        }
    }

    public class ObterItensDeProdutoPorAssinaturaResponseStub implements QuantMaxAntecipacaoParcelasUseCase.ObterItensDeProdutoPorAssinaturaResponse {
        private List<ItemDeProduto> itensDeProduto;

        private ObterItensDeProdutoPorAssinaturaResponseStub (List<ItemDeProduto> itensDeProduto) {
            this.itensDeProduto = itensDeProduto;
        }

        public List<ItemDeProduto> obterItensDeProduto () {
            return itensDeProduto;
        }
    }

    public class ItemDeProduto implements QuantMaxAntecipacaoParcelasUseCase.ItemDeProduto {
        private Integer quantidadeDeParcelasRestantes;

        private void definirQuantidadeDeParcelasRestantes (Integer quantidadeDeParcelasRestantes) {
            this.quantidadeDeParcelasRestantes = quantidadeDeParcelasRestantes;
        }

        public Integer obterQuantidadeDeParcelasRestantes () {
            return quantidadeDeParcelasRestantes;
        }
    }
}
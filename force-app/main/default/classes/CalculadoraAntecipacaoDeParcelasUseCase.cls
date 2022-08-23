public class CalculadoraAntecipacaoDeParcelasUseCase {
    private AccountRepository repositorioDeConta;
    private ObterItensDeProdutoPorAssinaturaCallout obterItensDeProdutoPorAssinaturaCallout;

    public CalculadoraAntecipacaoDeParcelasUseCase (
        AccountRepository repositorioDeConta,
        ObterItensDeProdutoPorAssinaturaCallout obterItensDeProdutoPorAssinaturaCallout
    ) {
        this.repositorioDeConta = repositorioDeConta;
        this.obterItensDeProdutoPorAssinaturaCallout = obterItensDeProdutoPorAssinaturaCallout;
    }

    private String obterIdDaAssinaturaVindi (Id idDaConta) {
        Account conta = repositorioDeConta.obterPorId(idDaConta);

        if (conta == null) {
            throw new CalculadoraAntecipacaoDeParcelasException('Não foi possível encontrar a conta `' + idDaConta + '`.');
        }

        String idDaAssinaturaVindi = conta.Id_Assinatura_Vindi__c;

        if (idDaAssinaturaVindi == null) {
            throw new CalculadoraAntecipacaoDeParcelasException('O ID de assinatura Vindi da conta `' + idDaConta + '` está nulo.');
        }

        return idDaAssinaturaVindi;
    }

    private List<ItemDeProduto> obterItensDeProduto (String idDaAssinaturaVindi) {
        ObterItensDeProdutoPorAssinaturaResponse resposta = obterItensDeProdutoPorAssinaturaCallout.obterPorAssinatura(idDaAssinaturaVindi);

        return resposta.obterItensDeProduto();
    }

    public CalculadoraAntecipacaoDeParcelasOutput executar (
        Id idDaConta,
        Integer quantidadeDeParcelas
    ) {
        String idDaAssinaturaVindi = obterIdDaAssinaturaVindi(idDaConta);

        List<ItemDeProduto> itensDeProduto = obterItensDeProduto(idDaAssinaturaVindi);

        CalculadoraDeAntecipacaoDeParcelas calculadora = new CalculadoraDeAntecipacaoDeParcelas(
            itensDeProduto,
            quantidadeDeParcelas
        );

        Decimal valorTotalDaProximaParcela = calculadora.calcularValorTotalDaProximaParcela();
        Decimal valorTotalDaAntecipacao = calculadora.calcularValorTotalDaAntecipacao();

        CalculadoraAntecipacaoDeParcelasOutput saida = new CalculadoraAntecipacaoDeParcelasOutput();

        saida.definirValorTotalDaProximaParcela(valorTotalDaProximaParcela);
        saida.definirValorTotalDaAntecipacao(valorTotalDaAntecipacao);

        return saida;
    }
    
    private class CalculadoraDeAntecipacaoDeParcelas {
        private List<ItemDeProduto> itensDeProduto;
        private Integer quantidadeDeParcelasParaAntecipar;

        CalculadoraDeAntecipacaoDeParcelas (
            List<ItemDeProduto> itensDeProduto,
            Integer quantidadeDeParcelasParaAntecipar
        ) {
           this.itensDeProduto = itensDeProduto; 
           this.quantidadeDeParcelasParaAntecipar = quantidadeDeParcelasParaAntecipar;
        }

        private Decimal calcularValorTotalDaProximaParcela () {
            Decimal valorTotalDaProximaParcela = 0.0;
    
            for (ItemDeProduto itemDeProduto : itensDeProduto) {
                if (itemDeProduto.obterQuantidadeDeParcelasRestantes() > 0) {
                    valorTotalDaProximaParcela += itemDeProduto.obterValorDaParcela();
                }
            }
    
            return valorTotalDaProximaParcela;
        }

        private Decimal calcularValorTotalDaAntecipacao () {
            Decimal valorTotalDasParcelas = 0.0;
    
            for (ItemDeProduto itemDeProduto : itensDeProduto) {
                Integer quantidadeDeParcelasRestantes = itemDeProduto.obterQuantidadeDeParcelasRestantes();
    
                for (Integer parcelaAtual = 0; parcelaAtual < quantidadeDeParcelasRestantes && parcelaAtual < quantidadeDeParcelasParaAntecipar; parcelaAtual++) {
                    valorTotalDasParcelas += itemDeProduto.obterValorDaParcela();
                }
            }
    
            return valorTotalDasParcelas;
        }
    }

    public interface ObterItensDeProdutoPorAssinaturaCallout {
        ObterItensDeProdutoPorAssinaturaResponse obterPorAssinatura(String idDaAssinaturaVindi);
    }

    public interface ObterItensDeProdutoPorAssinaturaResponse {
        List<ItemDeProduto> obterItensDeProduto();
    }

    public interface ItemDeProduto {
        Decimal obterValorDaParcela();
        Integer obterQuantidadeDeParcelasRestantes();
    }

    public class CalculadoraAntecipacaoDeParcelasOutput {
        private Decimal valorTotalDaProximaParcela;
        private Decimal valorTotalDaAntecipacao;

        private void definirValorTotalDaProximaParcela (Decimal valorTotalDaProximaParcela) {
            this.valorTotalDaProximaParcela = valorTotalDaProximaParcela;
        }

        private void definirValorTotalDaAntecipacao (Decimal valorTotalDaAntecipacao) {
            this.valorTotalDaAntecipacao = valorTotalDaAntecipacao;
        }

        public Decimal obterValorTotalDaProximaParcela () {
            return this.valorTotalDaProximaParcela;
        }

        public Decimal obterValorTotalDaAntecipacao () {
            return this.valorTotalDaAntecipacao;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasException extends Exception {}
}
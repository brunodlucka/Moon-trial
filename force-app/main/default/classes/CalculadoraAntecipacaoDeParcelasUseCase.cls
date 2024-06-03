public class CalculadoraAntecipacaoDeParcelasUseCase {
    Id contaId;
    Log log;
    
    AccountRepository accountRepo;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;

    public CalculadoraAntecipacaoDeParcelasUseCase(Log log, Id contaId) {
        this.contaId = contaId;
        this.accountRepo = new AccountRepository();
        this.log = log;
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
    }

    private String obterIdDaAssinaturaVindi() {
        Account conta = this.accountRepo.obterPorId(this.contaId);

        if (conta == null) {
            throw new CalculadoraAntecipacaoDeParcelasException('Não foi possível encontrar a conta `' + this.contaId + '`.');
        }

        String idDaAssinaturaVindi = conta.Id_Assinatura_Vindi__c;

        if (idDaAssinaturaVindi == null) {
            throw new CalculadoraAntecipacaoDeParcelasException('O ID de assinatura Vindi da conta `' + this.contaId + '` está nulo.');
        }

        return idDaAssinaturaVindi;
    }

    private List<ProdutoAssinaturaVindiCallout.ProductItem> obterItensDeProduto(String idDaAssinaturaVindi) {
        ProdutoAssinaturaVindiCallout.ProductItemsResponse resposta = this.produtoAssinaturaVindiCallout.obterPorAssinatura(idDaAssinaturaVindi);

        return resposta.obterItensDeProduto();
    }

    public CalculadoraAntecipacaoDeParcelasOutput executar() {
        CalculadoraAntecipacaoDeParcelasOutput saida = new CalculadoraAntecipacaoDeParcelasOutput();

        try {
            String idDaAssinaturaVindi = obterIdDaAssinaturaVindi();
            List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto = obterItensDeProduto(idDaAssinaturaVindi);
            CalculadoraDeAntecipacaoDeParcelas calculadora = new CalculadoraDeAntecipacaoDeParcelas(itensDeProduto);
    
            saida.definirValorTotalDaProximaParcela(calculadora.calcularValorTotalDaProximaParcela());
        } catch (Exception ex) {
            System.debug('Exception CalculadoraAntecipacaoDeParcelasUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            throw ex;
        }

        return saida;
    }
    
    private class CalculadoraDeAntecipacaoDeParcelas {
        private List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto;

        public CalculadoraDeAntecipacaoDeParcelas(List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto) {
           this.itensDeProduto = itensDeProduto;
        }

        private Decimal calcularValorTotalDaProximaParcela() {
            Decimal valorTotalDaProximaParcela = 0.0;
    
            for (ProdutoAssinaturaVindiCallout.ProductItem itemDeProduto : itensDeProduto) {
                if (itemDeProduto.obterQuantidadeDeParcelasRestantes() > 0) {
                    valorTotalDaProximaParcela += itemDeProduto.obterValorDaParcela();
                }
            }
    
            return valorTotalDaProximaParcela;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasOutput {
        private Decimal valorTotalDaProximaParcela;

        private void definirValorTotalDaProximaParcela(Decimal valorTotalDaProximaParcela) {
            this.valorTotalDaProximaParcela = valorTotalDaProximaParcela;
        }

        public Decimal obterValorTotalDaProximaParcela() {
            return this.valorTotalDaProximaParcela;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasException extends Exception {}
}
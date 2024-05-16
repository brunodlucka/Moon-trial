public class CalculadoraAntecipacaoDeParcelasUseCase {
    Id contaId;
    Integer quantidadeParcelas;
    Log log;
    
    AccountRepository accountRepo;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;

    public CalculadoraAntecipacaoDeParcelasUseCase(Log log, Id contaId, Integer quantidadeParcelas) {
        this.contaId = contaId;
        this.quantidadeParcelas = quantidadeParcelas;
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
            CalculadoraDeAntecipacaoDeParcelas calculadora = new CalculadoraDeAntecipacaoDeParcelas(itensDeProduto, this.quantidadeParcelas);
    
            saida.definirValorTotalDaProximaParcela(calculadora.calcularValorTotalDaProximaParcela());
            saida.definirValorTotalDaAntecipacao(calculadora.calcularValorTotalDaAntecipacao());
        } catch (Exception ex) {
            System.debug('Exception CalculadoraAntecipacaoDeParcelasUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.contaId);
            this.log.salvar();
        }

        return saida;
    }
    
    private class CalculadoraDeAntecipacaoDeParcelas {
        private List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto;
        private Integer quantidadeDeParcelasParaAntecipar;

        public CalculadoraDeAntecipacaoDeParcelas(List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto, Integer quantidadeDeParcelasParaAntecipar) {
           this.itensDeProduto = itensDeProduto; 
           this.quantidadeDeParcelasParaAntecipar = quantidadeDeParcelasParaAntecipar;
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

        private Decimal calcularValorTotalDaAntecipacao() {
            Decimal valorTotalDasParcelas = 0.0;
    
            for (ProdutoAssinaturaVindiCallout.ProductItem itemDeProduto : itensDeProduto) {
                Integer quantidadeDeParcelasRestantes = itemDeProduto.obterQuantidadeDeParcelasRestantes();
    
                for (Integer parcelaAtual = 0; parcelaAtual < quantidadeDeParcelasRestantes && parcelaAtual < quantidadeDeParcelasParaAntecipar; parcelaAtual++) {
                    valorTotalDasParcelas += itemDeProduto.obterValorDaParcela();
                }
            }
    
            return valorTotalDasParcelas;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasOutput {
        private Decimal valorTotalDaProximaParcela;
        private Decimal valorTotalDaAntecipacao;

        private void definirValorTotalDaProximaParcela(Decimal valorTotalDaProximaParcela) {
            this.valorTotalDaProximaParcela = valorTotalDaProximaParcela;
        }

        private void definirValorTotalDaAntecipacao(Decimal valorTotalDaAntecipacao) {
            this.valorTotalDaAntecipacao = valorTotalDaAntecipacao;
        }

        public Decimal obterValorTotalDaProximaParcela() {
            return this.valorTotalDaProximaParcela;
        }

        public Decimal obterValorTotalDaAntecipacao() {
            return this.valorTotalDaAntecipacao;
        }
    }

    public class CalculadoraAntecipacaoDeParcelasException extends Exception {}
}
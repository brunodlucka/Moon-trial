public class QuantMaxAntecipacaoParcelasUseCase {
    Id contaId;
    AccountRepository accountRepo;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    Log log;

    public QuantMaxAntecipacaoParcelasUseCase(Id contaId) {
        this.contaId = contaId;
        this.accountRepo = new AccountRepository();
        this.log = new Log();
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
    }

    private String obterIdDaAssinaturaVindi() {
        Account conta = this.accountRepo.obterPorId(this.contaId);

        if (conta == null) {
            throw new QuantMaxAntecipacaoParcelasException('Não foi possível encontrar a conta `' + this.contaId + '`.');
        }

        String idDaAssinaturaVindi = conta.Id_Assinatura_Vindi__c;

        if (idDaAssinaturaVindi == null) {
            throw new QuantMaxAntecipacaoParcelasException('O ID de assinatura Vindi da conta `' + this.contaId + '` está nulo.');
        }

        return idDaAssinaturaVindi;
    }

    private List<ProdutoAssinaturaVindiCallout.ProductItem> obterItensDeProduto(String idDaAssinaturaVindi) {
        ProdutoAssinaturaVindiCallout.ProductItemsResponse resposta = this.produtoAssinaturaVindiCallout.obterPorAssinatura(idDaAssinaturaVindi);

        return resposta.obterItensDeProduto() == null ? new List<ProdutoAssinaturaVindiCallout.ProductItem>() : resposta.obterItensDeProduto();
    }

        
    private Integer obterQuantidadeMaximaDeAntecipacao(List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto) {
        Integer quantidadeMaximaDeAntecipacao = 0;

        for (ProdutoAssinaturaVindiCallout.ProductItem itemDeProduto : itensDeProduto) {
            Integer quantidadeDeParcelasRestantes = itemDeProduto.obterQuantidadeDeParcelasRestantes();

            if (quantidadeDeParcelasRestantes > quantidadeMaximaDeAntecipacao) {
                quantidadeMaximaDeAntecipacao = quantidadeDeParcelasRestantes;
            }
        }

        return quantidadeMaximaDeAntecipacao;
    }

    public Integer executar() {
        List<ProdutoAssinaturaVindiCallout.ProductItem> itensDeProduto = new List<ProdutoAssinaturaVindiCallout.ProductItem>();

        try {
            String idDaAssinaturaVindi = obterIdDaAssinaturaVindi();
            itensDeProduto = obterItensDeProduto(idDaAssinaturaVindi);
        } catch (Exception ex) {
            System.debug('Exception QuantMaxAntecipacaoParcelasUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.contaId);
            this.log.salvar();
        }

        return obterQuantidadeMaximaDeAntecipacao(itensDeProduto);
    }

    class QuantMaxAntecipacaoParcelasException extends Exception {}
}
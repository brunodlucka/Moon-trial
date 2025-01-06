global class ReativarProdutoVindiCongeladoUseCase implements Schedulable, Database.AllowsCallouts {

    private String idDoProduto;
    Log log;

    public ReativarProdutoVindiCongeladoUseCase(String idDoProduto){
        this.idDoProduto = idDoProduto;
        this.log = new Log();
    }

    global void execute(SchedulableContext sc) {
        try {

            if(idDoProduto != null) ReativarProdutoVindiCongeladoUseCase.atualizarNaVindi(idDoProduto);

        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
        }finally {
            log.salvar();
        }
    }

    @future(callout=true)
    public static void atualizarNaVindi(String idDoProduto){

        String ATIVO = 'active';
        Log log = new Log();
        ProdutoAssinaturaVindiCallout produtoCallout = new ProdutoAssinaturaVindiCallout(log);

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.id = idDoProduto;
        productItem.status = ATIVO;
        ProdutoAssinaturaVindiCallout.ProductItemResponse retorno = produtoCallout.atualizarQuantidadeProduto(productItem);
    }
}
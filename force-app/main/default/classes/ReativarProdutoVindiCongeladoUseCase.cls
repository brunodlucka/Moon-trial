global class ReativarProdutoVindiCongeladoUseCase implements Schedulable, Database.AllowsCallouts {

    private List<String> idsProduto;
    Log log;

    public ReativarProdutoVindiCongeladoUseCase(List<String> idsProduto){
        this.idsProduto = idsProduto;
        this.log = new Log();
    }

    global void execute(SchedulableContext sc) {
        try {

            if(idsProduto.size() > 0) ReativarProdutoVindiCongeladoUseCase.atualizarNaVindiAsync(idsProduto);

        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
        }finally {
            log.salvar();
        }
    }

    @future(callout=true)
    public static void atualizarNaVindiAsync(List<String> idsProduto){
        atualizarNaVindi(idsProduto);        
    }

    public static void atualizarNaVindi(List<String> idsProduto){
        for (String idDoProduto : idsProduto) {
            String ATIVO = 'active';
            Log log = new Log();
            ProdutoAssinaturaVindiCallout produtoCallout = new ProdutoAssinaturaVindiCallout(log);

            ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
            productItem.id = idDoProduto;
            productItem.status = ATIVO;
            ProdutoAssinaturaVindiCallout.ProductItemResponse retorno = produtoCallout.atualizarQuantidadeProduto(productItem);
        }
    }
}
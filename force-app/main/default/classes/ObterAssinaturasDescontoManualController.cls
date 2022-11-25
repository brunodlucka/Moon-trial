public class ObterAssinaturasDescontoManualController {
    private static final string FALHA = 'falha';
    private static final string SUCESSO = 'sucesso';

    @InvocableMethod
    public static List<OutPut> obterAssinaturasParaDescontoManual(List<String> idDaConta) {
        List<OutPut> outputs= new List<Output>();
        OutPut output = new OutPut();
        try {
            Log log = new Log();
            
            Account conta = new AccountRepository().obterPorIds(idDaConta).get(0);
            
            AssinaturaVindiCallout.SubscriptionResponse assinatura = new AssinaturaVindiCallout().obterAssinatura(conta.Id_Assinatura_Vindi__c);
            
            List<AssinaturaVindiCallout.ProductItem> produtosVigentesContratados = obterProdutosVigentesContratados(assinatura);            
        
            List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorProductItem(obterProductItemsIds(produtosVigentesContratados));
			List<DescontoManualAssinaturaDTO> assinaturasCorrespondentes = obterAssinaturasCorrespondentesAosProdutosVigentes(assinaturas, produtosVigentesContratados);
            
            output.assinaturasDTO = assinaturasCorrespondentes;
            output.assinaturas = assinaturas;
            output.status = SUCESSO;
            log.salvar();
        } catch (Exception e) {
            new Log().excecao(e);
            output.status = FALHA;
        }
        
        outputs.add(output);
        return outputs;
    }
    
    private static List<AssinaturaVindiCallout.ProductItem> obterProdutosVigentesContratados(AssinaturaVindiCallout.SubscriptionResponse assinatura){
        List<AssinaturaVindiCallout.ProductItem> produtosVigentes = new List<AssinaturaVindiCallout.ProductItem>();
        
        for(AssinaturaVindiCallout.ProductItem item : assinatura.subscription.product_items){
                if(item.uses != item.cycles){
                    produtosVigentes.add(item);
                }
            }
        return produtosVigentes;
    }

    private static List<DescontoManualAssinaturaDTO> obterAssinaturasCorrespondentesAosProdutosVigentes(List<SBQQ__Subscription__c> assinaturas, List<AssinaturaVindiCallout.ProductItem> productItems){
        List<DescontoManualAssinaturaDTO> assinaturasDTO = new List<DescontoManualAssinaturaDTO>();
        
        for(SBQQ__Subscription__c assinatura : assinaturas){
            DescontoManualAssinaturaDTO assinaturaDTO = new DescontoManualAssinaturaDTO();
            assinaturaDTO.nome = assinatura.Name;
            assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;
            assinaturaDTO.quantidade = assinatura.SBQQ__Quantity__c;
            assinaturaDTO.id = assinatura.Id;
            AssinaturaVindiCallout.ProductItem productItem = obterProductItem(assinatura, productItems);
            
            assinaturaDTO.valorProximaMensalidade = (productItem.quantity * productItem.pricing_schema.price) - productItem.obterValorTotalDesconto();
            assinaturaDTO.cycles = productItem?.cycles;
            assinaturaDTO.uses = productItem?.uses;

            assinaturasDTO.add(assinaturaDTO);
        }
        return assinaturasDTO;
    }

    private static List<String> obterProductItemsIds(List<AssinaturaVindiCallout.ProductItem> productItems){
        List<String> productItemsIds = new List<String>();
        for(AssinaturaVindiCallout.ProductItem productItem : productItems){
            productItemsIds.add(String.valueOf(productItem.id));
        }
        return (productItemsIds);
    }

    private static AssinaturaVindiCallout.ProductItem obterProductItem(SBQQ__Subscription__c assinatura, List<AssinaturaVindiCallout.ProductItem> productItems){
        for(AssinaturaVindiCallout.ProductItem productItem : productItems){
            if(String.valueOf(productItem.id) == assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c){
                return productItem;
            }
        }
        return null;
    }

    public class OutPut{
        @InvocableVariable
        public List<DescontoManualAssinaturaDTO> assinaturasDTO;

        @InvocableVariable
        public String status;
        
        @InvocableVariable
        public List<SBQQ__Subscription__c> assinaturas;
    }
}
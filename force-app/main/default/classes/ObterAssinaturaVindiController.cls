global without sharing class ObterAssinaturaVindiController {
    
    @InvocableMethod
    public static List<FlowOutputs> executar(List<FlowInputs> inputs) {
        List<FlowOutputs> flowOutputs = new List<FlowOutputs>();
        FlowOutputs flowOutput = new FlowOutputs();

        try {
            SubscriptionRepository subRepo           = new SubscriptionRepository();
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();

            SBQQ__Subscription__c assinatura = subRepo.obterPorId(inputs.get(0).assinaturaId);
            String assinaturaVindiId         = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            String produtoVindiId            = assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;

            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem       = response.obterProductItem(produtoVindiId);

            flowOutput.numeroDaAssinatura      = assinatura.Name;
            flowOutput.cycles                  = isAssinaturaLegada(assinatura) ? (Integer) calcularCyclesAssianturaLegada(assinatura, productItem.cycles) : productItem.cycles;
            flowOutput.ciclo                   = definirCiclo(assinatura, productItem, flowOutput.cycles);
            flowOutput.nomeProduto             = productItem.product.name; 
            flowOutput.valorMensalDaAssinatura = 'R$ ' + String.valueOf(assinatura.Valor_Mensal_da_Assinatura__c);
            flowOutput.uses                    = obterQuantidadeDeFaturasPagas(assinaturaVindiId, String.valueOf(productItem.id));
            
            flowOutputs.add(flowOutput);
            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return flowOutputs;
    }

    private static Integer obterQuantidadeDeFaturasPagas(String assinaturaVindiId, String productItemId) {

        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarFaturasPagasPorAssinatura(assinaturaVindiId);

        Integer faturasPagas = 0;

        for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
            for (FaturaVindiCallout.BillItem item : bill.bill_items) {
                if (item.product_item.id == productItemId && bill.status == 'paid') {
                    faturasPagas++;
                }
            }
        }
        return faturasPagas;
    }

    private static Boolean isAssinaturaLegada(SBQQ__Subscription__c assinatura) {
        return assinatura.SBQQ__OriginalQuoteLine__r?.Ciclos_totais_Legado__c != null;
    }

    private static Decimal calcularCyclesAssianturaLegada(SBQQ__Subscription__c assinatura, Decimal cicloItemDoProdutoVindi){
        return cicloItemDoProdutoVindi + assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c - assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c;
    }

    private static String definirCiclo(SBQQ__Subscription__c assinatura,  AssinaturaVindiCallout.ProductItem productItem, Integer cycles){
        if(isAssinaturaLegada(assinatura)){
            return (productItem.uses - assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c).format() + '/' + cycles.format();
        }

        return productItem.uses.format() + '/' + productItem.cycles.format();
    }

    global class FlowInputs {
        @InvocableVariable
        public String assinaturaId;
    }

    global class FlowOutputs {
        @InvocableVariable (label = 'ciclo atual' required = true)
        public Integer cycles;
        
        @InvocableVariable (label = 'Total ciclos' required = true)
        public Integer uses;

        @InvocableVariable (label = 'Número da assinatura' required = true)
        public string numeroDaAssinatura;
        
        @InvocableVariable (label = 'Ciclo' required = true)
        public string ciclo;

        @InvocableVariable (label = 'Nome do produto' required = true)
        public String nomeProduto;
        
        @InvocableVariable (label = 'Valor mensal da assinatura' required = true)
        public String valorMensalDaAssinatura;
    }

    public class InformacaoAssinatura {

        @AuraEnabled
        public string numeroDaAssinatura;
        
        @AuraEnabled
        public string ciclo;

        @AuraEnabled
        public String nomeProduto;
        
        @AuraEnabled
        public String valorMensalDaAssinatura;
    }
}
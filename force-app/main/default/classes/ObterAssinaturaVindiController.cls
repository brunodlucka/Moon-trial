global without sharing class ObterAssinaturaVindiController {
    public static final Integer TOTAL_CICLOS_PADRAO = 12;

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

            AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem       = response.subscription.obterProductItem(produtoVindiId);

            flowOutput.numeroDaAssinatura      = assinatura.Name;
            flowOutput.ciclo                   = productItem.uses.format() + '/' + productItem.cycles.format();
            flowOutput.nomeProduto             = productItem.product.name; 
            flowOutput.valorMensalDaAssinatura = 'R$ ' + String.valueOf(assinatura.Valor_Mensal_da_Assinatura__c);
            flowOutput.cycles                  = isAssinaturaLegada(assinatura) ? TOTAL_CICLOS_PADRAO : productItem.cycles;
            flowOutput.uses                    = productItem.uses;

            flowOutputs.add(flowOutput);
            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return flowOutputs;
    }

    private static Boolean isAssinaturaLegada(SBQQ__Subscription__c assinatura) {
        return assinatura.SBQQ__OriginalQuoteLine__r?.Ciclos_totais_Legado__c != null;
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
global without sharing class ObterAssinaturaVindiController {

    @InvocableMethod
    public static List<FlowOutputs> executar(List<FlowInputs> inputs) {
        List<FlowOutputs> flowOutputs = new List<FlowOutputs>();
        FlowOutputs flowOutput = new FlowOutputs();
        //List<InformacaoAssinatura> informacoesAssinaturas = new List<InformacaoAssinatura>();
        //InformacaoAssinatura informacaoAssinatura = new InformacaoAssinatura();
        try {
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            FlowInputs input = inputs.get(0);

            SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterPorId(input.assinaturaId);
            String assinaturaVindiId = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            String produtoVindiId = assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;

            AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProductItem(produtoVindiId);

            flowOutput.numeroDaAssinatura = assinatura.Name;
            flowOutput.ciclo = productItem.uses.format() + '/' + productItem.cycles.format();
            flowOutput.nomeProduto = productItem.product.name; 
            flowOutput.valorMensalDaAssinatura = 'R$ ' + String.valueOf(assinatura.Valor_Mensal_da_Assinatura__c);
            //informacoesAssinaturas.add(informacaoAssinatura);
            flowOutput.cycles = productItem.cycles;
            flowOutput.uses = productItem.uses;
            //flowOutput.informacoesAssinaturas = JSON.serialize(informacoesAssinaturas);
            flowOutputs.add(flowOutput);

            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return flowOutputs;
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

        // @InvocableVariable
        // public String informacoesAssinaturas;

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
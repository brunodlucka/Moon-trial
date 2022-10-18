global without sharing class ObterAssinaturaVindiController {

    @InvocableMethod
    public static List<FlowOutputs> executar(List<FlowInputs> inputs) {
        List<FlowOutputs> flowOutputs = new List<FlowOutputs>();
        FlowOutputs flowOutput = new FlowOutputs();
        List<InformacaoAssinatura> informacoesAssinaturas = new List<InformacaoAssinatura>();
        InformacaoAssinatura informacaoAssinatura = new InformacaoAssinatura();
        try {
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            FlowInputs input = inputs.get(0);
            System.debug('input ' + input);

            SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterPorId(input.assinaturaId);
            String assinaturaVindiId = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            String produtoVindiId = assinatura.SBQQ__Product__r.IdVindi__c;

            AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
            System.debug('response ' + response);
            AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProduto(produtoVindiId);
            System.debug('productItem ' + productItem);

            informacaoAssinatura.numeroDaAssinatura = assinatura.Name;
            informacaoAssinatura.ciclo = productItem.uses.format() + '/' + productItem.cycles.format();
            informacaoAssinatura.nomeProduto = productItem.product.name; 
            informacaoAssinatura.valorMensalDaAssinatura = String.valueOf(assinatura.Valor_Mensal_da_Assinatura__c);
            // informacaoAssinatura.status = productItem.status;
            informacoesAssinaturas.add(informacaoAssinatura);
            flowOutput.cycles = productItem.cycles;
            flowOutput.uses = productItem.uses;
            flowOutput.informacoesAssinaturas = JSON.serialize(informacoesAssinaturas);
            flowOutputs.add(flowOutput);

            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        System.debug('flowOutputs ' + flowOutputs);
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

        @InvocableVariable
        public String informacoesAssinaturas;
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

        // @AuraEnabled
        // public String status {
        //     get{return status;}
        //     set{status = value == 'active' ? 'Ativo' : 'Inativo';}
        // }
    }
}

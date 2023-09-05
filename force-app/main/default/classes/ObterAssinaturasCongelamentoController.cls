public class ObterAssinaturasCongelamentoController {
    private static final string FALHA_OBTER_ASSINATURA = 'Falha ao obter informações de assinatura';
    
    @InvocableMethod
    public static List<OutPut> obterAssinaturasParaCongelamento(List<List<String>> idsAssinaturasList) {
        List<String> idsAssinaturas = idsAssinaturasList.get(0);
        List<OutPut> outputs= new List<Output>();
        OutPut output = new OutPut();
        Log log = new Log();  

        ProdutoAssinaturaVindiCallout produtoCallout = new ProdutoAssinaturaVindiCallout(log);
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout(log);
        SubscriptionRepository subRepo = new SubscriptionRepository();
        
        try{
            //DEFEITO 2464279 - Daniel Fehnle - 19/10/2022
            Integer qtdAtivosProrrogados = new AssetRepository().obterTotalDeAtivosProrrogados(idsAssinaturas);
            if(qtdAtivosProrrogados != null && qtdAtivosProrrogados > 0)
            {
                output.falha = Label.msgBloqueioCongelamentoAtivosProrrogados;
                outputs.add(output);
                return outputs;
            }
            //FIM DEFEITO 2464279 - Daniel Fehnle - 19/10/2022

            List<SBQQ__Subscription__c> assinaturas = subRepo.obterPorId(idsAssinaturas);
            String customerVindiID = assinaturas[0].SBQQ__Account__r?.Id_Assinatura_Vindi__c;
            if(String.isNotEmpty(customerVindiID)){
                AssinaturaVindiCallout.SubscriptionResponse subResponse = assinaturaCallout.obterAssinatura(customerVindiID);
                if(subResponse?.subscription?.obterDataVencimentoFormatada() != null){
                    output.dataVencimento = subResponse.subscription.obterDataVencimentoFormatada();
                }
            }
            System.debug('assinaturas ' +assinaturas);
            List<InformacaoAssinatura> informacoesAssinaturas = new List<InformacaoAssinatura>();
            
            for(SBQQ__Subscription__c ass : assinaturas) {
                if(ass.Status__c != SubscriptionPickListsValues.ATIVO) {
                    continue;
                }
                System.debug('assinatura' +ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                ProdutoAssinaturaVindiCallout.ProductItemResponse resposta = produtoCallout.obterPorItemDaAssinatura(ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                InformacaoAssinatura informacaoAssinatura = new InformacaoAssinatura(); 
                
                informacaoAssinatura.numeroDaAssinatura = ass.Name;
                informacaoAssinatura.quantidadeDeParcelasRestantes = resposta.product_item.obterQuantidadeDeParcelasRestantes();
                informacaoAssinatura.ciclo = resposta.product_item.uses.format() + '/' + resposta.product_item.cycles.format();
                informacaoAssinatura.nomeProduto = resposta.product_item.product.name;
                informacaoAssinatura.status = resposta.product_item.status;
                
                informacoesAssinaturas.add(informacaoAssinatura);
            }

            output.informacoesAssinaturas = JSON.serialize(informacoesAssinaturas);
            output.parcelasRestantes = informacoesAssinaturas[0].quantidadeDeParcelasRestantes;
            outputs.add(output);

            log.salvar();
        }catch(Exception e){
            new Log().excecao(e);
            output.falha = FALHA_OBTER_ASSINATURA;
        }
        return outputs;
    }
    
    public class OutPut {
        @InvocableVariable
        public String informacoesAssinaturas;

        @InvocableVariable
        public Integer parcelasRestantes;

        @InvocableVariable
        public string falha;
      
        @InvocableVariable
        public Date dataVencimento;
    }
    
    public class InformacaoAssinatura {
        @AuraEnabled
        public string idAssinatura;

        @AuraEnabled
        public string numeroDaAssinatura;
        
        @AuraEnabled
        public String ciclo;

        @AuraEnabled
        public Integer quantidadeDeParcelasRestantes;

        @AuraEnabled
        public String nomeProduto;
        
        @AuraEnabled
        public String status {
            get{return status;}
            set{status = value == 'active' ? 'Ativo' : 'Inativo';}
        }
    }
}
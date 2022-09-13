public without sharing class TelaDeResgateDiariasController {

    @AuraEnabled
    public static Output obterAssinaturasAtivas(String Id) {
        try {
            Output output = new Output();
            User usuarioLogado = new UserRepository().obterUsuarioLogado();
            if(usuarioLogado == null) {
                throw new GenericException('Não possui Conta vinculada!');
            }
            Account conta; 
            conta = new AccountRepository().obterPorId(usuarioLogado.AccountId);

            if(conta == null) 
            {
                Case caso = new CaseRepository().obterPorId(Id);
                conta = new AccountRepository().obterPorId(caso.AccountId);
            }
            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(conta.Id);

            output.converterDa(listaAssinaturasAtivas);
            return output;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class Output {
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas {get; set;}

        public Output()
        {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }
        
        public void converterDa(List<SBQQ__Subscription__c> assinaturasAtivas) {

            // Output verificar = new Output();
            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) {
                //if(!Test.isRunningTest())
                if(assinatura.SBQQ__CoveredAssets__r.size() == 0)// && !Test.isRunningTest())
                {
                    continue;
                }
                //verificar.verificarDiariasDisponiveis(assinatura.SBQQ__CoveredAssets__r.size());
                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;
                assinaturaDTO.diariasDisponiveis = assinatura.SBQQ__CoveredAssets__r.size(); 
                assinaturaDTO.diariasSelecionadas = 0;
                assinaturaDTO.dataInicial = assinatura.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal = assinatura.SBQQ__EndDate__c.format();
                assinaturaDTO.pontosEquivalentes = Integer.valueOf(assinatura.SBQQ__Product__r.Pontos_Omnibees__c);
                assinaturaDTO.pontosEquivalentesPorAssinatura = 0;
                assinaturaDTO.Id = assinatura.Id;
                assinaturaDTO.idBotaoSomar = assinaturaDTO.Id+'idBotaoSomar';

                this.listaAssinaturas.add(assinaturaDTO);
            }
        }

        // public void verificarDiariasDisponiveis(Integer diariasDisponiveis) 
        // {
        //     if(diariasDisponiveis <= 0)
        //     {
        //         continue;
        //     }
        // }

    }

    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasSelecionadas {get; set;}
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public Integer pontosEquivalentes {get; set;}
        @AuraEnabled public Integer pontosEquivalentesPorAssinatura {get; set;}
        @AuraEnabled public String idBotaoSomar {get; set;}
    }
  
}
//RedistribuirAtivosFuturosHandlerTest
trigger RedistribuirAtivosFuturosEventHandler on RedistribuirAtivosFuturos__e (after insert) {

    Set<Id> assinaturaIds = new Set<Id>();
    Map<Id, Id> atualFuturaMap = new Map<Id, Id>();
    Map<Id, Id> futuraAtualMap = new Map<Id, Id>();
    Map<Id, Map<String,Date>> novasDatasMap = new Map<Id, Map<String,Date>>();

    SubscriptionRepository subRepo = new SubscriptionRepository();
    AssetRepository assetRepo = new AssetRepository();

    for (RedistribuirAtivosFuturos__e event : Trigger.New) {

        assinaturaIds.add(event.AssinaturaAtualId__c);
        assinaturaIds.add(event.AssinaturaFuturaId__c);

        atualFuturaMap.put(event.AssinaturaAtualId__c, event.AssinaturaFuturaId__c);
        futuraAtualMap.put(event.AssinaturaFuturaId__c, event.AssinaturaAtualId__c);

        Map<String,Date> datasMap = new Map<String,Date>();
        datasMap.put('inicio', event.NovaDataInicio__c);
        datasMap.put('fim', event.NovaDataFim__c);
        novasDatasMap.put(event.AssinaturaFuturaId__c, datasMap);
        
    }

    List<Asset> ativos = assetRepo.obterPor(new List<Id>(assinaturaIds));
    Map<Id, List<Asset>> subAtivoMap = new Map<Id, List<Asset>>();
    List<Asset> ativosFuturosUtilizados = new List<Asset>();
    List<Asset> ativosParaAtualizar = new List<Asset>();

    for (Asset ativo : ativos) {

        String chave = ativo.SBQQ__CurrentSubscription__c;

        if(ativo.AtivoFuturo__c){

            System.debug('ativo --> ' + ativo);
            System.debug('chave --> ' + chave);
            System.debug('novasDatasMap --> ' + novasDatasMap);

            ativo.Data_Validade_Inicio__c = novasDatasMap.get(chave)?.get('inicio');
            ativo.Data_Validade_Fim__c = novasDatasMap.get(chave)?.get('fim');

            ativosParaAtualizar.add(ativo);

            if(ativo.Resgate__c != null){
                ativosFuturosUtilizados.add(ativo);
            }
           
        }else {
            if(subAtivoMap.containsKey(chave)){
                subAtivoMap.get(chave).add(ativo);
            }else {
                subAtivoMap.put(chave, new List<Asset>{ativo});
            }
        }
    }

    for (Asset ativo : ativosFuturosUtilizados) {

        String chave = ativo.SBQQ__CurrentSubscription__c;

        List<Asset> ativosAtuais = subAtivoMap.get(futuraAtualMap.get(chave));

        if(ativosAtuais.size() > 0){
            
            Integer ultimoIndice = ativosAtuais.size() - 1;

            ativosAtuais[ultimoIndice].Resgate__c = ativo.Resgate__c;
            ativosAtuais[ultimoIndice].Valor_de_resgate__c = ativo.Valor_de_resgate__c;
            ativosAtuais[ultimoIndice].Status = ativo.Status;

            ativosParaAtualizar.add(ativosAtuais[ultimoIndice]);

            ativosAtuais.remove(ultimoIndice);

            ativo.Resgate__c = null;
            ativo.Valor_de_resgate__c = null;
            ativo.Status = AssetPickListsValues.DISPONIVEL;

        }
    }

    if(ativosParaAtualizar.size() > 0) update ativosParaAtualizar;

}
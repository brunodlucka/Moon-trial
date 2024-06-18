trigger AtribuicaoCreditoHandler on Atribuicao_Credito_Event__e (after insert) {
    String casoId;

    try {    
        for(Atribuicao_Credito_Event__e event : Trigger.New) {   
            casoId = event.CasoId__c;

            AtribuicaoCreditoFacade.Parametros parametro = new AtribuicaoCreditoFacade.Parametros();
            parametro.casoId = event.CasoId__c;
            parametro.credito = event.Credito__c;
            parametro.precoLista = event.Preco_Lista__c;
            parametro.quantidade = event.Quantidade__c != null ? Integer.valueOf(event.Quantidade__c) : null;
            parametro.ciclosRestantes = event.Ciclos_Restantes__c != null ? Integer.valueOf(event.Ciclos_Restantes__c) : null; 

            // redução de diárias
            parametro.reducao = event.Reducao__c;
            parametro.valorAbatimentoFaturas = event.ValorAbatimentoFaturas__c ?? 0;
            parametro.valorDescontoMensalidade = event.ValorDescontoMensalidade__c ?? 0;

            new AtribuicaoCreditoFacade(parametro).atribuir();
        }        
    } catch(Exception e) {
        System.debug('Exception AtribuicaoCreditoHandler');
        System.debug(e.getMessage() + e.getStackTraceString());
        Log log = new Log();
        log.excecaoSemSalvar(e);
        log.setContaId(new CaseRepository().obterPorId(casoId)?.AccountId);
        log.salvar();
    }
}
trigger AtribuicaoCreditoHandler on Atribuicao_Credito_Event__e (after insert) {
  try{
        System.debug('notificou Atribuicao_Credito_Event__e');        
        for(Atribuicao_Credito_Event__e event : Trigger.New) {
          
          AtribuicaoCreditoFacade.ParametrosAtribuicaoCredito parametro = new AtribuicaoCreditoFacade.ParametrosAtribuicaoCredito();
          parametro.casoId = event.CasoId__c;
          parametro.credito = event.Credito__c;
          parametro.precoLista = event.Preco_Lista__c;
          parametro.quantidade = Integer.valueOf(event.Quantidade__c.toPlainString());
          parametro.ciclosRestantes = Integer.valueOf(event.Ciclos_Restantes__c.toPlainString());
          parametro.reducao = event.Reducao__c;

          new AtribuicaoCreditoFacade(parametro).atribuir();
        }        
    }catch(Exception e) {
        new Log().excecao(e);
    }
}
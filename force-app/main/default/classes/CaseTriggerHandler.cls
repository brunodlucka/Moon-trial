public class CaseTriggerHandler {
   public List<Case> newRecordList;
   public Map<Id, Case> oldRecordMap;

    public void onAfterInsert() {
		new EnviarCasosParaAtribuicaoUseCase(newRecordList).executar();
        //new ContadorDeCasosCobrancaUseCase(newRecordList).incrementar();
    }
    
    public void onAfterUpdate() {
        //new ContadorDeCasosCobrancaUseCase(newRecordList, oldRecordMap).decrementar();

        // IMPORTANTE!! ESTE PROCESSO NÃO PODE SER EXECUTADO PARA MAIS DE 50 REGISTROS EM UMA MESMA TRANSAÇÃO
        new EfetuarDescontoDeRetencaoAprovadoUseCase(newRecordList, oldRecordMap).executar();
    }
}
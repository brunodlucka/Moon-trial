public class CaseTriggerHandler {
   public List<Case> newRecordList;
   public Map<Id, Case> oldRecordMap;

    public void onAfterInsert() {
		new EnviarCasosParaAtribuicaoUseCase(newRecordList).executar();
        // new ContadorDeCasosCobrancaUseCase(newRecordList).incrementar();
    }
    
    public void onAfterUpdate() {
        // new ContadorDeCasosCobrancaUseCase(newRecordList, oldRecordMap).decrementar();
        new EfetuarDescontoDeRetencaoAprovadoUseCase(newRecordList, oldRecordMap).executar();
        new AprovarIsencaoMultaReducaoUseCase(newRecordList, oldRecordMap).executar();
    }
}
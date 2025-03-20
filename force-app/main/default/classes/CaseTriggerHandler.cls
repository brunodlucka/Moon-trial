public class CaseTriggerHandler {
   public List<Case> newRecordList;
   public Map<Id, Case> oldRecordMap;

    public void onAfterInsert() {
        new CancelamentoDeReservaInadimplenteUseCase(newRecordList, null).executar();
		new EnviarCasosParaAtribuicaoUseCase(newRecordList).executar();
    }
    
    public void onAfterUpdate() {
        new EfetuarDescontoDeRetencaoAprovadoUseCase(newRecordList, oldRecordMap).executar();
        new AprovarIsencaoMultaReducaoUseCase(newRecordList, oldRecordMap).executar();
        new CancelamentoDeReservaInadimplenteUseCase(newRecordList, oldRecordMap).executar();
        new IntegracaoAssinaturaBonificadaSAPUseCase(newRecordList, oldRecordMap).executar();
    }
}
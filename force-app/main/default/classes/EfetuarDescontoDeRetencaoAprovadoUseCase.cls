public class EfetuarDescontoDeRetencaoAprovadoUseCase {

    List<Case> newRecordList;
    Map<Id, Case> oldRecordMap;

    CaseRepository caseRepo;

    public EfetuarDescontoDeRetencaoAprovadoUseCase(List<Case> newRecordList, Map<Id, Case> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
        this.caseRepo = new CaseRepository();
    }

    public void executar() {
        for(Case caso : this.newRecordList) {
            if(atendeuRequisitosParaEfetuarOProcesso(caso)) {
                System.debug('Atendeu requisitos para efetuar o processo de retenção aprovado');
                new EfetuarProcessoDescontoRetencaoUseCase().executar(montarParametrosDoProcesso(caso));
            }
        }
    }

    private Boolean atendeuRequisitosParaEfetuarOProcesso(Case caso) {
        return 
        caso.Status == CasePickListsValues.FINALIZADO 
        &&
        this.oldRecordMap.get(caso.Id).Status == CasePickListsValues.AGUARDANDO_APROVACAO
        &&
        caso.RecordTypeId == CasoTipoDeRegistro.RETENCAO
        &&
        caso.Desconto_aprovado__c
        &&
        !this.oldRecordMap.get(caso.Id).Desconto_aprovado__c;
    }

    private EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso montarParametrosDoProcesso(Case caso) {
        EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros = new EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso();
        parametros.ciclosdDescontados = caso.Ciclos_descontados__c;
        parametros.cycles = Integer.valueOf(caso.Ciclos__c);
        parametros.descontoAplicado = caso.Desconto__c;
        parametros.idCaso = caso.Id;
        parametros.idAssinatura = caso.Assinatura__c;

        return parametros;
    }
}

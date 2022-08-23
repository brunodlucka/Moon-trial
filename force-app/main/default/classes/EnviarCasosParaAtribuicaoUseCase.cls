public class EnviarCasosParaAtribuicaoUseCase {
    List<Case> casos;
    List<Case> casosAtribuidos;
    CaseRepository caseRepo;
    
    public EnviarCasosParaAtribuicaoUseCase(List<Case> casos) {
    	this.casos = casos;
        this.casosAtribuidos = new List<Case>();
        this.caseRepo = new CaseRepository();
    }
    
    public void executar() {

        for(Case caso : this.casos) {
            if(caso.getOptions().AssignmentRuleHeader.assignmentRuleId == null) {
                Case casoComAssignmentoRule = caso.clone(true, true, true, true);            
                Database.DMLOptions dmo = new Database.dmlOptions();
                dmo.assignmentRuleHeader.useDefaultRule = true;
                casoComAssignmentoRule.setOptions(dmo);            
                casosAtribuidos.add(casoComAssignmentoRule);
            }                    
        }
        
        if(casosAtribuidos.size() > 0)	{
            caseRepo.atualizar(casosAtribuidos);
        }
	}
}
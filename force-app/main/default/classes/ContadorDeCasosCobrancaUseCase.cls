/**
 * @Author:Eduardo Murakami
 * @Descrição: Trigger de Disparo dos Casos
 * @Data: 06/051/2022
 */
public class ContadorDeCasosCobrancaUseCase {
    List<Case> casos;
    Map<Id, Case> oldRecordMap;
    ContratoPaiRepository contratoPaiRepo;
    CaseRepository caseRepo;
    Map<Id, Contrato_Pai__c> contratoPaiPorContaMap;

    public ContadorDeCasosCobrancaUseCase(List<Case> casos) {
        this.casos = casos;
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.caseRepo = new CaseRepository();
    }
    
   public ContadorDeCasosCobrancaUseCase(List<Case> casos, Map<Id, Case> oldRecordMap) {
       this(casos); 
       this.oldRecordMap = oldRecordMap;
    }

    public void incrementar() {
        try {
            this.casos = caseRepo.obterPorIds(obterIdsCasos());
            List<Contrato_Pai__c> contratos = contratoPaiRepo.obterPor(obterAccountIds());                        
            this.contratoPaiPorContaMap = obterContratoPaiPorConta(contratos);
			Boolean atualizouContrato = false;
            for(Case caso : this.casos) {
                if(caso.Assunto__r.Id_externo__c == 'AS-0083' && caso.Status == CasePickListsValues.NOVO) {
                    if(contratoPaiPorContaMap.containsKey(caso.AccountId)) {
                        Contrato_Pai__c contratoPai = contratoPaiPorContaMap.get(caso.AccountId);
                        if(contratoPai.Contador_de_casos_de_inadimplencia__c == null) {
                            contratoPai.Contador_de_casos_de_inadimplencia__c = 1;
                        }else{
                            contratoPai.Contador_de_casos_de_inadimplencia__c += 1;
                        }
                        atualizouContrato = true;
                    }
                }
            }
        
            if(atualizouContrato) {
                contratoPaiRepo.atualizar(contratoPaiPorContaMap.values());
            }

        }catch(Exception ex){
            new Log().excecao(ex);
        }       
    }
    
    public void decrementar() {
        try{
            this.casos = caseRepo.obterPorIds(obterIdsCasos());
            List<Contrato_Pai__c> contratos = contratoPaiRepo.obterPor(obterAccountIds());                        
            this.contratoPaiPorContaMap = obterContratoPaiPorConta(contratos);
            Boolean atualizouContrato = false;
            for(Case caso : this.casos) {
                if(caso.Assunto__r.Id_externo__c == 'AS-0083' && caso.Status == CasePickListsValues.FINALIZADO) {
                    if(contratoPaiPorContaMap.containsKey(caso.AccountId)) {
                        Contrato_Pai__c contratoPai = contratoPaiPorContaMap.get(caso.AccountId);
                        if(contratoPai.Contador_de_casos_de_inadimplencia__c == null || contratoPai.Contador_de_casos_de_inadimplencia__c == 0) {
                            contratoPai.Contador_de_casos_de_inadimplencia__c = 0;
                        }else{
                            contratoPai.Contador_de_casos_de_inadimplencia__c -= 1;
                        }
                        atualizouContrato = true;
                    }
                }
            }
        
            if(atualizouContrato) {
                contratoPaiRepo.atualizar(contratoPaiPorContaMap.values());
            }
            
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }
    
    private List<Id> obterIdsCasos() {
        List<Id> ids = new List<Id>();
        for(Case caso : casos) {
            ids.add(caso.Id);
        }
        return ids;
    }

    private List<Id> obterAccountIds() {
        List<Id> ids = new List<Id>();
        for(Case caso : casos) {
            Id contaId = caso.AccountId;
            ids.add(contaId);
        }
        return ids;
    }

    private Map<Id, Contrato_Pai__c> obterContratoPaiPorConta(List<Contrato_Pai__c> contratos) {
        Map<Id, Contrato_Pai__c> contratoPaiPorConta = new Map<Id, Contrato_Pai__c>();
        for(Contrato_Pai__c contrato : contratos) {
            contratoPaiPorConta.put(contrato.Conta__c, contrato);
        }
        return contratoPaiPorConta;
    }

}
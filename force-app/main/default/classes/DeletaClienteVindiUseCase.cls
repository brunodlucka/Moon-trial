public class DeletaClienteVindiUseCase {
    public Map<Id,Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public DeletaClienteVindiUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for(Opportunity op : newRecordList) {
            AccountRepository repo = new AccountRepository();
            Account conta = repo.obterPorId(op.AccountId);
            if(alterouStageNameParaFechadoPerdido(oldRecordMap.get(op.Id), op) && !clientePossuiAssinaturaVigente(conta) && oportunidadeDiferenteDeRenovacao(op) && oportunidadeDiferenteDeReativacao(op)) {
                chamarIntegracao(op.AccountId);
            }
        }
    }

    @future(Callout=true)
    public static void chamarIntegracao(Id accountId) {
        try{
            AccountRepository accountRepo = new AccountRepository();
            Account conta = accountRepo.obterPorId(accountId);

            ClienteVindiCallout clienteCallout = new ClienteVindiCallout();
            ClienteVindiCallout.CustomerResponse resposta = clienteCallout.deletar(conta);
            System.debug('resposta>>> ' + JSON.serialize(resposta));
            if(alterarTipoDaContaParaProspect(conta, resposta)) {
                conta.Type = AccountPickListsValues.PROSPECT;
                accountRepo.atualizar(conta);
            }
            clienteCallout.salvarLogs();
        }catch(Exception e){
            new Log().excecao(e);
        }
    }

    public Boolean alterouStageNameParaFechadoPerdido(Opportunity oldOpp, Opportunity newOpp) {
        return oldOpp.StageName != newOpp.StageName && newOpp.StageName == OpportunityPickListsValues.FECHADOPERDIDO;
    }

    public Boolean clientePossuiAssinaturaVigente(Account conta) {
        return conta.Type == AccountPickListsValues.CLIENTE;
    }
    
    public Boolean oportunidadeDiferenteDeRenovacao(Opportunity op) {
        return op.Tipo_da_Oportunidade__c!= 'Renovação';
    }

    public static Boolean alterarTipoDaContaParaProspect(Account conta, ClienteVindiCallout.CustomerResponse resposta){
        return resposta.customer != null && conta.Type != AccountPickListsValues.EX_CLIENTE;
    }
    
    public Boolean oportunidadeDiferenteDeReativacao(Opportunity op){
        return op.Tipo_da_Oportunidade__c != 'Reativação';
    }

}
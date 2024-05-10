public class DeletaClienteVindiUseCase {
    public Map<Id,Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public DeletaClienteVindiUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity op : newRecordList) {
            AccountRepository repo = new AccountRepository();
            Account conta = repo.obterPorId(op.AccountId);

            if (alterouStageNameParaFechadoPerdido(oldRecordMap.get(op.Id), op) && !clientePossuiAssinaturaVigente(conta) && 
                oportunidadeDiferenteDeRenovacaoEReativacao(op)) {
                    if (!execucaoEstaAcontecendoPeloJobDePendenciamentoDeOportunidades(op)) {
                        chamarIntegracao(op.AccountId);
                    }
            }
        }
    }

    @future(callout=true)
    public static void chamarIntegracao(Id accountId) {
        Log log = new Log();

        try {    
            AccountRepository accountRepo = new AccountRepository();
            Account conta = accountRepo.obterPorId(accountId);

            ClienteVindiCallout clienteCallout = new ClienteVindiCallout(log);
            ClienteVindiCallout.CustomerResponse resposta = clienteCallout.deletar(conta);
        } catch(Exception e) {
            log.excecaoSemSalvar(e);
        } finally {
            log.setContaId(accountId);
            log.salvar();
        }
    }

    // o job de pendenciamento de OPP já executa a requisição DELETE na API de customers, portanto é desnecessário ser executado por essa classe (Trigger).
    public Boolean execucaoEstaAcontecendoPeloJobDePendenciamentoDeOportunidades(Opportunity op) {
        return System.isQueueable() && op.Motivo_do_Insucesso__c == OpportunityPickListsValues.NAO_PAGAMENTO_PRIMEIRA_PARCELA;
    }

    public Boolean alterouStageNameParaFechadoPerdido(Opportunity oldOpp, Opportunity newOpp) {
        return oldOpp.StageName != newOpp.StageName && newOpp.StageName == OpportunityPickListsValues.FECHADOPERDIDO;
    }

    public Boolean clientePossuiAssinaturaVigente(Account conta) {
        return conta.Type == AccountPickListsValues.CLIENTE;
    }
    
    public Boolean oportunidadeDiferenteDeRenovacaoEReativacao(Opportunity op) {
        return op.Tipo_da_Oportunidade__c != OpportunityPickListsValues.RENOVACAO && op.Tipo_da_Oportunidade__c != OpportunityPickListsValues.REATIVACAO;
    }
}
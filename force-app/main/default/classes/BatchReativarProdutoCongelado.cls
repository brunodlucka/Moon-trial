global without sharing class BatchReativarProdutoCongelado implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{

    private String query;

    public class BatchReativarProdutoCongeladoException extends Exception {}   

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this,50);
        }
    }

    public BatchReativarProdutoCongelado(String query) {
        this.query = query;
    }

    public BatchReativarProdutoCongelado() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (query == null){

            String idExterno = IdExternoDeAdministracaodeAssuntos.CONGELAMENTO;
            String status = CasePickListsValues.FINALIZADO;

            query = 'SELECT Id, DataFimCongelamento__c, ProdutosCongelados__c, Assunto__r.name, EnviadoParaReativacaoDeProduto__c FROM Case WHERE Assunto__r.Id_externo__c = '  + '\'' + idExterno
              + '\'' + 'AND Status = '  + '\'' + status  + '\'' + ' AND (DataFimCongelamento__c = TODAY OR DataFimCongelamento__c = YESTERDAY) AND EnviadoParaReativacaoDeProduto__c = false';
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Case> casos){
        try {
            CaseRepository caseRepo = new CaseRepository();
            List<String> produtosParaReativar = new List<String>();
            List<Case> casosParaAtualizar = new List<Case>();

            for (Case caso : casos) {

                if(caso.ProdutosCongelados__c != null){
                    List<String> produtosDoCaso = caso.ProdutosCongelados__c.split(', ');
                    produtosParaReativar.addAll(produtosDoCaso);

                    Case casoParaAtualizar = new Case();
                        casoParaAtualizar.Id = caso.Id;
                        casoParaAtualizar.EnviadoParaReativacaoDeProduto__c = true;

                    casosParaAtualizar.add(casoParaAtualizar);
                }
            }

            if(casosParaAtualizar.size() > 0 && produtosParaReativar.size() > 0){
                ReativarProdutoVindiCongeladoUseCase.atualizarNaVindi(produtosParaReativar);
                caseRepo.atualizar(casosParaAtualizar);
            }



        } catch (Exception ex) {
            System.debug('[BatchReativarProdutoCongelado] MESSAGE: --> ' + ex.getMessage()); 
            System.debug('[BatchReativarProdutoCongelado] STACKTRACE: --> ' + ex.getStackTraceString()); 
            throw new BatchReativarProdutoCongeladoException('Não foi possível enviar produtos para reativação na Vindi! Erro: ', ex);
        }
    }

    public void finish(Database.BatchableContext bc) {}
}
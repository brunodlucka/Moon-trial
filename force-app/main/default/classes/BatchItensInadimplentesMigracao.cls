// Teste: BatchItensTest
global class BatchItensInadimplentesMigracao implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{

    public class BatchItensInadimplentesMigracaoException extends Exception {}

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this,100);
        }
    }

    public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
        return obterRegistrosParaProcessamento();        
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> itens){

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);

        QuoteLineRepository quoteLineRepository = new QuoteLineRepository();

        try {

            if (itens.size() > 0) {

                List<String> contratosIds = new List<String>();
                List<String> cotacaoIdsLista = new List<String>();
                Set<Id> cotacaoIds = new Set<Id>();
                List<Id> contaIds = new List<Id>();

                for (Item_de_manutencao__c item : itens) {
                    cotacaoIdsLista.add(item.Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c);
                    contratosIds.add(item.Assinatura__r.SBQQ__Contract__c);
                    cotacaoIds.add(item.Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c);
                    contaIds.add(item.Conta__c);
                }

                Map<Id, Contract> idContratoMap = new Map<Id, Contract>(new ContractRepository().obterPor(contratosIds));
                Map<Id, Account> contasMap = new Map<Id, Account>(new AccountRepository().obterPorIds(contaIds));
                Map<Id, SBQQ__Quote__c> cotacoesMap = new Map<Id, SBQQ__Quote__c>(new QuoteRepository().obterPorIds(cotacaoIds));

                List<SBQQ__QuoteLine__c> linhasCotacao = quoteLineRepository.obterPorCotacao(cotacaoIdsLista);
                Map<String, List<SBQQ__QuoteLine__c>> cotacaoLinhasMap = new Map<String, List<SBQQ__QuoteLine__c>>(); // Map de Lista de linhas tendo a Cotacao como chave.

                for (SBQQ__QuoteLine__c linha : linhasCotacao) {
            
                    if (!cotacaoLinhasMap.containsKey(linha.SBQQ__Quote__c)) {
                        cotacaoLinhasMap.put(linha.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                    }
                    
                    cotacaoLinhasMap.get(linha.SBQQ__Quote__c).add(linha);
                }

                // List<SBQQ__QuoteLine__c> linhasParaAtualizar = new List<SBQQ__QuoteLine__c>();

                Map<Id, SBQQ__QuoteLine__c> linhasUnicasMap = new Map<Id, SBQQ__QuoteLine__c>();

                for (Item_de_manutencao__c item : itens) {

                    String contratoId = item.Assinatura__r.SBQQ__Contract__c;
                    String cotacaoId = item.Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c;
                    String contaId = item.Conta__c;

                    Account conta = contasMap.get(contaId);
                    Contract contrato = idContratoMap.get(contratoId);
                    List<SBQQ__QuoteLine__c> linhas = cotacaoLinhasMap.get(cotacaoId);
                    System.debug('Linhas::: ' + linhas);

                    new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token, true, item.ValorEmAberto__c).iniciar();

                    for (SBQQ__QuoteLine__c linha : linhas) {
                        if (linha.Id != null) {
                            linhasUnicasMap.put(linha.Id, linha);
                        }
                    }

                    // linhasParaAtualizar.addAll(linhas);
                }
    
                // quoteLineRepository.atualizar(linhasParaAtualizar);
                quoteLineRepository.atualizar(new List<SBQQ__QuoteLine__c>(linhasUnicasMap.values()));
            }

            
        } catch (Exception ex) {
            System.debug('Exception Message -> ' + ex.getMessage());
            System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
            throw new BatchItensInadimplentesMigracaoException('Error Itens Inadimplentes: ', ex);
        } finally {
            log.salvar();
        }
    }

    public void finish(Database.BatchableContext bc) {
        List<Item_de_manutencao__c> itens = obterRegistrosParaProcessamento();
        if (!itens.isEmpty() && !Test.isRunningTest()) System.scheduleBatch(new BatchItensInadimplentesMigracao(), 'Job Carregar IMs de Itens Inadimplentes no SAP', 1, 100);
    }

    private List<Item_de_manutencao__c> obterRegistrosParaProcessamento(){
        return [SELECT Id, Assinatura__c, CiclosTotais__c, CiclosUtilizados__c, Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c, Conta__c, 
                       Assinatura__r.SBQQ__Contract__c, Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c, ValorEmAberto__c, DataCriacaoVindi__c
                FROM Item_de_manutencao__c 
                WHERE RecordTypeId = :ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI AND Assinatura__c <> null AND Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c = null AND CiclosRestantes__c = 0 AND ValorEmAberto__c > 0 AND Assinatura__r.SBQQ__Contract__c <> null AND Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c <> null ORDER BY DataCriacaoVindi__c LIMIT 1000];
    }
}
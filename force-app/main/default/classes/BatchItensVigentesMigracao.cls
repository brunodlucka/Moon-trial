// Teste: BatchItensTest
global class BatchItensVigentesMigracao implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{

    public Integer cicloParaFiltro;
    public BatchItensVigentesMigracao(){}
    public BatchItensVigentesMigracao(Integer ciclo){
        this.cicloParaFiltro = ciclo;
    }

    public class BatchItensVigentesMigracaoException extends Exception {}

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this,100);
        }
    }

    public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
        System.debug('Entrei no start');
        return obterRegistrosParaProcessamento();        
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> itens){

        System.debug('Itens size::: ' + itens.size());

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
                    System.debug('cotacao Id::: ' + item.Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c);
                    cotacaoIdsLista.add(item.Assinatura__r.SBQQ__QuoteLine__r.SBQQ__Quote__c);
                    System.debug('cotacaoIdsLista::: ' + cotacaoIdsLista);
                    contratosIds.add(item.Assinatura__r.SBQQ__Contract__c);
                    cotacaoIds.add(item.Assinatura__r.SBQQ__QuoteLine__r.SBQQ__Quote__c);
                    System.debug('cotacaoIds::: ' + cotacaoIds);
                    contaIds.add(item.Conta__c);
                }

                Map<Id, Contract> idContratoMap = new Map<Id, Contract>(new ContractRepository().obterPor(contratosIds));
                Map<Id, Account> contasMap = new Map<Id, Account>(new AccountRepository().obterPorIds(contaIds));
                Map<Id, SBQQ__Quote__c> cotacoesMap = new Map<Id, SBQQ__Quote__c>(new QuoteRepository().obterPorIds(cotacaoIds));

                List<SBQQ__QuoteLine__c> linhasCotacao = quoteLineRepository.obterPorCotacao(cotacaoIdsLista);
                System.debug('LinhasCotacao Batch::: ' + linhasCotacao);
                Map<String, List<SBQQ__QuoteLine__c>> cotacaoLinhasMap = new Map<String, List<SBQQ__QuoteLine__c>>(); // Map de Lista de linhas tendo a Cotacao como chave.

                for (SBQQ__QuoteLine__c linha : linhasCotacao) {
            
                    if (!cotacaoLinhasMap.containsKey(linha.SBQQ__Quote__c)) {
                        cotacaoLinhasMap.put(linha.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                    }
                    
                    cotacaoLinhasMap.get(linha.SBQQ__Quote__c).add(linha);
                }

                System.debug('CotacaoLinhasMap::: ' + cotacaoLinhasMap);

                // List<SBQQ__QuoteLine__c> linhasParaAtualizar = new List<SBQQ__QuoteLine__c>();

                Map<Id, SBQQ__QuoteLine__c> linhasUnicasMap = new Map<Id, SBQQ__QuoteLine__c>();

                for (Item_de_manutencao__c item : itens) {

                    String contratoId = item.Assinatura__r.SBQQ__Contract__c;
                    String cotacaoId = item.Assinatura__r.SBQQ__QuoteLine__r.SBQQ__Quote__c;
                    String contaId = item.Conta__c;

                    Account conta = contasMap.get(contaId);
                    Contract contrato = idContratoMap.get(contratoId);
                    List<SBQQ__QuoteLine__c> linhas = cotacaoLinhasMap.get(cotacaoId);
                    System.debug('Linhas enviando para use case::: ' + linhas);

                    new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token).iniciar();

                    // linhasParaAtualizar.addAll(linhas);
                    
                    for (SBQQ__QuoteLine__c linha : linhas) {
                        if (linha.Id != null) {
                            linhasUnicasMap.put(linha.Id, linha);
                        }
                    }
                }
    
                // quoteLineRepository.atualizar(linhasParaAtualizar);
                quoteLineRepository.atualizar(new List<SBQQ__QuoteLine__c>(linhasUnicasMap.values()));

                // System.debug('Id da linha atualizada::: ' + linhasUnicasMap.keySet());
                // atualizarLinhasRestantes(linhasUnicasMap);
            }

            
        } catch (Exception ex) {
            System.debug('Exception Message -> ' + ex.getMessage());
            System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
            throw new BatchItensVigentesMigracaoException('Error Itens Vigentes: ', ex);
        } finally {
            log.salvar();
        }
    }

    public void finish(Database.BatchableContext bc) {
        //List<Item_de_manutencao__c> itens = obterRegistrosParaProcessamento();
        //if (!itens.isEmpty() && !Test.isRunningTest()) System.scheduleBatch(new BatchItensVigentesMigracao(), 'Job Carregar IMs de Itens Vigentes no SAP', 0, 100);
    }

    // @future
    // private static void atualizarLinhasRestantes(Map<Id, SBQQ__QuoteLine__c> linhasUnicasMap) {

    //     System.debug('Entrei no future');

    //     // List<SBQQ__QuoteLine__c> linhasAtualizadas = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c WHERE Id IN: linhasAtualizadasIds];
    //     List<SBQQ__QuoteLine__c> linhasAtualizadas = linhasUnicasMap.values();
    //     System.debug('Linha atualizada::: ' + linhasAtualizadas);
    //     Set<Id> linhasAtualizadasIds = linhasUnicasMap.keySet();

    //     List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacaoMigracaoReSAP(linhasAtualizadasIds);
    //     System.debug('Assinatura::: ' + assinaturas);

    //     Map<Id, SBQQ__QuoteLine__c> mapaDeAssinaturaParaLinhaAtualizada = new Map<Id, SBQQ__QuoteLine__c>();
        
    //     for (SBQQ__Subscription__c assinatura : assinaturas) {

    //         System.debug('Assinatura sendo percorrida::: ' + assinatura);

    //         for (SBQQ__QuoteLine__c linhaAtualizada : linhasAtualizadas) {
    //             System.debug('Linha atualizada sendo percorrida::: ' + linhaAtualizada);
    //             if (assinatura.SBQQ__QuoteLine__c == linhaAtualizada.Id || assinatura.SBQQ__OriginalQuoteLine__c == linhaAtualizada.Id) {
    //                 System.debug('Achou a referencia da linha att com a assinatura');
    //                 //Achou uma referência da quote line com a assinatura, pertence a essa assinatura

    //                 if (!(assinatura.SBQQ__QuoteLine__c == linhaAtualizada.Id && assinatura.SBQQ__OriginalQuoteLine__c == linhaAtualizada.Id)) {
    //                     System.debug('Linha atual e linha original divergentes, adicionado para map');
    //                     //Se a linha atualizada estiver preenchendo os dois campos de quote da assinatura, já vai estar atualizada
    //                     mapaDeAssinaturaParaLinhaAtualizada.put(assinatura.Id, linhaAtualizada); 
    //                     System.debug('Mapa de assinatura para a linha att::: ' + mapaDeAssinaturaParaLinhaAtualizada);                   
    //                 }
    //             }
    //         }
    //     }

    //     System.debug('mapaDeAssinaturaParaLinhaAtualizada depois de percorrer tudo::: ' + mapaDeAssinaturaParaLinhaAtualizada);

    //     Map<Id, Id> linhasFiltradasParaReplicarValores = new Map<Id, Id>();

    //     for (SBQQ__Subscription__c assinatura : assinaturas) {
    //         System.debug('Assinatura sendo percorrida na segunda checagem::: ' + assinatura);
    //         System.debug('Assinatura quote atual::: ' + assinatura.SBQQ__QuoteLine__c);
    //         System.debug('Assinatura quote original::: ' + assinatura.SBQQ__OriginalQuoteLine__c);
    //         System.debug('LinhasAtualizadasIds::: ' + linhasAtualizadasIds);

    //         if (linhasAtualizadasIds.contains(assinatura.SBQQ__QuoteLine__c)) {
    //             System.debug('Quote line atual da assinatura é a linha att');
    //             // linhasFiltradasParaReplicarValores.add(assinatura.SBQQ__OriginalQuoteLine__c);
    //             linhasFiltradasParaReplicarValores.put(assinatura.SBQQ__OriginalQuoteLine__c, assinatura.Id);
    //         } else if (linhasAtualizadasIds.contains(assinatura.SBQQ__OriginalQuoteLine__c)) {
    //             System.debug('*****Quote line original da assinatura é a linha att****** AQUI');
    //             // linhasFiltradasParaReplicarValores.add(assinatura.SBQQ__QuoteLine__c);
    //             linhasFiltradasParaReplicarValores.put(assinatura.SBQQ__QuoteLine__c, assinatura.Id);
    //         }
    //     }

    //     System.debug('linhasFiltradasParaReplicarValores MAP depois de preencher::: ' + linhasFiltradasParaReplicarValores);

    //     List<SBQQ__QuoteLine__c> linhasParaAtualizar = new List<SBQQ__QuoteLine__c>();

    //     for (Id linhaFiltradaId : linhasFiltradasParaReplicarValores.keySet()) {

    //         System.debug('Linha filtrada Id sendo percorrida::: ' + linhaFiltradaId);

    //         if (!mapaDeAssinaturaParaLinhaAtualizada.containsKey(linhasFiltradasParaReplicarValores.get(linhaFiltradaId))) {
    //             continue;
    //         }

    //         SBQQ__QuoteLine__c linhaAtualizada = mapaDeAssinaturaParaLinhaAtualizada.get(linhasFiltradasParaReplicarValores.get(linhaFiltradaId));
    //         System.debug('Linha atualizada recuperada do map::: ' + linhaAtualizada);

    //         SBQQ__QuoteLine__c linhaParaAtualizar = new SBQQ__QuoteLine__c();
    //         linhaParaAtualizar.Id = linhaFiltradaId;
    //         linhaParaAtualizar.DocEntry__c = linhaAtualizada.DocEntry__c;
    //         linhaParaAtualizar.DocNum__c = linhaAtualizada.DocNum__c;
    //         linhaParaAtualizar.TransNum__c = linhaAtualizada.TransNum__c;

    //         System.debug('Linha para atualizar preenchida::: ' + linhaParaAtualizar);

    //         // linhasParaAtualizar.add(linhaParaAtualizar);
    //         linhasUnicasMap.put(linhaParaAtualizar.Id, linhaParaAtualizar);
    //     }

    //     if (linhasUnicasMap.size() > 0) {
    //         List<SBQQ__QuoteLine__c> linhasParaAtualizarList = linhasUnicasMap.values();
    //         update linhasParaAtualizarList;
    //     }

    //     // if (linhasParaAtualizar.size() > 0) {
    //     //     update linhasParaAtualizar;
    //     // }
    // }

    private List<Item_de_manutencao__c> obterRegistrosParaProcessamento(){

        if(this.cicloParaFiltro != null){

            Integer ciclo = this.cicloParaFiltro;
            return [SELECT Id, Assinatura__c, CiclosTotais__c, CiclosUtilizados__c, Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c, Conta__c, 
                       Assinatura__r.SBQQ__Contract__c, Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c, DataCriacaoVindi__c, Assinatura__r.SBQQ__QuoteLine__c, Assinatura__r.SBQQ__QuoteLine__r.SBQQ__Quote__c 
                FROM Item_de_manutencao__c 
                WHERE RecordTypeId = :ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI AND Assinatura__c <> null AND Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c = null AND CiclosRestantes__c > 0
                AND Assinatura__r.SBQQ__Contract__c <> null AND Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c <> null AND CiclosRestantes__c = :ciclo AND Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c <> null ORDER BY DataCriacaoVindi__c LIMIT 1000];
        }

        return [SELECT Id, Assinatura__c, CiclosTotais__c, CiclosUtilizados__c, Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c, Conta__c, 
                       Assinatura__r.SBQQ__Contract__c, Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c, DataCriacaoVindi__c, Assinatura__r.SBQQ__QuoteLine__c, Assinatura__r.SBQQ__QuoteLine__r.SBQQ__Quote__c 
                FROM Item_de_manutencao__c 
                WHERE RecordTypeId = :ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI AND Assinatura__c <> null AND Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c = null AND CiclosRestantes__c > 0
                AND Assinatura__r.SBQQ__Contract__c <> null AND Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c <> null AND Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c <> null ORDER BY DataCriacaoVindi__c LIMIT 1000];
        
    }
}
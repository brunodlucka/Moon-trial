// Esse Batch foi criado com objetivo de criar os registros de Assinaturas Futuas em Produção, após subida do projeto.
// É importante rodar o batch com volume limitado e aos poucos, para evitar problemas com limites da ORG.
public without sharing class BatchMigracaoDiariasFuturas implements Database.Batchable<sObject> {
    private String query;
    private Integer limite;

    public BatchMigracaoDiariasFuturas(Integer limite) {
        this.limite = limite;
    }

    public BatchMigracaoDiariasFuturas(String query, Integer limite) {
        this.query = query;
        this.limite = limite;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (query == null){
            query = 'SELECT Id,'+
                    ' Id_Multa_Vindi__c,'+
                    ' AssinaturaFutura__c,'+
                    ' DiariasNaoUtilizadas__c,'+
                    ' Name,'+
                    ' QuoteId__c,'+
                    ' UnitPrice_SAP__c,'+
                    ' SBQQ__ProductName__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quantity__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.Control_Account__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.Categoria_SAP__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.IdSAP__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__ListTotal__c,'+
                    ' DiariasUtilizadas__c,'+
                    ' Quant_total_de_prorrogacoes__c,'+
                    ' Quant_total_de_meses_prorrogados__c,'+
                    ' SBQQ__StartDate__c,'+
                    ' SBQQ__EndDate__c,'+
                    ' SBQQ__Contract__c,'+
                    ' SBQQ__QuoteLine__c,'+
                    ' SBQQ__OriginalQuoteLine__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__r.AssinaturaFutura__c,'+
                    ' Valor_do_desconto_por_diaria__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__ListPrice__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__NetPrice__c,'+
                    ' Status__c,'+
                    ' SBQQ__Product__r.IdVindi__c,'+
                    ' SBQQ__Product__r.Name,'+
                    ' SBQQ__Product__r.Control_Account__c,'+
                    ' SBQQ__Product__r.IdSAP__c,'+
                    ' SBQQ__Product__r.Valor_Maximo__c,'+
                    ' SBQQ__Account__c,'+
                    ' SBQQ__Account__r.Name,'+
                    ' SBQQ__Account__r.Email__c,'+
                    ' SBQQ__Account__r.Id_Assinatura_Vindi__c,'+
                    ' SBQQ__Account__r.Id_Vindi__c,'+
                    ' SBQQ__Account__r.Id_SAP__c,'+
                    ' SBQQ__Account__r.Id_SAP_txt__c,'+
                    ' SBQQ__Account__r.Type,'+
                    ' SBQQ__ProductSubscriptionType__c,'+
                    ' SBQQ__Contract__r.Id,'+
                    ' SBQQ__Contract__r.ContractNumber,'+
                    ' SBQQ__Contract__r.ID_Assinatura_SAP__c,'+
                    ' SBQQ__Contract__r.StartDate,'+
                    ' SBQQ__Contract__r.EndDate,'+
                    ' SBQQ__Contract__r.Meses_de_congelamento__c,'+
                    ' SBQQ__Contract__r.Data_inicio_congelamento__c,'+
                    ' SBQQ__Contract__r.Data_do_ultimo_vencimento__c,'+
                    ' SBQQ__Contract__r.Status,'+
                    ' SBQQ__SubscriptionType__c,'+
                    ' SBQQ__RenewalQuantity__c,'+
                    ' SBQQ__RenewedDate__c,'+
                    ' SBQQ__SubscriptionEndDate__c,'+
                    ' SBQQ__SubscriptionStartDate__c,'+
                    ' SBQQ__Quantity__c,'+
                    ' SBQQ__ListPrice__c,'+
                    ' SBQQ__NetPrice__c,'+
                    ' SBQQ__Discount__c,'+
                    ' Valor_Total_Liquido_da_Assinatura__c,'+
                    ' Valor_Total_Bruto_da_Assinatura__c,'+
                    ' Valor_Mensal_da_Assinatura__c,'+
                    ' Multa__c,'+
                    ' SBQQ__QuoteLine__r.CiclosDePagamento__c,'+
                    ' SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,'+
                    ' SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,'+
                    ' SBQQ__QuoteLine__r.Id,'+
                    ' SBQQ__ProductId__c,'+
                    ' SBQQ__Product__r.Categoria_SAP__c,'+
                    ' SBQQ__Product__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__c,'+
                    ' SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__NetTotal__c,'+
                    ' SBQQ__QuoteLine__r.Valor_Mensal__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.IdVindi__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,'+
                    ' CreatedDate,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__Quantity__c,'+
                    ' SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c '+
                    'FROM SBQQ__Subscription__c WHERE SBQQ__SubscriptionType__c = \'Renewable\' AND Status__c = \'Ativo\' AND SBQQ__Account__c != \'00187000003oOgJAAU\' AND SBQQ__EndDate__c > TODAY '+
                    'AND SBQQ__StartDate__c <> null AND SBQQ__RenewalQuantity__c != null AND SBQQ__RenewalQuantity__c > 0 AND AssinaturaFutura__c = null AND '+
                    '( '+
                        ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c = '+ '\'' + QuotePickListsValues.ADICAO_DE_DIARIAS + '\' OR' +
                        ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c = '+ '\'' + QuotePickListsValues.RENOVACAO + '\' OR' +
                        ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c = '+ '\'' + QuotePickListsValues.REATIVACAO + '\' OR' +
                        ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c = '+ '\'' + QuotePickListsValues.RENEWAL + '\' OR' +
                        ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c = '+ '\'' + QuotePickListsValues.ADESAO + '\'' +
                    ') AND SBQQ__Account__r.Type = \'Cliente\' ORDER BY CreatedDate DESC LIMIT ' + limite;
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<SBQQ__Subscription__c> assinaturasLista){
        try {

            Set<Id> contasIds = new Set<Id>();
            Set<Id> quotesIds = new Set<Id>();

            for (SBQQ__Subscription__c sub : assinaturasLista) {

                System.debug('[BatchMigracaoDiariasFuturas] -> [execute] -> [FOR 1] -> sub -> ' + sub);

                contasIds.add(sub.SBQQ__Account__c);
                quotesIds.add(sub.QuoteId__c);

            }
            if(contasIds.size() > 0 && quotesIds.size() > 0){

                List<Contrato_Pai__c> contratosPai = new ContratoPaiRepository().obterPor(new List<Id>(contasIds));
                Map<Id, Contrato_Pai__c> contaContratoPaiMap = preencherMapContratoPai(contratosPai);
                List<SBQQ__Quote__c> cotacoesComInfosDaOportunidade = new QuoteRepository().obterCotacoesComDadosDaOportunidadePor(quotesIds);
                Map<Id, SBQQ__Quote__c> cotacaoMap = preencherMapCotacao(cotacoesComInfosDaOportunidade);

                Id pricebookPadrao = new PricebookRepository().obterPricebookPadrao().Id;

                Map<Id, SBQQ__Quote__c> cotacoesParaCriarMap  = new Map<Id, SBQQ__Quote__c>();
                Map<Id, Opportunity> oportunidadesParaCriarMap  = new Map<Id, Opportunity>();
                Map<Id, SBQQ__QuoteLine__c> linhasParaCriarMap  = new Map<Id, SBQQ__QuoteLine__c>();

                Map<Id, Id> subContaMap = new Map<Id, Id>();

                for (SBQQ__Subscription__c sub : assinaturasLista) {

                    System.debug('[BatchMigracaoDiariasFuturas] -> [execute] -> [FOR 2] -> sub -> ' + sub);

                    if(!cotacoesParaCriarMap.containsKey(sub.SBQQ__Account__c)){
                        Opportunity oportunidade = new Opportunity();
                        oportunidade.AccountId = sub.SBQQ__Account__c;
                        oportunidade.Carencia__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.Carencia__c;
                        oportunidade.CiclosDePagamento__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.CiclosDePagamento__c;
                        oportunidade.CloseDate = Date.today();
                        oportunidade.ContactId = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.ContactId;
                        oportunidade.Data_de_Vencimento__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.Data_de_Vencimento__c;
                        oportunidade.Forma_de_Pagamento__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.Forma_de_Pagamento__c;
                        oportunidade.Name = '(Diárias Futuras) ' + cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.Name;
                        oportunidade.Origem_da_Oportunidade__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.Origem_da_Oportunidade__c;
                        oportunidade.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
                        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.FUTURA;
                        oportunidade.CPF__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.CPF__c;
                        oportunidadesParaCriarMap.put(sub.SBQQ__Account__c, oportunidade);

                        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
                        cotacao.SBQQ__Opportunity2__c = oportunidade.Id;
                        cotacao.SBQQ__PriceBook__c = pricebookPadrao;
                        cotacao.SBQQ__PricebookId__c = pricebookPadrao;
                        cotacao.SBQQ__Primary__c = true;
                        cotacao.SBQQ__StartDate__c = Date.today();
                        cotacao.CotacaoFutura__c = true;
                        cotacao.AssinaturaDeOrigem__c = sub.Id;
                        cotacoesParaCriarMap.put(sub.SBQQ__Account__c, cotacao);
                    }

                    SBQQ__QuoteLine__c linhaDeCotacao = new SBQQ__QuoteLine__c();
                    linhaDeCotacao.SBQQ__Discount__c = 0;
                    linhaDeCotacao.SBQQ__Product__c = sub.SBQQ__ProductId__c;
                    linhaDeCotacao.SBQQ__Quantity__c = sub.SBQQ__RenewalQuantity__c;
                    linhaDeCotacao.SBQQ__Quote__c = cotacoesParaCriarMap.get(sub.SBQQ__Account__c).Id;
                    linhaDeCotacao.SBQQ__PricebookEntryId__c = sub.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c;
                    linhasParaCriarMap.put(sub.Id, linhaDeCotacao);

                    subContaMap.put(sub.Id, sub.SBQQ__Account__c);

                }

                if(oportunidadesParaCriarMap.size() > 0) Database.insert(oportunidadesParaCriarMap.values());

                for (Id accountId : cotacoesParaCriarMap.keySet()) {
                    cotacoesParaCriarMap.get(accountId).SBQQ__Opportunity2__c = oportunidadesParaCriarMap.get(accountId).Id;
                }

                if(cotacoesParaCriarMap.size() > 0) Database.insert(cotacoesParaCriarMap.values());

                for (Id subId : linhasParaCriarMap.keySet()) {

                    linhasParaCriarMap.get(subId).SBQQ__Quote__c = cotacoesParaCriarMap.get(subContaMap.get(subId)).Id;
                }

                if(linhasParaCriarMap.size() > 0) Database.insert(linhasParaCriarMap.values());

                publicarEventoParaAprovarCotacoes(cotacoesParaCriarMap.values());

            }

        }catch(Exception e) {
            System.debug('[BatchMigracaoDiariasFuturas] Exception -> ' + e.getMessage());
            System.debug('[BatchMigracaoDiariasFuturas] StackTrace -> ' + e.getStackTraceString());
            new Log().excecao(e);
        }
    }

    private static Map<Id, Contrato_Pai__c> preencherMapContratoPai(List<Contrato_Pai__c> contratosPai){
        Map<Id, Contrato_Pai__c> contaContratoPaiMap = new Map<Id, Contrato_Pai__c>();

        for (Contrato_Pai__c contrato : contratosPai) {
            contaContratoPaiMap.put(contrato.Conta__c, contrato);
        }

        return contaContratoPaiMap;
    }

    private static Map<Id, SBQQ__Quote__c> preencherMapCotacao(List<SBQQ__Quote__c> cotacoesComInfosDaOportunidade){
        Map<Id, SBQQ__Quote__c> cotacaoMap = new Map<Id, SBQQ__Quote__c>();

        for (SBQQ__Quote__c cotacao : cotacoesComInfosDaOportunidade) {
            cotacaoMap.put(cotacao.Id, cotacao);
        }

        return cotacaoMap;
    }

    public void publicarEventoParaAprovarCotacoes(List<SBQQ__Quote__c> cotacoes) {

        System.debug('<<<[BatchMigracaoDiariasFuturas] -> [publicarEventoParaAprovarCotacoes]>>>');
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();

        for (SBQQ__Quote__c cotacao : cotacoes) {
            Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
            event.Cotacao_ID__c = cotacao.Id;

            Database.SaveResult saveResult = EventBus.publish(event);
            saveResults.add(saveResult);
        }

        for (Database.SaveResult resultado : saveResults) { 
            if (!resultado.isSuccess()) {
                for (Database.Error erro : resultado.getErrors()) {
                    System.debug('<<< Ocorreu um erro ao públicar o evento >>> ' + erro.getMessage());
                }
            }else {
                System.debug('<<<EVENTO PUBLICADO COM SUCESSO!>>>');
            }
        }
    }

    public void finish(Database.BatchableContext bc) {}
}
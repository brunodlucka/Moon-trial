public without sharing class OrquestradorDiariasFuturasUseCase {

    List<SBQQ__Subscription__c> newRecordList;
    Map<Id, SBQQ__Subscription__c> oldRecordMap;
    List<SBQQ__Quote__c> newQuoteList;
    Map<Id, SBQQ__Quote__c> oldQuoteMap;

    List<Id> subsParaProcessar;

    public OrquestradorDiariasFuturasUseCase(){}

    public OrquestradorDiariasFuturasUseCase(List<SBQQ__Subscription__c> newRecordList) {
        this.newRecordList = newRecordList;
        tratarSubFutura();
    }

    public OrquestradorDiariasFuturasUseCase(List<SBQQ__Subscription__c> newRecordList, Map<Id, SBQQ__Subscription__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
    }

    public OrquestradorDiariasFuturasUseCase(List<SBQQ__Quote__c> newQuoteList, Map<Id, SBQQ__Quote__c> oldQuoteMap) {
        this.newQuoteList = newQuoteList;
        this.oldQuoteMap = oldQuoteMap;
    }

    public void iniciar() {

        try {
            List<Id> subsParaProcessar = new List<Id>();
            List<SBQQ__Subscription__c> assinaturasParaAtualizar  = new List<SBQQ__Subscription__c>();

            for(SBQQ__Subscription__c sub : this.newRecordList) {

                System.debug('[OrquestradorDiariasFuturasUseCase] -> [iniciar] -> sub -> ' + sub);

                if(assinaturaRenovavel(sub)){

                    System.debug('[OrquestradorDiariasFuturasUseCase] -> [iniciar] -> sub -> [IF Assinatura Renovável]');

                    subsParaProcessar.add(sub.Id);

                }else {
                    if(assinaturaFutura(sub) && sub.AssinaturaVigente__c != null){
                        
                        SBQQ__Subscription__c assinaturaParaAtualizar = new SBQQ__Subscription__c();
                        assinaturaParaAtualizar.Id = sub.AssinaturaVigente__c;
                        assinaturaParaAtualizar.AssinaturaFutura__c = sub.Id;
                        assinaturasParaAtualizar.add(assinaturaParaAtualizar);
                    }
                }
            }

            if(subsParaProcessar.size() > 0){
                processarSubs(subsParaProcessar);
            } 
            if(assinaturasParaAtualizar.size() > 0) update assinaturasParaAtualizar;
            

        } catch (Exception ex) {
            System.debug('OrquestradorDiariasFuturasUseCase [CATCH] --> ' + ex.getMessage());
            System.debug('--> ' + ex.getStackTraceString());
            new Log().excecao(ex);
        }
        
    }

    public void executar() {

        try {

            List<Opportunity> oportunidadesParaAtualizar = new List<Opportunity>();

            for (SBQQ__Quote__c quote : newQuoteList) {
                if (aprovouCotacaoFutura(quote)) oportunidadesParaAtualizar.add(ganharOportunidade(quote));
            }

            if(oportunidadesParaAtualizar.size() > 0) update oportunidadesParaAtualizar;
            

        }catch(Exception e) {
            new Log().excecao(e);
        }
    }

    private Boolean aprovouCotacaoFutura(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.APROVADA 
            && quote.SBQQ__Type__c == QuotePickListsValues.ADICAO_DE_DIARIAS
            && quote.CotacaoFutura__c == true
            && this.oldQuoteMap.get(quote.Id).SBQQ__Status__c == QuotePickListsValues.DRAFT;
    }

    @TestVisible
    private Opportunity ganharOportunidade(SBQQ__Quote__c quote) {

        Opportunity oportunidade = new Opportunity();
        oportunidade.Id = quote.SBQQ__Opportunity2__c;
        oportunidade.Amount = quote.SBQQ__NetAmount__c;
        oportunidade.Bypass_Validacao__c = true;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
        oportunidade.SBQQ__Contracted__c = true;

        return oportunidade;
    }

    private static void processarSubs(List<Id> subsIds){

        List<SBQQ__Subscription__c> subsParaProcessar = new SubscriptionRepository().obterPorId(subsIds);
        List<SBQQ__Subscription__c> subsAdesao = new List<SBQQ__Subscription__c>();

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> subsIds -> ' + subsIds);
        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> subsParaProcessar -> ' + subsParaProcessar);

        for (SBQQ__Subscription__c sub : subsParaProcessar) {

            if(tipoDeCotacaoValida(sub)){
                System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tipoDeCotacaoValida]');
                subsAdesao.add(sub);
            }
            
        }

        if(subsAdesao.size() > 0) tratarSubsAdesao(subsAdesao);

    }

    private static Boolean tipoDeCotacaoValida(SBQQ__Subscription__c sub){

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [tipoDeCotacaoValida] -> sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c ' + sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c);

        return (
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.ANTECIPACAO_RENOVACAO ||
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.ADICAO_DE_DIARIAS ||
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.RENOVACAO ||
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.REATIVACAO ||
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.RENEWAL ||
                sub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.ADESAO
               );
    }

    private static void tratarSubsAdesao(List<SBQQ__Subscription__c> subsParaProcessar){

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> ' + subsParaProcessar);

        Set<Id> contasIds = new Set<Id>();
        Set<Id> quotesIds = new Set<Id>();
        Set<Id> assinaturasFuturasExistentesIds = new Set<Id>();
        Map<String, SBQQ__Subscription__c> subVigenteFuturaMap = new Map<String, SBQQ__Subscription__c>();

        List<SBQQ__Subscription__c> subsParaCriar     = new List<SBQQ__Subscription__c>();
        List<SBQQ__Subscription__c> subsParaAtualizar = new List<SBQQ__Subscription__c>();
        List<Contract> contratosParaAtualizar         = new List<Contract>();
        List<Opportunity> oportunidadesParaCriar      = new List<Opportunity>();
        List<SBQQ__Quote__c> cotacoesParaCriar        = new List<SBQQ__Quote__c>();
        List<SBQQ__QuoteLine__c> linhasParaCriar      = new List<SBQQ__QuoteLine__c>();

        Map<Id, Opportunity> oportunidadesParaCriarMap  = new Map<Id, Opportunity>();
        Map<Id, SBQQ__Quote__c> cotacoesParaCriarMap  = new Map<Id, SBQQ__Quote__c>();
        Map<Id, SBQQ__Quote__c> cotacoesParaLinhasMap  = new Map<Id, SBQQ__Quote__c>();
        Map<Id, SBQQ__QuoteLine__c> linhasParaCriarMap  = new Map<Id, SBQQ__QuoteLine__c>();
        Map<Id, Id> subContaMap = new Map<Id, Id>();
        List<RedistribuirAtivosFuturos__e> reditribuirAtivosList = new List<RedistribuirAtivosFuturos__e>();

        for (SBQQ__Subscription__c sub : subsParaProcessar) {
            contasIds.add(sub.SBQQ__Account__c);
            quotesIds.add(sub.QuoteId__c);

            System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR] -> ' + sub);
            System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR]2 -> ' + sub.SBQQ__OriginalQuoteLine__r?.SBQQ__RenewedSubscription__r?.AssinaturaFutura__c);

            if(sub.SBQQ__OriginalQuoteLine__r?.SBQQ__RenewedSubscription__r?.AssinaturaFutura__c != null){
                assinaturasFuturasExistentesIds.add(sub.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__r?.AssinaturaFutura__c);
            }
        }

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [assinaturasFuturasExistentesIds] -> ' + assinaturasFuturasExistentesIds);

        List<SBQQ__Subscription__c> assinaturasFuturasExistentes = new SubscriptionRepository().obterAssinaturasFuturasPor(assinaturasFuturasExistentesIds);
        List<Contrato_Pai__c> contratosPai = new ContratoPaiRepository().obterPor(new List<Id>(contasIds));
        Map<Id, Contrato_Pai__c> contaContratoPaiMap = preencherMapContratoPai(contratosPai);
        List<SBQQ__Quote__c> cotacoesComInfosDaOportunidade = new QuoteRepository().obterCotacoesComDadosDaOportunidadePor(quotesIds);
        Map<Id, SBQQ__Quote__c> cotacaoMap = preencherMapCotacao(cotacoesComInfosDaOportunidade);

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [assinaturasFuturasExistentes] -> ' + assinaturasFuturasExistentes);

        Id pricebookPadrao = new PricebookRepository().obterPricebookPadrao().Id;

        for (SBQQ__Subscription__c sub : assinaturasFuturasExistentes) {

            System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR DOIS] sub.AssinaturaVigente__c -> ' + sub.AssinaturaVigente__c);

            String subVigente = sub.AssinaturaVigente__c;
            subVigenteFuturaMap.put(subVigente, sub);
        }

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> subVigenteFuturaMap -> ' + subVigenteFuturaMap);

        for (SBQQ__Subscription__c sub : subsParaProcessar) {

            String assinaturaRenovada = sub.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c;

            System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR TRES] -> assinaturaRenovada -> ' + assinaturaRenovada);
            System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR TRES] -> subVigenteFuturaMap.containsKey(assinaturaRenovada) -> ' + subVigenteFuturaMap.containsKey(assinaturaRenovada));

            if (assinaturaRenovada != null && subVigenteFuturaMap.containsKey(assinaturaRenovada)) {

                SBQQ__Subscription__c subFutura = new SBQQ__Subscription__c(Id = subVigenteFuturaMap.get(assinaturaRenovada).Id);
                subFutura.SBQQ__SubscriptionStartDate__c = sub.SBQQ__EndDate__c.addDays(1);
                subFutura.SBQQ__SubscriptionEndDate__c = subFutura.SBQQ__SubscriptionStartDate__c.addYears(1).addDays(-1);
                subFutura.AssinaturaVigente__c = sub.Id;
                subsParaAtualizar.add(subFutura);

                System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> [FOR TRES] -> IF subFutura -> ' + subFutura);

                subsParaAtualizar.add(new SBQQ__Subscription__c(Id = sub.Id, AssinaturaFutura__c = subFutura.Id));

                Contract contratoParaAtualizar = new Contract(Id = subVigenteFuturaMap.get(assinaturaRenovada).SBQQ__Contract__c);
                contratoParaAtualizar.StartDate = subFutura.SBQQ__SubscriptionStartDate__c;
                contratosParaAtualizar.add(contratoParaAtualizar);
                
                RedistribuirAtivosFuturos__e ativosEvento = new RedistribuirAtivosFuturos__e();
                ativosEvento.AssinaturaAtualId__c = sub.Id;
                ativosEvento.AssinaturaFuturaId__c = subFutura.Id;
                ativosEvento.NovaDataInicio__c = subFutura.SBQQ__SubscriptionStartDate__c;
                ativosEvento.NovaDataFim__c = subFutura.SBQQ__SubscriptionEndDate__c;
                reditribuirAtivosList.add(ativosEvento);

            }else {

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
                    oportunidade.CPF__c = cotacaoMap.get(sub.QuoteId__c).SBQQ__Opportunity2__r.CPF__c;
                    oportunidade.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
                    oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.FUTURA;
                    oportunidadesParaCriarMap.put(sub.SBQQ__Account__c, oportunidade);

                    SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
                    cotacao.SBQQ__Opportunity2__c = oportunidade.Id;
                    cotacao.SBQQ__PriceBook__c = pricebookPadrao;
                    cotacao.SBQQ__PricebookId__c = pricebookPadrao;
                    cotacao.SBQQ__Primary__c = true;
                    cotacao.SBQQ__StartDate__c = Date.today();
                    cotacao.CotacaoFutura__c = true;
<<<<<<< HEAD
                    cotacao.AssinaturaDeOrigem__c = sub.Id;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    cotacoesParaCriarMap.put(sub.SBQQ__Account__c, cotacao);
                }

                SBQQ__QuoteLine__c linhaDeCotacao = new SBQQ__QuoteLine__c();
                linhaDeCotacao.SBQQ__Discount__c = 0;
                linhaDeCotacao.SBQQ__Product__c = sub.SBQQ__ProductId__c;
                linhaDeCotacao.SBQQ__Quantity__c = sub.SBQQ__RenewalQuantity__c;
                linhaDeCotacao.SBQQ__Quote__c = cotacoesParaCriarMap.get(sub.SBQQ__Account__c).Id;
                linhaDeCotacao.SBQQ__PricebookEntryId__c = sub.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c;
<<<<<<< HEAD
=======
                linhaDeCotacao.AssinaturaDeOrigem__c = sub.Id;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                linhasParaCriarMap.put(sub.Id, linhaDeCotacao);

                subContaMap.put(sub.Id, sub.SBQQ__Account__c);
                
            }
        }

        System.debug('[OrquestradorDiariasFuturasUseCase] -> [processarSubs] -> [tratarSubsAdesao] -> subsParaAtualizar -> ' + subsParaAtualizar);

        if(subsParaAtualizar.size() > 0)      update subsParaAtualizar;
        if(contratosParaAtualizar.size() > 0) update contratosParaAtualizar;
        if(oportunidadesParaCriarMap.size() > 0) insert oportunidadesParaCriarMap.values();

        for (Id accountId : cotacoesParaCriarMap.keySet()) {
            cotacoesParaCriarMap.get(accountId).SBQQ__Opportunity2__c = oportunidadesParaCriarMap.get(accountId).Id;
        }

        if(cotacoesParaCriarMap.size() > 0) insert cotacoesParaCriarMap.values();

        for (Id subId : linhasParaCriarMap.keySet()) {

            linhasParaCriarMap.get(subId).SBQQ__Quote__c = cotacoesParaCriarMap.get(subContaMap.get(subId)).Id;
        }

        if(linhasParaCriarMap.size() > 0) insert linhasParaCriarMap.values();

        System.enqueueJob(new publicarEventosQueueable(cotacoesParaCriarMap.values(), reditribuirAtivosList));

    }

    private static Map<Id, SBQQ__Quote__c> preencherMapCotacao(List<SBQQ__Quote__c> cotacoesComInfosDaOportunidade){
        Map<Id, SBQQ__Quote__c> cotacaoMap = new Map<Id, SBQQ__Quote__c>();

        for (SBQQ__Quote__c cotacao : cotacoesComInfosDaOportunidade) {
            cotacaoMap.put(cotacao.Id, cotacao);
        }

        return cotacaoMap;
    }

    private static Map<Id, Contrato_Pai__c> preencherMapContratoPai(List<Contrato_Pai__c> contratosPai){
        Map<Id, Contrato_Pai__c> contaContratoPaiMap = new Map<Id, Contrato_Pai__c>();

        for (Contrato_Pai__c contrato : contratosPai) {
            contaContratoPaiMap.put(contrato.Conta__c, contrato);
        }

        return contaContratoPaiMap;
    }

    private Boolean assinaturaRenovavel(SBQQ__Subscription__c sub){
        return sub.SBQQ__SubscriptionType__c == SubscriptionPickListsValues.RENEWABLE && 
               sub.Status__c != SubscriptionPickListsValues.FUTURA;
    }
    private Boolean assinaturaFutura(SBQQ__Subscription__c sub){
        return sub.Status__c == SubscriptionPickListsValues.FUTURA;
    }

    private void tratarSubFutura(){

        Set<Id> quoteLineIds = new Set<Id>();
        Map<Id, SBQQ__QuoteLine__c> linhaCotacaoFutura = new Map<Id, SBQQ__QuoteLine__c>();

        for (SBQQ__Subscription__c sub : this.newRecordList) {
            quoteLineIds.add(sub.SBQQ__QuoteLine__c);
        }

        List<SBQQ__QuoteLine__c> linhas = new QuoteLineRepository().obterPorIds(quoteLineIds);

        for (SBQQ__QuoteLine__c linha : linhas) {
            if(linha.SBQQ__Quote__r?.CotacaoFutura__c){
                linhaCotacaoFutura.put(linha.Id, linha);
            }
        }

        if(linhaCotacaoFutura.size() > 0){

            Map<Id, Contract> contratosParaAtualizarMap  = new Map<Id, Contract>();

            for (SBQQ__Subscription__c sub : this.newRecordList) {
                if(linhaCotacaoFutura.containsKey(sub.SBQQ__QuoteLine__c)){

<<<<<<< HEAD
                    Id assinaturaDeOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__c;

                    //Date startDateAssinaturaOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__r?.SBQQ__StartDate__c;
                    Date endDateAssinaturaOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__r?.SBQQ__EndDate__c;
=======
                    Id assinaturaDeOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).AssinaturaDeOrigem__c;

                    //Date startDateAssinaturaOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__r?.SBQQ__StartDate__c;
                    Date endDateAssinaturaOrigem = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).AssinaturaDeOrigem__r?.SBQQ__EndDate__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

                    Date startDateFutura = endDateAssinaturaOrigem != null ? endDateAssinaturaOrigem.addDays(1) : sub.SBQQ__StartDate__c.addYears(1);
                    Date endDateFutura = endDateAssinaturaOrigem != null ? endDateAssinaturaOrigem.addYears(1) : sub.SBQQ__EndDate__c.addYears(1);

                    sub.Status__c = SubscriptionPickListsValues.FUTURA;
                    sub.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
                    sub.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
                    sub.SBQQ__SubscriptionStartDate__c = startDateFutura;
                    sub.SBQQ__SubscriptionEndDate__c = endDateFutura;
                    sub.AssinaturaVigente__c = assinaturaDeOrigem;
<<<<<<< HEAD
                    sub.SBQQ__ListPrice__c = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__r?.SBQQ__ListPrice__c;
                    sub.SBQQ__NetPrice__c = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).SBQQ__Quote__r?.AssinaturaDeOrigem__r?.SBQQ__NetPrice__c;
=======
                    sub.SBQQ__ListPrice__c = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).AssinaturaDeOrigem__r?.SBQQ__ListPrice__c;
                    sub.SBQQ__NetPrice__c = linhaCotacaoFutura.get(sub.SBQQ__QuoteLine__c).AssinaturaDeOrigem__r?.SBQQ__NetPrice__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

                    if(!contratosParaAtualizarMap.containsKey(sub.SBQQ__Contract__c)){
                        Contract contratoParaAtualizar = new Contract();
                        contratoParaAtualizar.Id = sub.SBQQ__Contract__c;
                        contratoParaAtualizar.StartDate = sub.SBQQ__SubscriptionStartDate__c;

                        contratosParaAtualizarMap.put(sub.SBQQ__Contract__c, contratoParaAtualizar);
                    }
                    
                }
            }

            if(contratosParaAtualizarMap.size() > 0){
                update contratosParaAtualizarMap.values();
            }
        }
    }

    public class publicarEventosQueueable implements Queueable {

        List<SBQQ__Quote__c> cotacoesParaEvento = new List<SBQQ__Quote__c>();
        List<RedistribuirAtivosFuturos__e> reditribuirAtivosEventos = new List<RedistribuirAtivosFuturos__e>();

        public publicarEventosQueueable(List<SBQQ__Quote__c> cotacoes, List<RedistribuirAtivosFuturos__e> reditribuirAtivosList){
            cotacoesParaEvento = cotacoes;
            reditribuirAtivosEventos = reditribuirAtivosList;
        }

        public void execute(QueueableContext context) {

            List<Aprovar_cotacao_Event__e> aprovarCotacaoEventos = new List<Aprovar_cotacao_Event__e>();

            for (SBQQ__Quote__c cotacao : cotacoesParaEvento) {
                Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
                event.Cotacao_ID__c = cotacao.Id;
                aprovarCotacaoEventos.add(event);
            }
            
            EventBus.publish(aprovarCotacaoEventos);
            EventBus.publish(reditribuirAtivosEventos);
        }
    }

}
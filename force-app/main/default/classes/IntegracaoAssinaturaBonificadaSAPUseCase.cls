public without sharing class IntegracaoAssinaturaBonificadaSAPUseCase implements Queueable, Finalizer, Database.AllowsCallouts  {

    List<Case> casos;
    Map<Id, Case> casosAntigosMap;
    public final String BONIFICACAO = 'Bonificação de Diárias';

    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000535';
    private static final String COSTING_CODE = '11212200';

    private Set<Id> assinaturasIds;
    private List<SBQQ__QuoteLine__c> linhasParaAtualizar;
    
    public IntegracaoAssinaturaBonificadaSAPUseCase(Set<Id> assinaturasIds) {
        this.assinaturasIds = assinaturasIds;
    }
    
    public IntegracaoAssinaturaBonificadaSAPUseCase(List<Case> casos, Map<Id, Case> casosAntigosMap) {
    	this.casos = casos;
        this.casosAntigosMap = casosAntigosMap;
    }

    public void executar() {

        Set<Id> assinaturasIds = new Set<Id>();

        for (Case caso : casos) {
            if(assinaturaBonificadaCriada(caso)){
                assinaturasIds.add(caso.Assinatura_Gerada__c);
            }
        }

        if(assinaturasIds.size() > 0) System.enqueueJob(new IntegracaoAssinaturaBonificadaSAPUseCase(assinaturasIds));
    }

    public void execute(QueueableContext context) {
        criarParcelaoSAP(this.assinaturasIds);
        System.attachFinalizer(this);
    }

    public void criarParcelaoSAP(Set<Id> assinaturasIds){

        linhasParaAtualizar = new List<SBQQ__QuoteLine__c>();

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log, token);

        SubscriptionRepository subscriptionRepo = new SubscriptionRepository();
        AssetRepository ativosRepo = new AssetRepository();

        List<SBQQ__Subscription__c> assinaturas = subscriptionRepo.obterPorId(assinaturasIds);
        List<Asset> ativos = ativosRepo.obterPor(new List<Id>(assinaturasIds));

        Map<Id, List<Asset>> assinaturaAtivosMap = new Map<Id, List<Asset>>();

        try {
            for (Asset ativo : ativos) {
                if(assinaturaAtivosMap.containsKey(ativo.SBQQ__CurrentSubscription__c)){
                    assinaturaAtivosMap.get(ativo.SBQQ__CurrentSubscription__c).add(ativo);
                }else {
                    assinaturaAtivosMap.put(ativo.SBQQ__CurrentSubscription__c, new List<Asset>{ativo});
                }
            }
    
            for (SBQQ__Subscription__c assinatura : assinaturas) {

                ParcelaSAPCallout.Parcela parcela = parcelaSAPCallout.criarParcela(montarParcela(assinatura, assinaturaAtivosMap.get(assinatura.Id).size()));

                if(parcela.criada()){

                    SBQQ__QuoteLine__c linhaParaAtualizar = new SBQQ__QuoteLine__c(Id = assinatura.SBQQ__QuoteLine__c);
                    linhaParaAtualizar.DocEntry__c = parcela.DocEntry;
                    linhaParaAtualizar.DocNum__c   = parcela.DocNum;
                    linhaParaAtualizar.TransNum__c = parcela.TransNum;

                    linhasParaAtualizar.add(linhaParaAtualizar);
                }
            }

        } catch (Exception ex) {
            System.debug('ex.getMessage() --> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() --> ' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
        } finally {
            log.salvar();
        }

    }

    private ParcelaSAPCallout.Parcela montarParcela(SBQQ__Subscription__c sub, Integer quantidade) {

        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        String usageBonificado = String.valueOf(usagesSAP.PedidoDeVendaBonificacao__c.intValue());

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.CardCode       = sub.SBQQ__Account__r.Id_SAP_txt__c ?? sub.SBQQ__Account__r.Id_SAP__c;
        parcela.DocType        = DOC_TYPE;
        parcela.DocDate        = String.valueOf(Date.today());
        parcela.DocDueDate     = String.valueOf(sub.SBQQ__EndDate__c);
        parcela.NumAtCard      = sub.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceCode   = SEQUENCECODE;
        parcela.SequenceSerial = sub.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments       = montarComentario(sub);
        parcela.ControlAccount = String.valueOf(sub.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode           = ITEMCODE;
        item.Quantity           = quantidade;
        item.UnitPrice          = sub.SBQQ__ListPrice__c;
        item.Usage              = usageBonificado;
        item.U_Category         = sub.SBQQ__Product__r.Categoria_SAP__c;
        item.AgreementNo        = '';
        item.U_TypeId           = UM;
        item.CostingCode        = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        return parcela;
    }

    public String montarComentario(SBQQ__Subscription__c sub) {
        Datetime startDate = sub.SBQQ__Contract__r.startDate;
        Datetime endDate = sub.SBQQ__Contract__r.endDate;

        return String.format('Contrato filho {0} (Bonificação). Validade de {1} à {2}', new List<String> {
            sub.SBQQ__Contract__r.ContractNumber,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    private Boolean assinaturaBonificadaCriada(Case caso){
        return caso.Assinatura_Gerada__c != null && this.casosAntigosMap.get(caso.Id).Assinatura_Gerada__c == null && caso.Assunto_do_Caso__c == BONIFICACAO && caso.BonificacaoDeDiariasAprovada__c;
    }

    public void execute(System.FinalizerContext context){

        QuoteLineRepository quoteLineRepo = new QuoteLineRepository();

        try {

            System.debug('linhasParaAtualizar --> ' + linhasParaAtualizar);

            if(linhasParaAtualizar.size() > 0) quoteLineRepo.atualizar(linhasParaAtualizar);
        } catch (Exception ex) {

            System.debug('ex.getMessage() --> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() --> ' + ex.getStackTraceString());

            new Log().excecao(ex);
        }
        
    }
}
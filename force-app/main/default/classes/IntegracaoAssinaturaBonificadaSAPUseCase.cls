//IntegracaoAssinaturaBonificadaSAPTest
public without sharing class IntegracaoAssinaturaBonificadaSAPUseCase implements Queueable, Finalizer, Database.AllowsCallouts {
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
    ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');

    List<Case> casos;
    Map<Id, Case> casosAntigosMap;
    public final String BONIFICACAO = 'Bonificação de Diárias';

    private Map<Id, Case> centroDeCustoPorAssinaturaMap;
    private List<SBQQ__QuoteLine__c> linhasParaAtualizar;
    Integer contadorReagendamentos;

    public IntegracaoAssinaturaBonificadaSAPUseCase(Map<Id, Case> centroDeCustoPorAssinaturaMap, Integer contadorReagendamentos) {
        this.centroDeCustoPorAssinaturaMap = centroDeCustoPorAssinaturaMap;
        this.contadorReagendamentos = contadorReagendamentos;
    }
    
    public IntegracaoAssinaturaBonificadaSAPUseCase(List<Case> casos, Map<Id, Case> casosAntigosMap) {
    	this.casos = casos;
        this.casosAntigosMap = casosAntigosMap;
    }

    public void executar() {

        Map<Id, Case> centroDeCustoPorAssinaturaMap = new Map<Id, Case>();

        for (Case caso : casos) {
            if(assinaturaBonificadaCriada(caso)){
                centroDeCustoPorAssinaturaMap.put(caso.Assinatura_Gerada__c, caso);
            }
        }
        
        if(centroDeCustoPorAssinaturaMap.size() > 0) System.enqueueJob(new IntegracaoAssinaturaBonificadaSAPUseCase(centroDeCustoPorAssinaturaMap, 0));
    }

    public void execute(QueueableContext context) {
        criarParcelaoSAP(this.centroDeCustoPorAssinaturaMap);
        System.attachFinalizer(this);
    }

    public void criarParcelaoSAP(Map<Id, Case> centroDeCustoPorAssinaturaMap){

        Set<Id> assinaturasIds = centroDeCustoPorAssinaturaMap.keySet();
        linhasParaAtualizar = new List<SBQQ__QuoteLine__c>();

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log, token);

        SubscriptionRepository subscriptionRepo = new SubscriptionRepository();
        AssetRepository ativosRepo = new AssetRepository();

        List<SBQQ__Subscription__c> assinaturas = subscriptionRepo.obterPorId(assinaturasIds);

        if (!contratosGuardaChuvaCriados(assinaturas)) {
            reagendarIntegracao(centroDeCustoPorAssinaturaMap);
        } else {
            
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

    }

    public void reagendarIntegracao(Map<Id, Case> centroDeCustoPorAssinaturaMap){
        try {

            if(this.contadorReagendamentos != null && this.contadorReagendamentos <= 3){

                Datetime dt = this.contadorReagendamentos <= 1 ? Datetime.now().addMinutes(5) : Datetime.now().addMinutes(30);

                String cron = '0 ' 
                    + dt.minute() + ' ' 
                    + dt.hour() + ' ' 
                    + dt.day() + ' ' 
                    + dt.month() + ' ? ' 
                    + dt.year();

                System.schedule(
                    'ReagendarIntegracaoBonificadaScheduler_' + dt.getTime(),
                    cron,
                    new ReagendarIntegracaoBonificadaScheduler(centroDeCustoPorAssinaturaMap, this.contadorReagendamentos)
                );
            }
            
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
        
    }

    private ParcelaSAPCallout.Parcela montarParcela(SBQQ__Subscription__c sub, Integer quantidade) {
        String usageBonificado = String.valueOf(usagesSAP.PedidoDeVendaBonificacao__c.intValue());

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode       = sub.SBQQ__Account__r.Id_SAP_txt__c ?? sub.SBQQ__Account__r.Id_SAP__c;
        parcela.DocDate        = String.valueOf(Date.today());
        parcela.DocDueDate     = String.valueOf(sub.SBQQ__EndDate__c);
        parcela.NumAtCard      = sub.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceSerial = sub.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments       = montarComentario(sub);
        parcela.ControlAccount = formatarControlAccount(String.valueOf(sub.SBQQ__Product__r.Control_Account__c));

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode           = codeSAP.ItemBonificadoItemCode__c;
        item.Quantity           = quantidade;
        item.UnitPrice          = sub.SBQQ__ListPrice__c;
        item.Usage              = usageBonificado;
        item.CostingCode2       = sub.SBQQ__Product__r.Categoria_SAP__c;
        item.AgreementNo        = sub.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.U_TypeId           = '1';
        item.CostingCode        = popularCostingCode(sub.Id);
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        return parcela;
    }

    private String formatarControlAccount(String controlAccount){

        String controlAccountFormatada;

        if (controlAccount != null && controlAccount.length() >= 9) {
            String parte1 = controlAccount.substring(0, 1);
            String parte2 = controlAccount.substring(1, 3);
            String parte3 = controlAccount.substring(3, 5);
            String parte4 = controlAccount.substring(5, 7);
            String parte5 = controlAccount.substring(7, 9);
            
            controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
        }

        return controlAccountFormatada;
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

    private Boolean contratosGuardaChuvaCriados(List<SBQQ__Subscription__c> assinaturas) {

        for (SBQQ__Subscription__c assinatura : assinaturas) {

            if (assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c != null) {
                continue;
            } else {
                return false;
            }
        }

        return true;
    }

    private String popularCostingCode(Id assinaturaId) {

        String centroDeCusto = this.centroDeCustoPorAssinaturaMap.get(assinaturaId).Centro_de_Custo__c;
        String motivoDaBonificacao = this.centroDeCustoPorAssinaturaMap.get(assinaturaId).MotivoDaBonificacao__c;
        String costingCode;

        if (motivoDaBonificacao == CasePickListsValues.BONIFICADAS_PROMOCAO || motivoDaBonificacao == CasePickListsValues.BONIFICADAS_INDICACAO || centroDeCusto == 'GVE') {
            costingCode = codeSAP.VendaInternaCostingCode__c;
        } else if (motivoDaBonificacao == CasePickListsValues.BONIFICADAS_RETENCAO || centroDeCusto == 'GRC') {
            costingCode = codeSAP.RetencaoCostingCode__c;
        } else if (centroDeCusto == 'GMK') {
            costingCode = codeSAP.AquisicaoDeClienteCostingCode__c;
        } else {
            costingCode = codeSAP.VendaCostingCode__c;
        }

        return costingCode;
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
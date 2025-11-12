/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 09/02/2022
 */
public class  AssinaturaParaRenovacaoUseCase {
    private SBQQ__Subscription__c assinaturaAtual;
    private SBQQ__Subscription__c assinaturaNova;
    private String tipoOperacao;
    private List<SBQQ__Subscription__c> assinaturasAAtualizar;
    private Decimal multaNaoCompensatoria;
    private Decimal multaPermanenciaMinima;
    private Decimal credito;
    private String idCaso;
    private Integer diariasAlteradas;
    private SubscriptionRepository assinaturaRepo;
    private CaseRepository casoRepo;
    private ContractRepository contratoRepo;
    private static final String ASSINATURA_ATUAL = 'Assinatura Atual';
    private static final String ASSINATURA_UPGRADE_DOWNGRADE = 'Assinatura Upgrade/Downgrade';

    public AssinaturaParaRenovacaoUseCase(SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c assinaturaNova,String tipoOperacao, Decimal multaNaoCompensatoria, Decimal multaPermanenciaMinima, Decimal credito, String idCaso, Integer diariasAlteradas) {
        this.tipoOperacao = tipoOperacao;
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaNova = assinaturaNova;
        this.assinaturasAAtualizar = new List<SBQQ__Subscription__c>();
        this.multaNaoCompensatoria = multaNaoCompensatoria;
        this.multaPermanenciaMinima = multaPermanenciaMinima;
        this.credito = credito;
        this.idCaso = idCaso;
        this.diariasAlteradas = diariasAlteradas;
        this.assinaturaRepo = new SubscriptionRepository();
        this.casoRepo = new CaseRepository();
        this.contratoRepo = new ContractRepository();
    }

    public AssinaturaParaRenovacaoUseCase(SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c assinaturaNova, Opportunity oportunidadadeUpgrade) {
        this.tipoOperacao = oportunidadadeUpgrade.Assinatura_Para_Renovacao_Escolhida__c;
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaNova = assinaturaNova;
        this.assinaturasAAtualizar = new List<SBQQ__Subscription__c>();
        this.multaNaoCompensatoria = 0.0;
        this.multaPermanenciaMinima = 0.0;
        this.credito = oportunidadadeUpgrade.Credito_de_Upgrade__c;
        this.idCaso = oportunidadadeUpgrade.Caso_de_Upgrade__c;
        this.diariasAlteradas = assinaturaNova.SBQQ__Quantity__c.intValue();
        this.assinaturaRepo = new SubscriptionRepository();
        this.casoRepo = new CaseRepository();
        this.contratoRepo = new ContractRepository();
    }

    public void executar() {
        Contract contrato = contratoRepo.obterPor(assinaturaAtual.SBQQ__Contract__c);
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        contratoRepo.Atualizar(contrato);

        Decimal quantidadeRenovacao = 0;

        Case casoManutencaoBaseadoNaAssinaturaAtual = this.casoRepo.obterCasoRelacionadoPelaAssinaturaGerada(assinaturaAtual.Id);
        while (casoManutencaoBaseadoNaAssinaturaAtual != null) {
            if (quantidadeRenovacao == 0) {
                if (casoManutencaoBaseadoNaAssinaturaAtual.Assinatura_Gerada__r.SBQQ__RenewalQuantity__c > 0)
                    quantidadeRenovacao = casoManutencaoBaseadoNaAssinaturaAtual.Assinatura_Gerada__r.SBQQ__RenewalQuantity__c;
                else if (casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__r.SBQQ__RenewalQuantity__c > 0)
                    quantidadeRenovacao = casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__r.SBQQ__RenewalQuantity__c;
            }

            assinaturasAAtualizar.add(new SBQQ__Subscription__c(
                                            Id = casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c,
                                            SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME,
                                            SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME,
                                            SBQQ__RenewalQuantity__c = 0
                                        )
            );

            casoManutencaoBaseadoNaAssinaturaAtual = this.casoRepo.obterCasoRelacionadoPelaAssinaturaGerada(casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c);
        }

        if (quantidadeRenovacao == 0) quantidadeRenovacao = assinaturaAtual.SBQQ__RenewalQuantity__c;

        if(escolheuAssinaturaAtual()) {
            assinaturaAtual.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinaturaAtual.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinaturaAtual.SBQQ__RenewalQuantity__c = quantidadeRenovacao;

            assinaturaNova.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaNova.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaNova.SBQQ__RenewalQuantity__c = 0;

        }else if(escolheuAssinaturaUpgradeDowngrade()) {
            assinaturaAtual.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaAtual.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaAtual.SBQQ__RenewalQuantity__c = 0;

            assinaturaNova.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinaturaNova.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinaturaNova.SBQQ__RenewalQuantity__c = quantidadeRenovacao;

            if(assinaturaAtual.AssinaturaFutura__c != null){
                assinaturaNova.AssinaturaFutura__c = assinaturaAtual.AssinaturaFutura__c;
                atualizarAssinaturaFutura(quantidadeRenovacao);
            }
        }

        assinaturasAAtualizar.add(assinaturaNova);
        assinaturasAAtualizar.add(assinaturaAtual);

        Case caso = casoRepo.obterPorId(idCaso);
        caso.RecordTypeId = CasoTipoDeRegistro.MANUTENCAO_ASSINATURA; 
        caso.Multa_por_permanencia_minima__c = multaPermanenciaMinima;
        caso.Multa_nao_compensatoria__c = multaNaoCompensatoria;
        caso.Assinatura__c = assinaturaAtual.Id;
        caso.Assinatura_Gerada__c = assinaturaNova.Id;
        caso.Credito__c = credito;
        caso.DiariasAlteradas__c = this.diariasAlteradas;
        caso.Status = CasePickListsValues.FINALIZADO;

        SBQQ.TriggerControl.disable(); //Desabilita as triggers padrao do CPQ que não temos acesso.
        try{
            assinaturaRepo.atualizar(assinaturasAAtualizar);
        }catch(Exception e){
            SBQQ.TriggerControl.enable();
            throw e;
        }
        SBQQ.TriggerControl.enable();

        casoRepo.atualizar(caso);
    }

    private void atualizarAssinaturaFutura(Decimal quantidade){

        QuoteLineRepository quoteLineRepo = new QuoteLineRepository();

        SBQQ__Subscription__c subFutura = assinaturaRepo.obterAssinaturaFuturaComAtivos(assinaturaAtual.AssinaturaFutura__c);
        SBQQ__QuoteLine__c linhaDaManutencao = quoteLineRepo.obterPorId(assinaturaNova.SBQQ__QuoteLine__c);

        if(subFutura != null && linhaDaManutencao != null){

            Boolean deveRemoverAtivos = subFutura.SBQQ__Quantity__c > quantidade;
            Integer quantidadeContador = 0;
            List<Asset> ativosParaRemover = new List<Asset>();
            List<Asset> ativosParaAtualizar = new List<Asset>();

            SBQQ__QuoteLine__c linhaFuturaNovoPlano = new SBQQ__QuoteLine__c(
                Id = subFutura.SBQQ__QuoteLine__c,
                SBQQ__PricebookEntryId__c = linhaDaManutencao.SBQQ__PricebookEntryId__c,
                SBQQ__Product__c = linhaDaManutencao.SBQQ__Product__c,
                SBQQ__Quantity__c = quantidade
            );

            SBQQ__Subscription__c assinaturaFuturaParaAtualizar = new SBQQ__Subscription__c(
                Id = subFutura.Id,
                SBQQ__ListPrice__c = linhaDaManutencao.SBQQ__ListPrice__c,
                SBQQ__NetPrice__c = linhaDaManutencao.SBQQ__NetPrice__c,
                SBQQ__Product__c = linhaDaManutencao.SBQQ__Product__c,
                SBQQ__Quantity__c = quantidade,
                AssinaturaVigente__c = assinaturaNova.Id
            );

            assinaturasAAtualizar.add(assinaturaFuturaParaAtualizar);

            for (Asset ativo : subFutura.SBQQ__CoveredAssets__r) {

                if(deveRemoverAtivos){
                    if(quantidadeContador < Integer.valueOf(quantidade)){
                        ativo.Product2Id = linhaDaManutencao.SBQQ__Product__c;
                        ativo.Name = 'Diária - ' + linhaDaManutencao.SBQQ__ProductName__c;
                        ativosParaAtualizar.add(ativo);
                        quantidadeContador ++;
                    }else {
                        ativosParaRemover.add(ativo);
                    }
                }else {
                    ativo.Product2Id = linhaDaManutencao.SBQQ__Product__c;
                    ativo.Name = 'Diária - ' + linhaDaManutencao.SBQQ__ProductName__c;
                    ativosParaAtualizar.add(ativo);
                }
            }

            quoteLineRepo.atualizar(linhaFuturaNovoPlano);
            if(ativosParaAtualizar.size() > 0) new AssetRepository().atualizar(ativosParaAtualizar);
            if(ativosParaRemover.size() > 0) new AssetRepository().excluir(ativosParaRemover);

        }
    }

    private Boolean escolheuAssinaturaAtual() {
        return this.tipoOperacao == ASSINATURA_ATUAL;
    }

    private Boolean escolheuAssinaturaUpgradeDowngrade() {
        return this.tipoOperacao == ASSINATURA_UPGRADE_DOWNGRADE;
    }
}
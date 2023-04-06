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
    private double multaNaoCompensatoria;
    private double multaPermanenciaMinima;
    private double credito;
    private String idCaso;
    private SubscriptionRepository assinaturaRepo;
    private CaseRepository casoRepo;
    private ContractRepository contratoRepo;
    private static final String ASSINATURA_ATUAL = 'Assinatura Atual';
    private static final String ASSINATURA_UPGRADE_DOWNGRADE = 'Assinatura Upgrade/Downgrade';

    public AssinaturaParaRenovacaoUseCase(SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c assinaturaNova,String tipoOperacao, Double multaNaoCompensatoria, Double multaPermanenciaMinima, Double credito, String idCaso) {
        this.tipoOperacao = tipoOperacao;
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaNova = assinaturaNova;
        this.assinaturasAAtualizar = new List<SBQQ__Subscription__c>();
        this.multaNaoCompensatoria = multaNaoCompensatoria;
        this.multaPermanenciaMinima = multaPermanenciaMinima;
        this.credito = credito;
        this.idCaso = idCaso;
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
        this.assinaturaRepo = new SubscriptionRepository();
        this.casoRepo = new CaseRepository();
        this.contratoRepo = new ContractRepository();
    }

    public void executar() {
        Contract contrato = contratoRepo.obterPor(assinaturaAtual.SBQQ__Contract__c);
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        contratoRepo.Atualizar(contrato);

        Double quantidadeRenovacao = buscarValorRenovacaoNasAssinaturas(assinaturaAtual.SBQQ__Contract__c);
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

    private Boolean escolheuAssinaturaAtual() {
        return this.tipoOperacao == ASSINATURA_ATUAL;
    }

    private Boolean escolheuAssinaturaUpgradeDowngrade() {
        return this.tipoOperacao == ASSINATURA_UPGRADE_DOWNGRADE;
    }

    private Boolean isAssinaturaRenovacao(SBQQ__Subscription__c assinaturaAtual) {
        return assinaturaAtual.SBQQ__RenewalQuantity__c > 0 ;
    }

    private Double buscarValorRenovacaoNasAssinaturas(String idContratoFilho) {
        Double quantidadeContratadaOriginalmente;
        List<SBQQ__Subscription__c> assinaturasExistentes = this.assinaturaRepo.obterDoContratoFilho(idContratoFilho);
        for(SBQQ__Subscription__c assinatura : assinaturasExistentes) {
            if(isAssinaturaRenovacao(assinatura)){
                quantidadeContratadaOriginalmente = assinatura.SBQQ__RenewalQuantity__c;
                break;
            }
        }
        return quantidadeContratadaOriginalmente;
    }
}
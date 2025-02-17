/**
 * UseCase utilizada para realizar rollback dos ativos em processamento que foram travados pelo processo de aprovação.
 * Quando o processo de aprovação (analise de credito) perde a oportunidade de Upgrade, os ativos retornam para DISPONIVEL.
 * Autor: Leonardo Barão
 * Data: 19/01/2024
 */
public class ReprovarOppUpgradeUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public ReprovarOppUpgradeUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity opt : newRecordList) {
            if (reprovouAnaliseDeCreditoOportunidadeUpgrade(opt)) {
                reprovarUpgradeAsync(opt.Id, (String) opt.Caso_de_Upgrade__c);
            }
        }
    }

    @future(callout=false)
    public static void reprovarUpgradeAsync(String opportunityId, String idCasoUpgrade) {
        new ReprovarOppUpgrade(opportunityId,idCasoUpgrade).iniciar();
    }

    private Boolean reprovouAnaliseDeCreditoOportunidadeUpgrade(Opportunity opt) {
        return opt.StageName == OpportunityPickListsValues.FECHADOPERDIDO && 
               oldRecordMap.get(opt.Id).StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
               opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.UPGRADE_PLANO;
    }

    public class ReprovarOppUpgrade {
        Id casoUpgradeId;
        Opportunity oppUpgrade;
        SBQQ__Subscription__c assinaturaQueSofreuUp;
        Contrato_Pai__c contratoPai;
        Log log;

        OpportunityRepository oppRepo;
        SubscriptionRepository subRepo;
        AssetRepository assetRepo;
        CaseRepository casoRepo;
        UserRepository userRepo;
        SObjectRepository sobjectRepo;   
        ContratoPaiRepository contratoPaiRepo;     

        public ReprovarOppUpgrade(String opportunityId, String idCasoUpgrade) {
            this.log = new Log();
            this.casoUpgradeId = idCasoUpgrade;
            this.oppRepo = new OpportunityRepository();
            this.subRepo = new SubscriptionRepository();
            this.assetRepo = new AssetRepository();
            this.casoRepo = new CaseRepository();
            this.userRepo = new UserRepository();
            this.sobjectRepo = new SObjectRepository();
            this.contratoPaiRepo = new ContratoPaiRepository();

            this.oppUpgrade = this.oppRepo.obterPorId(opportunityId);
            this.assinaturaQueSofreuUp = this.subRepo.obterPorId(this.oppUpgrade?.Assinatura_para_Upgrade__c);
        }

        public void iniciar() {
            try {
                realizarOperacoesRollBackUpgradeReprovado();
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
                this.log.setContaId(this.oppUpgrade?.AccountId);
                this.log.salvar();
            }
        }

        private void realizarOperacoesRollBackUpgradeReprovado() {
            Set<SObject> listaAtualizacoesSalesforce = new Set<SObject>();

            List<String> assetStatus = new List<String> { AssetPickListsValues.EM_PROCESSAMENTO };
            List<Asset> assetsRetornados =  this.assetRepo.obterPorManutencaoTemporaria(this.assinaturaQueSofreuUp?.Id, assetStatus, (Integer) this.assinaturaQueSofreuUp?.SBQQ__OriginalQuoteLine__r?.SBQQ__Quantity__c);
            List<Asset> assetsParaAtualizacao = new List<Asset>();
            for (Asset assetParaRollback : assetsRetornados) {
                Asset ativo = new Asset();
                ativo.Id = assetParaRollback.Id;
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                assetsParaAtualizacao.add(ativo);
            }            

            if (!assetsRetornados.isEmpty()) {
                listaAtualizacoesSalesforce.addAll((List<SObject>) assetsParaAtualizacao);
            }

            Case casoUp = new Case();
            casoUp.Id = this.casoUpgradeId;
            casoUp.Description = 'Oportunidade de upgrade reprovado pelo analista financeiro.';
            casoUp.Status = CasePickListsValues.FINALIZADO;
            listaAtualizacoesSalesforce.add(casoUp);

            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            this.sobjectRepo.atualizar(listaOrganizada);
        }
    }
}
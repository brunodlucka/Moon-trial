public class AnaliseCreditoClearSaleUseCase {
    
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public AnaliseCreditoClearSaleUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        System.debug('AnaliseCreditoClearSaleUseCase:executar');
        for(Opportunity opt : newRecordList){
            if(estaEmAnaliseDeCredito(opt)){
                consultarClearSaleEAtualizarOportunidade(opt.Id);
            }
        }
    }

    public Boolean estaEmAnaliseDeCredito(Opportunity opt){
        return opt.StageName == OpportunityPickListsValues.ANALISE_CREDITO && 
               oldRecordMap.get(opt.Id).StageName != opt.StageName &&
               (opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO || opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO);
    }

    @future(callout=true)
    public static void consultarClearSaleEAtualizarOportunidade(String opportunityId) {
        new IntegradorOportunidadeClearSale(opportunityId).iniciar();
    }

    public class IntegradorOportunidadeClearSale {

        String opportunityId;
        OpportunityRepository opportunityRepository;
        Log log;
        ClearSaleAPICallout clearSaleAPICallout;

        public IntegradorOportunidadeClearSale(String opportunityId) {
            this.opportunityRepository = new OpportunityRepository();
            this.opportunityId = opportunityId;
            this.log = new Log();
            this.clearSaleAPICallout = new ClearSaleAPICallout(this.log);
        }

        public void iniciar() {
            try {
                Opportunity opportunityForUpdate = new OpportunityRepository().obterPorId(this.opportunityId);
                
                ClearSaleAPICallout.CorpoDaResposta respostaClearSale = consultarApiClearSale(opportunityForUpdate.CPF__c, opportunityForUpdate.AccountId);
                
                System.debug('AnaliseCreditoClearSaleUseCase:respostaClearSale ' + respostaClearSale);
                
                if ( respostaClearSale != null ){
                    salvarRespostaClearSale(opportunityForUpdate, respostaClearSale);
                }
                
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            } finally{
                System.debug('AnaliseCreditoClearSaleUseCase:log '+this.log);
                this.log.salvar();
            }
        }

        public ClearSaleAPICallout.CorpoDaResposta consultarApiClearSale(String cpf, Id idConta){
            System.debug('AnaliseCreditoClearSaleUseCase:consultarApiClearSale:cpf = '+cpf);
            return this.clearSaleAPICallout.consultar(cpf, idConta);
        }

        public void salvarRespostaClearSale(Opportunity opportunityForUpdate, ClearSaleAPICallout.CorpoDaResposta respostaClearSale){
            System.debug('AnaliseCreditoClearSaleUseCase:salvarRespostaClearSale = '+respostaClearSale);

            opportunityForUpdate.ClearSale_Score_Geral__c = respostaClearSale.score;
            opportunityForUpdate.ClearSale_Engajamento_Digital__c = respostaClearSale.digital;
            opportunityForUpdate.ClearSale_Potencial_de_Consumo__c = respostaClearSale.goodFor;
            opportunityForUpdate.ClearSale_Compra__c = respostaClearSale.varietyIndex;
            opportunityForUpdate.ClearSale_Pagamento__c = respostaClearSale.behaviourIndex;
            opportunityForUpdate.ClearSale_Relacionados__c = respostaClearSale.rapportIndex;
            opportunityForUpdate.ClearSale_Dispositivo__c = respostaClearSale.profileIndex;
            opportunityForUpdate.ClearSale_Demografia__c = respostaClearSale.statusIndex;
            opportunityForUpdate.ClearSale_Localidade__c = respostaClearSale.postalIndex;

            this.opportunityRepository.atualizar(opportunityForUpdate);

        }

        
    }

}
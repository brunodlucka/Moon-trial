public class AnaliseCreditoClearSaleUseCase {
    
    public Map<Id, Opportunity> mapaOportunidadeAntiga;
    public List<Opportunity> listaOportunidadeNova;

    public AnaliseCreditoClearSaleUseCase(Map<Id,Opportunity> mapaOportunidadeAntiga, List<Opportunity> listaOportunidadeNova) {
        this.mapaOportunidadeAntiga = mapaOportunidadeAntiga;
        this.listaOportunidadeNova = listaOportunidadeNova;
    }

    public void executar() {
        System.debug('AnaliseCreditoClearSaleUseCase:executar');
        for(Opportunity oportunidadeNova : listaOportunidadeNova){
            if(estaEmAnaliseDeCredito(oportunidadeNova)){
                consultarClearSaleEAtualizarOportunidade(oportunidadeNova.Id);
            }
        }
    }

    public Boolean estaEmAnaliseDeCredito(Opportunity oportunidadeNova){ 
        return  mapaOportunidadeAntiga.get(oportunidadeNova.Id).StageName != oportunidadeNova.StageName &&
               ((oportunidadeNova.StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
                 oportunidadeNova.ClearSale_Score_Geral__c == null) || oportunidadeNova.StageName == OpportunityPickListsValues.PRE_ANALISE_CREDITO);
    }

    @future(callout=true)
    public static void consultarClearSaleEAtualizarOportunidade(String idOportunidade) {
        new IntegradorOportunidadeClearSale(idOportunidade).iniciar();
    }

    public class IntegradorOportunidadeClearSale {
        String idOportunidade;
        OpportunityRepository opportunityRepository;
        Log log;
        ClearSaleAPICallout clearSaleAPICallout;

        public IntegradorOportunidadeClearSale(String idOportunidade) {
            this.opportunityRepository = new OpportunityRepository();
            this.idOportunidade = idOportunidade;
            this.log = new Log();
            this.clearSaleAPICallout = new ClearSaleAPICallout(this.log);
        }

        public void iniciar() {
            Opportunity oportunidadeParaAtualizar = new OpportunityRepository().obterPorId(this.idOportunidade);
            try {
                ClearSaleAPICallout.CorpoDaResposta respostaClearSale = consultarApiClearSale(oportunidadeParaAtualizar.CPF__c, oportunidadeParaAtualizar.AccountId);
                
                System.debug('AnaliseCreditoClearSaleUseCase:respostaClearSale ' + respostaClearSale);
                
                if ( respostaClearSale != null ){
                    salvarRespostaClearSale(oportunidadeParaAtualizar, respostaClearSale);
                }
            }
            catch (Exception e) {
                System.debug(e);
                this.log.excecaoSemSalvar(e);
            } finally{
                System.debug('AnaliseCreditoClearSaleUseCase:log ' + this.log);
                this.log.setContaId(oportunidadeParaAtualizar.AccountId);
                this.log.salvar();
            }
        }

        public ClearSaleAPICallout.CorpoDaResposta consultarApiClearSale(String cpf, Id idConta){
            System.debug('AnaliseCreditoClearSaleUseCase:consultarApiClearSale:cpf = ' + cpf);
            return this.clearSaleAPICallout.consultar(cpf, idConta);
        }

        public void salvarRespostaClearSale(Opportunity oportunidadeParaAtualizar, ClearSaleAPICallout.CorpoDaResposta respostaClearSale){
            System.debug('AnaliseCreditoClearSaleUseCase:salvarRespostaClearSale = ' + respostaClearSale);

            oportunidadeParaAtualizar.ClearSale_Score_Geral__c = respostaClearSale.score;
            oportunidadeParaAtualizar.ClearSale_Engajamento_Digital__c = respostaClearSale.digital;
            oportunidadeParaAtualizar.ClearSale_Potencial_de_Consumo__c = respostaClearSale.goodFor;
            oportunidadeParaAtualizar.ClearSale_Compra__c = respostaClearSale.varietyIndex;
            oportunidadeParaAtualizar.ClearSale_Pagamento__c = respostaClearSale.behaviourIndex;
            oportunidadeParaAtualizar.ClearSale_Relacionados__c = respostaClearSale.rapportIndex;
            oportunidadeParaAtualizar.ClearSale_Dispositivo__c = respostaClearSale.profileIndex;
            oportunidadeParaAtualizar.ClearSale_Demografia__c = respostaClearSale.statusIndex;
            oportunidadeParaAtualizar.ClearSale_Localidade__c = respostaClearSale.postalIndex;

            this.opportunityRepository.atualizar(oportunidadeParaAtualizar);
        }        
    }
}
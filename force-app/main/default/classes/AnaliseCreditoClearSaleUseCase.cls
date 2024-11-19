public class AnaliseCreditoClearSaleUseCase {
    
    public Map<Id, Opportunity> mapaOportunidadeAntiga;
    public List<Opportunity> listaOportunidadeNova;

    public AnaliseCreditoClearSaleUseCase(Map<Id,Opportunity> mapaOportunidadeAntiga, List<Opportunity> listaOportunidadeNova) {
        this.mapaOportunidadeAntiga = mapaOportunidadeAntiga;
        this.listaOportunidadeNova = listaOportunidadeNova;
    }

    public void executar() {
        for(Opportunity oportunidadeNova : listaOportunidadeNova){
            if(estaEmAnaliseDeCredito(oportunidadeNova)){
                if(possuiConsultaNosUltimos60Dias(oportunidadeNova)) continue;
                consultarClearSaleEAtualizarOportunidade(oportunidadeNova.Id);
            }
        }
    }

    public Boolean estaEmAnaliseDeCredito(Opportunity oportunidadeNova){ 
        return  mapaOportunidadeAntiga.get(oportunidadeNova.Id).StageName != oportunidadeNova.StageName &&
               ((oportunidadeNova.StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
                 oportunidadeNova.ClearSale_Score_Geral__c == null) || oportunidadeNova.StageName == OpportunityPickListsValues.PRE_ANALISE_CREDITO);
    }

    public Boolean possuiConsultaNosUltimos60Dias(Opportunity oportunidadeNova){
        Date dataLimite = System.today().addDays(-60);
        if(oportunidadeNova.ClearSale_Score_Geral__c != null && oportunidadeNova.ClearSale_DataDaConsulta__c >= dataLimite){
            return true;
        }

        List<Opportunity> oportunidadesComConsulta = new OpportunityRepository().obterPorCPF(oportunidadeNova.CPF__c);

        if(oportunidadesComConsulta.size() > 0){
            atualizarOportunidadeAtualComConsultaExistente(oportunidadeNova,oportunidadesComConsulta[0]);
            return true;            
        }
        return false;
    }

    public void atualizarOportunidadeAtualComConsultaExistente(Opportunity oportunidadeNova,Opportunity oportunidadeExistente){

        OpportunityRepository opportunityRepository = new OpportunityRepository();
        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.Id = oportunidadeNova.Id;
        oportunidadeParaAtualizar.Tipo_da_Oportunidade__c = oportunidadeNova.Tipo_da_Oportunidade__c;
        oportunidadeParaAtualizar.Origem_da_Oportunidade__c = oportunidadeNova.Origem_da_Oportunidade__c;
        oportunidadeParaAtualizar.StageName = oportunidadeNova.StageName;
        
        oportunidadeParaAtualizar.ClearSale_Potencial_de_Consumo__c = oportunidadeExistente.ClearSale_Potencial_de_Consumo__c;   
        oportunidadeParaAtualizar.ClearSale_Engajamento_Digital__c  = oportunidadeExistente.ClearSale_Engajamento_Digital__c; 
        oportunidadeParaAtualizar.ClearSale_DataDaConsulta__c       = oportunidadeExistente.ClearSale_DataDaConsulta__c;
        oportunidadeParaAtualizar.ClearSale_Relacionados__c         = oportunidadeExistente.ClearSale_Relacionados__c;
        oportunidadeParaAtualizar.ClearSale_Score_Geral__c          = oportunidadeExistente.ClearSale_Score_Geral__c; 
        oportunidadeParaAtualizar.ClearSale_Dispositivo__c          = oportunidadeExistente.ClearSale_Dispositivo__c;
        oportunidadeParaAtualizar.ClearSale_Demografia__c           = oportunidadeExistente.ClearSale_Demografia__c;
        oportunidadeParaAtualizar.ClearSale_Localidade__c           = oportunidadeExistente.ClearSale_Localidade__c;
        oportunidadeParaAtualizar.ClearSale_Pagamento__c            = oportunidadeExistente.ClearSale_Pagamento__c;
        oportunidadeParaAtualizar.ClearSale_Compra__c               = oportunidadeExistente.ClearSale_Compra__c;

        CalculadoraLimiteDeCreditoController.calcularLimiteDeCredito(oportunidadeParaAtualizar);
            
        opportunityRepository.atualizar(oportunidadeParaAtualizar);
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
                if ( respostaClearSale != null ){
                    salvarRespostaClearSale(oportunidadeParaAtualizar, respostaClearSale);
                }
            }
            catch (Exception e) {
                this.log.excecaoSemSalvar(e);
            } finally{
                this.log.setContaId(oportunidadeParaAtualizar.AccountId);
                this.log.salvar();
            }
        }

        public ClearSaleAPICallout.CorpoDaResposta consultarApiClearSale(String cpf, Id idConta){
            return this.clearSaleAPICallout.consultar(cpf, idConta);
        }

        public void salvarRespostaClearSale(Opportunity oportunidadeParaAtualizar, ClearSaleAPICallout.CorpoDaResposta respostaClearSale){

            oportunidadeParaAtualizar.ClearSale_Potencial_de_Consumo__c = respostaClearSale.goodFor;
            oportunidadeParaAtualizar.ClearSale_Engajamento_Digital__c  = respostaClearSale.digital;
            oportunidadeParaAtualizar.ClearSale_DataDaConsulta__c       = System.today();
            oportunidadeParaAtualizar.ClearSale_Relacionados__c         = respostaClearSale.rapportIndex;
            oportunidadeParaAtualizar.ClearSale_Score_Geral__c          = respostaClearSale.score;
            oportunidadeParaAtualizar.ClearSale_Dispositivo__c          = respostaClearSale.profileIndex;
            oportunidadeParaAtualizar.ClearSale_Demografia__c           = respostaClearSale.statusIndex;
            oportunidadeParaAtualizar.ClearSale_Localidade__c           = respostaClearSale.postalIndex;
            oportunidadeParaAtualizar.ClearSale_Pagamento__c            = respostaClearSale.behaviourIndex;
            oportunidadeParaAtualizar.ClearSale_Compra__c               = respostaClearSale.varietyIndex;

            CalculadoraLimiteDeCreditoController.calcularLimiteDeCredito(oportunidadeParaAtualizar);
            
            this.opportunityRepository.atualizar(oportunidadeParaAtualizar);
        }        
    }
}
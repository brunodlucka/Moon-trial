public class IntegradorOportunidadeClearSale implements Queueable, Database.AllowsCallouts {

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

    public void execute(QueueableContext context) {
        System.debug('Execute da queueable IntegradorOportunidadeClearSale');
        Opportunity oportunidadeParaAtualizar = new OpportunityRepository().obterPorId(this.idOportunidade);

        try {
            ClearSaleAPICallout.CorpoDaResposta respostaClearSale = consultarApiClearSale(oportunidadeParaAtualizar.CPF__c, oportunidadeParaAtualizar.AccountId);                
            if (respostaClearSale != null) {
                System.debug('Teve resposta ClearSale');
                salvarRespostaClearSale(oportunidadeParaAtualizar, respostaClearSale);
            }
        } catch (Exception e) {
            this.log.excecaoSemSalvar(e);
        } finally {
            this.log.setContaId(oportunidadeParaAtualizar.AccountId);
            this.log.salvar();
        }
    }

    public ClearSaleAPICallout.CorpoDaResposta consultarApiClearSale(String cpf, Id idConta) {
        return this.clearSaleAPICallout.consultar(cpf, idConta);
    }

    public void salvarRespostaClearSale(Opportunity oportunidadeParaAtualizar, ClearSaleAPICallout.CorpoDaResposta respostaClearSale) {

        System.debug('Salvar Resposta ClearSale');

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
        
        System.debug('Update na opp com os dados da consulta ClearSale. Primeiro ponto de atenção.');
        this.opportunityRepository.atualizar(oportunidadeParaAtualizar);
    }
}
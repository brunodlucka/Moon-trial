public class FaturaCanceladaTaxaVerificacaoUseCase extends FaturaCanceladaUseCaseAbstract{
    
    private final String FATURA_CANCELADA = 'Fatura cancelada';

    private OpportunityRepository opportunityRepo;
    Log log;

    public FaturaCanceladaTaxaVerificacaoUseCase(){
        this.log = new Log();
        this.opportunityRepo = new OpportunityRepository();
    }

    public override void execute(Data data) {
        System.debug('FaturaCanceladaTaxaVerificacaoUseCase: execute');
        System.debug('FaturaCanceladaTaxaVerificacaoUseCase: faturaId = ' + data.bill.id);
    
        Opportunity opportunity = this.opportunityRepo.obterPor(data.bill.id, data.bill.code);

        if( existeOportunidade(opportunity) && 
            oportunidadeEDoTipoAdesaoOuReativacao(opportunity) &&
            formaPagamentoEhDebitoEmConta(opportunity)) {

            opportunity.Bypass_Validacao__c = true;
            opportunity.Tipo_de_Pendencia__c = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
            opportunity.Retorno_Vindi__c = FATURA_CANCELADA;
            opportunity.IdVindiFatura__c = null;
            opportunity.Epoch_Vindi_Fatura__c = null;
            opportunity.StageName = OpportunityPickListsValues.PENDENTE;

            this.opportunityRepo.atualizar(opportunity);

            opportunity.Bypass_Validacao__c = false;

            this.opportunityRepo.atualizar(opportunity);

            this.log.add(LogTipo.WEBHOOK_FATURA_CANCELADA, JSON.serialize(data), '');
            this.log.setCotacao(opportunity.SBQQ__PrimaryQuote__c);
            this.log.salvar();
        }
    }

    public boolean existeOportunidade(Opportunity opportunity){
        return opportunity != null;
    }

    public boolean oportunidadeEDoTipoAdesaoOuReativacao(Opportunity opportunity){
        return opportunity.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO ||
                opportunity.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO;
    }

    public boolean formaPagamentoEhDebitoEmConta(Opportunity opportunity){
        return opportunity.Forma_de_Pagamento__c == OpportunityPickListsValues.DEBITO_CONTA;
    }
}
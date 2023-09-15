public class WebHookFaturaCanceladaFactoryUseCase implements IWebHookActionUseCase {
    
    private OpportunityRepository opportunityRepo;
    private OpportunityCallOut oppCallOut;
    private CaseRepository caseRepo;
    private FaturaCanceladaUseCaseAbstract.Data data;
    Log log;

    public WebHookFaturaCanceladaFactoryUseCase() {
        this.log = new Log();
        this.oppCallOut = new OpportunityCallOut(this.log);
        this.opportunityRepo = new OpportunityRepository();
        this.caseRepo = new CaseRepository();
    }

    public void execute(WebHookData webhookData) {
        data = (FaturaCanceladaUseCaseAbstract.Data)Json.deserialize(webhookData.event.data, FaturaCanceladaUseCaseAbstract.Data.class);
        factory()?.execute(data);
    }

    public FaturaCanceladaUseCaseAbstract factory() {
        FaturaCanceladaUseCaseAbstract faturaCanceladaUseCase;
        
        if(data.isPagamentoDeTaxaVerificacao()) {
            faturaCanceladaUseCase = new FaturaCanceladaTaxaVerificacaoUseCase();
        } else {
            faturaCanceladaUseCase = new FaturaCanceladaUseCase();
        }

        return faturaCanceladaUseCase;
    }
        
    
}
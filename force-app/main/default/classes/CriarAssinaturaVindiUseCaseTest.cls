/**
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:29/09/2021
 */

@isTest
public class CriarAssinaturaVindiUseCaseTest {
 public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Decimal PRECO = 30.0;
	public static final Integer DIARIAS = 7; 

    @TestSetup
    static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        PricebookEntry pbEntry = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert pbEntry;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbEntry, 7);
        insert linhaCotacao;

        opt.Banco__c = VindiUtils.ITAU;
        opt.Data_de_Vencimento__c = '2022-02-10';
        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Type = AccountPickListsValues.PROSPECT;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opt.Carencia__c = '1 Parcela';
        update opt;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PlanId';
        empresa.Valor__c = '63984';
        insert empresa;
    }

    @isTest
    public static void deveRealizarCriacaoDeAssinaturaNaVindiComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Log log = new Log();

        CriarAssinaturaVindiUseCase useCase = new CriarAssinaturaVindiUseCase(log, conta, cotacao, new List<SBQQ__QuoteLine__c> { linhaCotacao });

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = useCase.iniciar();
        if (response.criouAssinaturaComSucesso()) {
            useCase.vincularAssinaturaVindiAConta();
            useCase.vincularItemAssinaturaVindiALinhaCotacao();
        }
        Test.stopTest();

        System.debug('DEBUG LB 1 >>>> ' + [SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]);

        Account contaAtualizada = [SELECT Id, Id_Assinatura_Vindi__c FROM Account LIMIT 1];
        SBQQ__QuoteLine__c linhaCotacaoAtualizada = [SELECT Id, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c LIMIT 1];

        Assert.isNotNull(contaAtualizada.Id_Assinatura_Vindi__c);
        Assert.isNotNull(linhaCotacaoAtualizada.IdVindiItemAssinatura__c);
    }

    @isTest
    public static void deveSetarVencimentoDoDebitoNoContratoPaiComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.Forma_de_Pagamento__c = OpportunityPickListsValues.DEBITO_CONTA;
        update op;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Log log = new Log();

        CriarAssinaturaVindiUseCase useCase = new CriarAssinaturaVindiUseCase(log, conta, cotacao, new List<SBQQ__QuoteLine__c> { linhaCotacao });

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = useCase.iniciar();
        if (response.criouAssinaturaComSucesso()) {
            useCase.setDataVencimentoDebito();
        }
        Test.stopTest();

        System.debug('DEBUG LB 2 >>>> ' + [SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]);

        Contrato_Pai__c contratoPaiAtualizado = [SELECT Id, Data_Vencimento__c FROM Contrato_Pai__c LIMIT 1];
        
        Assert.isTrue(contratoPaiAtualizado.Data_Vencimento__c == Date.valueOf(response.subscription.start_at));
    }
}
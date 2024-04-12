@isTest
public class UpgradeAssinaturaSAPUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '1234';
        conta.Type = AccountPickListsValues.CLIENTE;
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidadeAntiga = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        oportunidadeAntiga.Name = 'Opt antiga';
        SBQQ__Quote__c cotacaoAntiga = TestUtils.criarCotacao(oportunidadeAntiga, FORMA_DE_PAGAMENTO, true);

        Opportunity oportunidadeUpgrade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        oportunidadeUpgrade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        insert oportunidadeUpgrade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidadeUpgrade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        Product2 produtoAtual = TestUtils.criarProdutoBasicoDuplo();
        produtoAtual.IdVindi__c = '172758';
        insert produtoAtual;
        
        PricebookEntry pbeAntigo = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoAtual, 361.68);
        insert pbeAntigo;
        SBQQ__QuoteLine__c quoteLineAntigo = TestUtils.criarLinhaDeCotacao(cotacaoAntiga, produtoAtual, pbeAntigo, DIARIAS);
        quoteLineAntigo.IdVindiItemAssinatura__c = '799523';
        insert quoteLineAntigo;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, pricebook.Id);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoAtual, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLineAntigo.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = quoteLineAntigo.Id;
        assinaturaAtual.DiariasUtilizadas__c = 0;
        insert assinaturaAtual;

        oportunidadeUpgrade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update oportunidadeUpgrade;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa; 
    }

    @isTest
    public static void deveRealizarOperacoesNoSAPNoUpgradeDeAssinaturaTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockAssinaturaSAP = new StaticResourceCalloutMock();
        mockAssinaturaSAP.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockAssinaturaSAP);

        StaticResourceCalloutMock mockParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelaSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c quoteLine = obterQuoteLineUpgrade();
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        Log log = new Log();

        Test.startTest();
        new UpgradeAssinaturaSAPUseCase(assinatura, quoteLine, contratoFilho, log).executar();
        Test.stopTest();

        Assert.isNotNull(quoteLine.DocEntry__c, 'O DocEntry da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLine.DocNum__c, 'O DocNum da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLine.TransNum__c, 'O TransNum da criação do parcelão deve estar preenchido');
    }

    private static SBQQ__QuoteLine__c obterQuoteLineUpgrade() {
        Product2 produtoCompletoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'COMPLETODUPLO'];

        return [SELECT Id,
                        SBQQ__Quote__c,
                        SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Quote__r.SBQQ__Account__c,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__ListTotal__c,
                        SBQQ__ProductSubscriptionType__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__TotalDiscountAmount__c,
                        SBQQ__ProductName__c,
                        SBQQ__ListPrice__c, //preco sem desconto unitario
                        SBQQ__ProductCode__c,
                        SBQQ__Quantity__c,
                        SBQQ__NetTotal__c,
                        SBQQ__NetPrice__c, //preco com desconto
                        SBQQ__AdditionalDiscountAmount__c,
                        Valor_Mensal__c,
                        DocEntry__c,
                        DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                        TransNum_Parcela_Unica_Diaria_Utilizada__c,
                        DocNum__c,
                        TransNum__c,
                        SBQQ__Discount__c,
                        SBQQ__AdditionalDiscount__c,
                        SBQQ__Product__r.IdVindi__c,
                        SBQQ__Product__r.SBQQ__SubscriptionType__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.Categoria_SAP__c,
                        IdVindiItemAssinaturaDesconto__c,
                        SBQQ__Product__r.IdSAP__c,
                        SBQQ__DefaultSubscriptionTerm__c,
                        SBQQ__EffectiveQuantity__c,
                        IdVindiItemAssinatura__c,
                        SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__r.Recorrencia__c,
                        SBQQ__Quote__r.Parcelamento__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Product__c =: produtoCompletoDuplo.Id];
    }
}
@isTest
public class ProrrogacaoContratoUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer CICLOS = 3;
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        insert oportunidade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        Product2 produtoProrrogacao = TestUtils.criarProdutoTaxaDeProrrogacao();
        insert produtoProrrogacao;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        Date hoje = Date.today();

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.SBQQ__SubscriptionStartDate__c = hoje.addMonths(-23);
        assinaturaAtual.SBQQ__SubscriptionEndDate__c = assinaturaAtual.SBQQ__SubscriptionStartDate__c.addMonths(12);
        assinaturaAtual.SBQQ__RenewedDate__c = hoje;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }
    @isTest
    static void ProrrogacaoContratoTeste(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        StaticResourceCalloutMock mockProductItemVindi = new StaticResourceCalloutMock();
        mockProductItemVindi.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mockProductItemVindi);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinaturaAtual = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        
        Asset ativo = TestUtils.criarAtivo(false, acc, produto, assinaturaAtual);
        ativo.Data_Validade_Fim__c = assinaturaAtual.SBQQ__SubscriptionEndDate__c;
        insert ativo;

        Case caso = [SELECT Id, CaseNumber, Status FROM Case LIMIT 1];

        ProrrogacaoContratoUseCase.ParametrosProcesso parametros = new ProrrogacaoContratoUseCase.ParametrosProcesso();
        parametros.assinaturaIdVindi = 123456;
        parametros.mesesProrrogados = CICLOS;
        parametros.valorMensal = 2000.00;
        parametros.valorTotal = 6000.00;
        parametros.idAssinatura = assinaturaAtual.Id;
        parametros.casoId = caso.Id; 

        Test.startTest();
        new ProrrogacaoContratoUseCase(parametros).executar();
        Test.stopTest();

        System.debug('LOG GERADO: ' + [SELECT Excecao__c FROM Log__c]);

        SBQQ__Subscription__c assinaturaAtualizada = [SELECT Id, Quant_total_de_prorrogacoes__c, Quant_total_de_meses_prorrogados__c FROM SBQQ__Subscription__c LIMIT 1];
        List<Asset> ativosAtualizados = [SELECT Id, Quant_de_prorrogacoes__c, Quant_de_meses_prorrogados__c FROM Asset];
        Item_de_manutencao__c itemDeManutencaoInserido = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM Item_de_manutencao__c WHERE RecordTypeId =: ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO LIMIT 1];

        Assert.areEqual(1, assinaturaAtualizada.Quant_total_de_prorrogacoes__c);
        Assert.areEqual(CICLOS, assinaturaAtualizada.Quant_total_de_meses_prorrogados__c);

        for (Asset ativoAtualizado : ativosAtualizados) {
            Assert.areEqual(1, ativoAtualizado.Quant_de_prorrogacoes__c);
            Assert.areEqual(CICLOS, ativoAtualizado.Quant_de_meses_prorrogados__c);
        }

        Assert.areNotEqual(null, itemDeManutencaoInserido);
        Assert.areNotEqual(null, itemDeManutencaoInserido.DocEntry__c);
        Assert.areNotEqual(null, itemDeManutencaoInserido.DocNum__c);
        Assert.areNotEqual(null, itemDeManutencaoInserido.TransNum__c);
    }
}
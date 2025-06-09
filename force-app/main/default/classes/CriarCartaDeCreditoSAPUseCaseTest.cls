@IsTest
public class CriarCartaDeCreditoSAPUseCaseTest {

    @isTest
    public static void deveCriarCartaDeCreditoNoSAPComSucesso() {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Caso__c = caso.Id;
        carta.Valor_inicial__c = 1000;
        carta.Data_de_emissao__c = Date.today();
        carta.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        insert carta;

        Test.startTest();
        new CriarCartaDeCreditoSAPUseCase(carta.Id, null, null).executar();
        Test.stopTest();

        Carta_de_Credito__c cartaAtualizada = [SELECT Id, DocEntry_SAP__c FROM Carta_de_Credito__c LIMIT 1];

        System.assertNotEquals(null, cartaAtualizada.DocEntry_SAP__c);
    }

    @isTest
    public static void deveCriarCartaDeCreditoNoSAPComSucesso2() {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Item_de_manutencao__c item = new Item_de_manutencao__c();
        item.Conta__c = conta.Id;
        item.Assinatura__c = assinatura.Id;
        item.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO;
        item.CiclosTotais__c = 1;
        item.ValorTotal__c = 300;
        item.Valor__c = 150;
        item.Quantidade__c = 10;
        item.ValorProporcional__c = 1;
        insert item;

        Test.startTest();
        Log log = new Log();
        new CriarCartaDeCreditoSAPUseCase(item, null, null).executar();
        Test.stopTest();

        Item_de_manutencao__c itemAtualizado = [SELECT Id, DocEntry__c FROM Item_de_manutencao__c LIMIT 1];

        System.assertNotEquals(null, Item_de_manutencao__c.DocEntry__c);
    }

    @isTest
    public static void obterCartaDeCreditoAtualizadaTest() {

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Caso__c = caso.Id;
        carta.Valor_inicial__c = 1000;
        carta.Data_de_emissao__c = Date.today();
        carta.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        insert carta;

        Test.startTest();
        CriarCartaDeCreditoSAPUseCase useCase = new CriarCartaDeCreditoSAPUseCase(carta.Id, null, null);
        Carta_de_Credito__c cartaDeCreditoAtualizada = useCase.obterCartaDeCreditoAtualizada();
        Test.stopTest();
    }

    private static void inserirParametrosDeRequisicao() {
        Request_Parameters__c parametroLoginSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroLoginSAP();
        Request_Parameters__c parametroCriarCartaDeCreditoSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroCriarCartaDeCreditoSAP();

        insert parametroLoginSAP;
        insert parametroCriarCartaDeCreditoSAP;
    }

    private static void mockarRequisicoes() {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock loginSapSucessoMock = new StaticResourceCalloutMock();

        loginSapSucessoMock.setStatusCode(200);
        loginSapSucessoMock.setStaticResource('LoginSapSucesso');

        StaticResourceCalloutMock criarCartaDeCreditoSAPSucessoMock = new StaticResourceCalloutMock();

        criarCartaDeCreditoSAPSucessoMock.setStatusCode(201);
        criarCartaDeCreditoSAPSucessoMock.setStaticResource('CriarCartaDeCreditoSAPSucesso');

        mock.addRequestMock('callout:SAP/Login', loginSapSucessoMock);
        mock.addRequestMock('callout:SAP/CreditNotes', criarCartaDeCreditoSAPSucessoMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }
}
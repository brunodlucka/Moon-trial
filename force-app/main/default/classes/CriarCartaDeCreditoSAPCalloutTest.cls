@IsTest
public class CriarCartaDeCreditoSAPCalloutTest {
    private static void inserirParametrosDeRequisicao () {
        Request_Parameters__c parametroLoginSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroLoginSAP();
        Request_Parameters__c parametroCriarCartaDeCreditoSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroCriarCartaDeCreditoSAP();

        insert parametroLoginSAP;
        insert parametroCriarCartaDeCreditoSAP;
    }

    private static void mockarRequisicoes () {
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

    @IsTest
    public static void deveCriarCorpoDaRequisicaoComCamposPredefinidos () {
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao corpoDaRequisicao = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        
        System.assertEquals(1, corpoDaRequisicao.BPL_IDAssignedToInvoice);
        
        System.assertEquals('I', corpoDaRequisicao.DocType);
        System.assertEquals('2.01.01.01.03', corpoDaRequisicao.ControlAccount);
    }

    @IsTest
    public static void deveCriarDocumentoDoCorpoDaRequisicaoComCamposPredefinidos () {
        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao documentoDoCorpoDaRequisicao = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

        System.assertEquals(1, documentoDoCorpoDaRequisicao.Quantity);
        System.assertEquals(18, documentoDoCorpoDaRequisicao.Usage);

        System.assertEquals('0000000', documentoDoCorpoDaRequisicao.ItemCode);
        System.assertEquals('41000001', documentoDoCorpoDaRequisicao.CostingCode);
    }

    @IsTest
    public static void deveMontarCorpoDaRequisicaoComDocumentoPeloComando () {
        CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub comando = new CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub();

        Log log = new Log();
        CriarCartaDeCreditoSAPCallout criarCartaDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(log);

        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao corpoDaRequisicao = criarCartaDeCreditoSAPCallout.montarCorpoDaRequisicaoPeloComando(comando);

        System.assertEquals('123456', corpoDaRequisicao.CardCode);
        System.assertEquals('2022-05-01', corpoDaRequisicao.DocDate);
        System.assertEquals( '2022-08-01', corpoDaRequisicao.DocDueDate);

        System.assertEquals(100, corpoDaRequisicao.DocumentLines[0].UnitPrice);
        System.assertEquals('Esse é um texto livre.', corpoDaRequisicao.DocumentLines[0].FreeText);
    }

    @IsTest
    public static void deveMontarCorpoDaRequisicaoComApenasUmDocumentoPeloComando () {
        CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub comando = new CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub();

        Log log = new Log();
        CriarCartaDeCreditoSAPCallout criarCartaDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(log);

        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao corpoDaRequisicao = criarCartaDeCreditoSAPCallout.montarCorpoDaRequisicaoPeloComando(comando);
        
        System.assertEquals(1, corpoDaRequisicao.DocumentLines.size());
    }

    @IsTest
    public static void deveEnviarRequisicao () {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Log log = new Log();
        CriarCartaDeCreditoSAPCallout criarCartaDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(log);

        CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub comando = new CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub();

        Test.startTest();

        criarCartaDeCreditoSAPCallout.criar(comando);

        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        
        Test.stopTest();
        
        System.assertEquals(2, quantidadeDeCalloutsEnviados);
    }

    @IsTest
    public static void deveReceberCorpoDaRespostaValido () {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Log log = new Log();
        CriarCartaDeCreditoSAPCallout criarCartaDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(log);

        CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub comando = new CriarCartaDeCreditoSAPCalloutFixtures.ComandoStub();

        Test.startTest();

        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface resposta = criarCartaDeCreditoSAPCallout.criar(comando);
        
        Test.stopTest();
        
        System.assertEquals(336326, resposta.obterDocEntry());
        System.assertEquals(4860660, resposta.obterTransNum());
    }

    @IsTest
    public static void deveCriarCreditNotesPassandoBodyTest() {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Log log = new Log();
        CriarCartaDeCreditoSAPCallout criarCartaDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(log);

        Test.startTest();
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface resposta = criarCartaDeCreditoSAPCallout.criarCreditNotes(request);
        Test.stopTest();
        
        System.assertEquals(336326, resposta.obterDocEntry());
        System.assertEquals(4860660, resposta.obterTransNum());
    }
}
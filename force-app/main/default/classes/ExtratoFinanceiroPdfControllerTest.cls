@isTest
public class ExtratoFinanceiroPdfControllerTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }
    
    @isTest
    public static void gerarExtratoFinanceiroTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        PageReference pageRef = Page.ExtratoFinanceiroPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('contaId', conta.Id);
        pageRef.getParameters().put('nome', conta.Name);
        pageRef.getParameters().put('cpf', conta.Numero_do_Documento_2__c);
        Test.setCurrentPage(pageRef);

        Test.startTest();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = new GerenciaFaturaVindiUseCase().consultarFaturasPeloIdDaConta(conta.Id);
        Test.stopTest();

        ExtratoFinanceiroPdfController controller = new ExtratoFinanceiroPdfController();

        System.assertEquals(controller.detalhesFatura.faturas.size(), detalhesFatura.faturas.size());
        System.assertEquals(controller.detalhesFatura.faturas[0].id, detalhesFatura.faturas[0].id);
        System.assertEquals(controller.detalhesFatura.faturas[0].dataPagamento, detalhesFatura.faturas[0].dataPagamento);
        System.assertEquals(controller.detalhesFatura.faturas[0].dataVencimento, detalhesFatura.faturas[0].dataVencimento);
        System.assertEquals(controller.detalhesFatura.faturas[0].produtos[0].nomeProduto, detalhesFatura.faturas[0].produtos[0].nomeProduto);
        System.assertEquals(controller.detalhesFatura.faturas[0].produtos[0].quantidadeProduto, detalhesFatura.faturas[0].produtos[0].quantidadeProduto);
        System.assertEquals(controller.detalhesFatura.faturas[0].produtos[0].valorProduto, detalhesFatura.faturas[0].produtos[0].valorProduto);

        System.assertEquals(Datetime.now().format(), controller.hoje);
        System.assertEquals(true, controller.renderizar);
        System.assertEquals(conta.Name, controller.nome);
        System.assertEquals(conta.Numero_do_Documento_2__c, controller.cpf);
    }
}
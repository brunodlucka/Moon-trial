@isTest
public class GerenciaFaturaVindiUseCaseTest {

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

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'ReemiteCobrancaVindi';
        request2.Endpoint__c = '/charges';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.name = 'ConsultaAssinaturaVindi';
        request3.Endpoint__c = '/subscriptions/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'GET';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c>{request, request2,request3};

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'Remetente';
        empresa.Valor__c = 'naoresponda@empresa.com.br';

        Empresa__c empresa2 = new Empresa__c();
        empresa2.Name = 'AssuntoDoEmailDeBoletos';
        empresa2.Valor__c = '[Montreal Viagens] Segunda via de boleto';

        Empresa__c empresa3 = new Empresa__c();
        empresa3.Name = 'AssuntoEmailExtratoFinanceiro';
        empresa3.Valor__c = '[Montreal Viagens] Extrato financeiro';

        insert new List<Empresa__c>{empresa, empresa2, empresa3};
    }

    @isTest
    public static void consultarPorIdContratoPaiTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultarFaturas(contratoPai.Id);
        Test.stopTest();

        System.assertEquals(6, detalhesFatura.faturas.size(), 'Deveriam existir seis faturas');
        System.assert(detalhesFatura.faturas[0].id == '6061715');
    }

    @isTest
    public static void consultarFaturasPeloIdDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultarFaturasPeloIdDaConta(conta.Id);
        Test.stopTest();

        System.assertEquals(6, detalhesFatura.faturas.size(), 'Deveriam existir seis faturas');
        System.assert(detalhesFatura.faturas[0].id == '6061715');
    }

    @isTest
    public static void consultarPorIdAssinaturaVindiNuloTest() {
        Account conta = [SELECT Id, Name, Id_Assinatura_Vindi__c, Id_Vindi__c FROM Account];
        conta.Id_Assinatura_Vindi__c = null;
        conta.Id_Vindi__c = null;
        update conta;
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultarFaturas(contratoPai.Id);
        Test.stopTest();

        System.assertEquals(0, detalhesFatura.faturas.size());
    }

    @isTest
    public static void reemitirCobrancaTest() {
        String idCobrancaAberta = '6156432';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.CobrancaDTO cobranca = faturaVindiUseCase.reemitirCobranca(idCobrancaAberta);
        Test.stopTest();

        System.assert(cobranca != null);
        System.assertEquals('6156435', cobranca.idCobrancaBoleto);
        System.assertEquals('pending', cobranca.status);
        System.assertEquals('https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912', cobranca.urlBoleto);
        System.assertEquals('34191.75009 00011.951118 11111.160005 1 88610000301644', cobranca.codigoDeBarras, 'O código de barras deveria ser esse');
        System.assertEquals('bank_slip', cobranca.formaPagamento);
    }

    private static void falsificarReemissaoDeCobranca () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    @isTest
    public static void reemitirCobrancaPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        GerenciaFaturaVindiUseCase.FaturaDTO faturaEscolhida = new GerenciaFaturaVindiUseCase.FaturaDTO();
        faturaEscolhida.idCobrancaAberta = '6156432';
        faturaEscolhida.Status = 'Pendente';
        faturaEscolhida.pagamentoEmBoleto = false;

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.CobrancaDTO cobranca = faturaVindiUseCase.reemitirCobranca(faturaEscolhida, contratoPai.Id);
        Test.stopTest();

        System.assert(cobranca != null);
        System.assertEquals('6156435', cobranca.idCobrancaBoleto);
        System.assertEquals('pending', cobranca.status);
        System.assertEquals('https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912', cobranca.urlBoleto);
        System.assertEquals('34191.75009 00011.951118 11111.160005 1 88610000301644', cobranca.codigoDeBarras, 'O código de barras deveria ser esse');

        System.assertEquals('bank_slip', cobranca.formaPagamento);
    }

    @isTest
    public static void enviarEmailParaCobrancaJaEmBoletoPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        GerenciaFaturaVindiUseCase.FaturaDTO faturaEscolhida = new GerenciaFaturaVindiUseCase.FaturaDTO();
        faturaEscolhida.idCobrancaAberta = '6156432';
        faturaEscolhida.Status = 'Pendente';
        faturaEscolhida.pagamentoEmBoleto = true;
        faturaEscolhida.urlBoleto = 'https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912';

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.CobrancaDTO cobranca = faturaVindiUseCase.reemitirCobranca(faturaEscolhida, contratoPai.Id);
        Test.stopTest();

        System.assert(cobranca != null);
        System.assertEquals(faturaEscolhida.urlBoleto, cobranca.urlBoleto);
    }

    @isTest
    public static void enviarEmailBoletoTest() {
        Account conta = [SELECT Id, Name, Email__c FROM Account];
        conta.Email__c = 'gabrieltesteint28@teste.com';
        update conta;
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        String urlBoleto = 'https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912';
        String codigoDeBarras = '34191.75009 00088.851118 11111.160005 3 91940000541961';

        Integer quantidadeDeEmailsEnviados;
        Test.startTest();
        new GerenciaFaturaVindiUseCase().enviarEmailBoleto(contratoPai.Id, urlBoleto, codigoDeBarras);
        quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado um email');
    }

    @isTest
    public static void ocorreuExcecaoAoReemitirCobrancaTest() {
        String idCobrancaAberta = '6156432';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.CobrancaDTO cobranca = faturaVindiUseCase.reemitirCobranca(idCobrancaAberta);
        cobranca.ocorreuExcecao();
        Test.stopTest();

        System.assert(cobranca.ocorreuExcecao == true);
    }

    @isTest
    public static void enviarExtratoPorEmailTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Boolean enviadoComSucesso = new GerenciaFaturaVindiUseCase().enviarExtratoPorEmail(conta);

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void verificarSeUmaFaturaPendenteEstaEmAbertoTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultarFaturas(contratoPai.Id);
        Test.stopTest();

        Boolean isFaturaEmAberto = false;
        for(GerenciaFaturaVindiUseCase.FaturaDTO fatura : detalhesFatura.faturas) {
            if(fatura.isFaturaEmAberto()) {
                isFaturaEmAberto = true;
                break;
            }
        }

        System.assertEquals(true, isFaturaEmAberto, 'Deveria existir ao menos uma fatura em aberto');
    }

    @isTest
    public static void verificarSeUmaFaturaEmProcessamentoEstaEmAbertoTest() {
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';
        insert empresa;

        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultarFaturas(contratoPai.Id);
        Test.stopTest();

        Boolean isFaturaEmAberto = false;
        if(detalhesFatura.faturas[3].isFaturaEmAberto()) {
            isFaturaEmAberto = true;
        }

        System.assertEquals(true, isFaturaEmAberto, 'A quarta fatura do recurso estático deveria ser considerada uma fatura em aberto');
    }

    @isTest
    public static void consultaFaturasPaginadasPeloIdDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock billGetMock = new StaticResourceCalloutMock();
        billGetMock.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1260087&per_page=50', billGetMock);
        
        StaticResourceCalloutMock subscriptionGetMock = new StaticResourceCalloutMock();
        subscriptionGetMock.setStaticResource('GetAssinaturasResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/?query=status%3Dactive%20customer_id%3D1270757&sort_by=created_at&sort_order=desc', subscriptionGetMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase(new Log());
        GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura = faturaVindiUseCase.consultaFaturasPaginadasPeloIdDaConta(conta.Id, null, null);
        Test.stopTest();

        System.assertEquals(6, detalhesFatura.faturas.size(), 'Deveriam existir seis faturas');
        System.assert(detalhesFatura.faturas[0].id == '6061715');
    }
}
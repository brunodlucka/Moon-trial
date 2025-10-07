@isTest
public class RevisaoDeNoShowUseCaseTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Administracao_Hotelaria__c hotel = TestUtils.criarAdministracaoDeHotelaria(true);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.UTILIZADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.Administracao_Hotelaria__c = hotel.Id;
        resgate.ValorComplemento__c = 50;
        insert resgate;

        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(false, resgate);
        itemResgate.Valor__c = 1;
        insert itemResgate;

        List<Asset> ativosParaAtualizar = new List<Asset>();
        for (Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativosParaAtualizar.add(ativo);
        }
        update ativosParaAtualizar;

        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 40);
        insert carta;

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
        request.Name = 'CriarPedidoVendaSAP';
        request.Endpoint__c = '/Orders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarPedidoCompraSAP';
        request.Endpoint__c = '/PurchaseOrders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;

        Request_Parameters__c parametroCriarCartaDeCreditoSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroCriarCartaDeCreditoSAP();
        insert parametroCriarCartaDeCreditoSAP;
    }

    @isTest
    public static void testeViaController(){

        String resgateId = [SELECT Id FROM Resgate__c LIMIT 1].Id;
        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;
        String caseId = [SELECT Id FROM Case LIMIT 1].Id;

        RevisaoDeNoShowController.FlowInputs input = new RevisaoDeNoShowController.FlowInputs();
        input.jsonNoShow = '{"assinaturasDTO":[{"dataFinal":"23/06/2025","dataInicial":"24/06/2024","diariasAUtilizar":1,"diariasUtilizadas":2,"nomeAssinatura":"'+ subName +'","nomeProduto":"Conforto Família","valorCredito":483.5,"valorCreditoEmString":"R$ 483,50","valorUnitario":483.5,"valorUnitarioEmString":"R$ 483,5"}],"resgateId":"'+ resgateId +'","valorTotalMulta":"0","caseId":"'+ caseId + '"}';

        StaticResourceCalloutMock criarCartaDeCreditoSAPSucessoMock = new StaticResourceCalloutMock();
        criarCartaDeCreditoSAPSucessoMock.setStatusCode(201);
        criarCartaDeCreditoSAPSucessoMock.setStaticResource('CriarCartaDeCreditoSAPSucesso');
        Test.setMock(HttpCalloutMock.class, criarCartaDeCreditoSAPSucessoMock);

        test.startTest();
            RevisaoDeNoShowController.iniciar(new List<RevisaoDeNoShowController.FlowInputs> { input });
        test.stopTest();

        String resgateStatus = [SELECT Status__c FROM Resgate__c LIMIT 1].Status__c;

    }

    @isTest
    public static void testeViaControllerErro(){

        RevisaoDeNoShowController.FlowInputs input = new RevisaoDeNoShowController.FlowInputs();
        input.jsonNoShow = '';

        test.startTest();
            RevisaoDeNoShowController.iniciar(new List<RevisaoDeNoShowController.FlowInputs> { input });
        test.stopTest();

    }

    @isTest 
    public static void testeProcessosSAP(){

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockPC = new StaticResourceCalloutMock();
        mockPC.setStaticResource('GetPedidoCompraSapResource');
        mockPC.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders(229922)/Cancel', mockPC);

        StaticResourceCalloutMock mockPV = new StaticResourceCalloutMock();
        mockPV.setStaticResource('GetPedidoCompraSapResource');
        mockPV.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/Orders(229922)/Cancel', mockPV);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        String subId = [SELECT Id FROM SBQQ__Subscription__c LIMIT 1].Id;
        String resgateId = [SELECT Id FROM Resgate__c LIMIT 1].Id;

        List<String> assinaturaIds = new List<String>{subId};

        Test.startTest();
            RevisaoDeNoShowUseCase.realizarProcessosSAP('229922', '229922', resgateId, assinaturaIds, true, null, null, null, null, null);
        Test.stopTest();
    }
}
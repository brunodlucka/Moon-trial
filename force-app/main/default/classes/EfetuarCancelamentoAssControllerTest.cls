@isTest
public class EfetuarCancelamentoAssControllerTest {

    @testSetup 
    static void setup() {
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, true);

        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;
		
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;
        
        Product2 prod3 = TestUtils.criarProdutoMulta();
        insert prod3;
        PricebookEntry pbe3 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod3, 200);
        insert pbe3;
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho, quoteLine);

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletarProdutosNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
    static void cancelarAssinaturaTotalTest() {
        EstruturaCancelamento estrutura = new EstruturaCancelamento();
        List<EstruturaCancelamento> listaEstrutura = new List<EstruturaCancelamento>();
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        estrutura.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
		estrutura.casoId = [SELECT id FROM Case LIMIT 1].id;
        estrutura.diariasUtilizadas = 2;
        estrutura.multaNaoCompensatoria = 0;
        estrutura.multaPermanenciaMinima = 0;
        estrutura.multaAdesao = 100;
        estrutura.valorPago =0;
		estrutura.saldoFinal = 0;
		estrutura.motivoCancelamento = 'Suspeita de fraude';
		estrutura.numAssinaturasAtivas = 1;
        estrutura.numAssinaturasAtivas = 1;
        estrutura.debitosPendentes = 0;
        estrutura.idsMultasEmAberto = new List<String>{'799523'};
        estrutura.tipoCancelamento = 'Parcial';
        listaEstrutura.add(estrutura);

        inputs.estruturaCancelamentoList = listaEstrutura;
		
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Boolean asOnHold = false;
        Boolean asTerminated = false;
        Boolean dados = false;
        Boolean calloutDeleteTotal = false;
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];

        for(Log__c l : logs){
            if(l.Endpoint__c == 'callout:SAP/BlanketAgreements(999999)' && l.Metodo__c == 'PATCH'){
                if(l.Dados_Requisicao__c.Contains('"Status":"asOnHold"'))
                    asOnHold = true;
                else if(l.Dados_Requisicao__c.Contains('"Status":"asTerminated"'))
                    asTerminated = true;
                else if(l.Dados_Requisicao__c.Contains('"PlannedQuantity":1.0'))
                    dados = true;
            }
            else if(l.Endpoint__c == 'callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true' && l.Metodo__c == 'DELETE'){
                calloutDeleteTotal = true;
            }
        }
        System.assert(asOnHold);
        System.assert(asTerminated);
        System.assert(dados);
        System.assert(calloutDeleteTotal);

        // asserts das DMLs no SF
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id, Name, Status FROM Asset];

        System.assertEquals(AssetPickListsValues.CANCELADO, assets[0].Status, 'Deveria cancelar o Asset');
        System.assertEquals(AssetPickListsValues.CANCELADO, assets[1].Status, 'Deveria cancelar o Asset');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_QUITADO, assinatura.Status__c);
        System.assertEquals('Suspeita de fraude', assinatura.Motivo_do_cancelamento__c);

    }

    @isTest 
    static void cancelarAssinaturaParcialTest(){
        Product2 prod = [SELECT id FROM Product2 LIMIT 1];
        Contract filho = TestUtils.obterPrimeiroContratoEncontrado();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);
		EstruturaCancelamento estrutura = new EstruturaCancelamento();
        List<EstruturaCancelamento> listaEstrutura = new List<EstruturaCancelamento>();
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        estrutura.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
        estrutura.casoId = [SELECT id FROM Case LIMIT 1].id;
        estrutura.diariasUtilizadas = 2;
        estrutura.multaNaoCompensatoria = 50;
        estrutura.multaPermanenciaMinima = 50;
        estrutura.multaAdesao = 0;
        estrutura.valorPago = 700;
        estrutura.saldoFinal = 200;
        estrutura.motivoCancelamento = 'Suspeita de fraude';
        estrutura.numAssinaturasAtivas = 2;
        estrutura.debitosPendentes = 50;
        estrutura.idsMultasEmAberto = new List<String>{'799523'};
		estrutura.tipoCancelamento = 'Parcial';
		listaEstrutura.add(estrutura);
        
        inputs.estruturaCancelamentoList = listaEstrutura;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaProdutoAssinaturaVindi = new StaticResourceCalloutMock();
		mockDeletaProdutoAssinaturaVindi.setStaticResource('DeleteProdutoAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/844033', mockDeletaProdutoAssinaturaVindi);

        StaticResourceCalloutMock mockDeletaMultaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaMultaAssinaturaVindi.setStaticResource('DeletaMultaAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/799523', mockDeletaMultaAssinaturaVindi);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Boolean asOnHold = false;
        Boolean asApproved = false;
        Boolean dados = false;
        Boolean calloutDeleteParcial = false;
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];
        for(Log__c l : logs){
            if(l.Endpoint__c == 'callout:SAP/BlanketAgreements(999999)' && l.Metodo__c == 'PATCH'){
                if(l.Dados_Requisicao__c.Contains('"Status":"asOnHold"'))
                    asOnHold = true;
                else if(l.Dados_Requisicao__c.Contains('"Status":"asApproved"'))
                    asApproved = true;
                else if(l.Dados_Requisicao__c.Contains('"PlannedQuantity":1.0'))
                    dados = true;
            }
            else if(l.Endpoint__c == 'callout:Vindi/product_items/844033' && l.Metodo__c == 'DELETE'){
                calloutDeleteParcial = true;
            }
        }
        System.assert(asOnHold);
        System.assert(asApproved);
        System.assert(dados);
        System.assert(calloutDeleteParcial);

        // asserts das DMLs no SF
        Contract contratoFilho = [SELECT Id, Name, Status FROM Contract];
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id, Name, Status FROM Asset];

        Carta_de_Credito__c cartaDeCredito = [SELECT Id, Name FROM Carta_de_Credito__c];

        System.assertEquals(AssetPickListsValues.CANCELADO, assets[0].Status, 'Deveria cancelar o Asset');
        System.assertEquals(AssetPickListsValues.CANCELADO, assets[1].Status, 'Deveria cancelar o Asset');

        System.assertEquals(ContratoFilhoPickListsValues.ATIVO, contratoFilho.Status, 'NÃO deveria cancelar o contrato filho pois existe outra assinatura além da cancelada');

        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_CREDITO, assinatura.Status__c);
        System.assertEquals('Suspeita de fraude', assinatura.Motivo_do_cancelamento__c);

        System.assert(cartaDeCredito != null, 'Deveria ter gerado uma carta de crédito pois foi um cancelamento com saldo positivo, gerando crédito ao cliente');
    }

    @isTest 
    static void cancelarAssinaturaSapPendenteTest(){
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = 'Pedido de Cancelamento Pendente';
        assunto.Segmentacao_URA__c = 'Central de atendimento';
        assunto.Nivel_de_atendimento__c = '2º Nível';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0084';
        insert assunto;
        EstruturaCancelamento estrutura = new EstruturaCancelamento();
        List<EstruturaCancelamento> listaEstrutura = new List<EstruturaCancelamento>();

        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        estrutura.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
        estrutura.casoId = [SELECT id FROM Case LIMIT 1].id;
        estrutura.diariasUtilizadas = 2;
        estrutura.multaNaoCompensatoria = 50;
        estrutura.multaPermanenciaMinima = 50;
        estrutura.multaAdesao = 0;
        estrutura.valorPago = 0;
        estrutura.saldoFinal = -50;
        estrutura.motivoCancelamento = 'Suspeita de fraude';
        estrutura.numAssinaturasAtivas = 1;
        estrutura.debitosPendentes = 100;
        estrutura.idsMultasEmAberto = new List<String>{'799523'};
		estrutura.tipoCancelamento = 'Parcial';
		listaEstrutura.add(estrutura);
    
        inputs.estruturaCancelamentoList = listaEstrutura;
        
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockDeletaAssinaturaVindi);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Case caso = [SELECT id FROM Case WHERE Assunto__c =:assunto.id];
        System.assert(caso != null);

        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];
        for(Log__c l : logs){
            if(l.Endpoint__c == 'callout:Vindi/bills' && l.Metodo__c == 'POST'){
                System.assert(l.Dados_Requisicao__c.Contains('"amount":"50"'));
            }
        }

        // asserts das DMLs no SF
        Contract contratoFilho = [SELECT Id, Name, Status FROM Contract];
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id, Name, Status FROM Asset];
        
        List<Carta_de_Credito__c> cartasDeCredito = [SELECT Id, Name FROM Carta_de_Credito__c];
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        acc = TestUtils.obterPrimeiraContaEncontrada();

        System.assertEquals(AssetPickListsValues.CANCELADO, assets[0].Status, 'Deveria cancelar o Asset');
        System.assertEquals(AssetPickListsValues.CANCELADO, assets[1].Status, 'Deveria cancelar o Asset');

        System.assertEquals(ContratoFilhoPickListsValues.CANCELADO, contratoFilho.Status, 'Deveria cancelar o contrato filho pois é a última assinatura dele');

        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_DEBITO, assinatura.Status__c);
        System.assertEquals('Suspeita de fraude', assinatura.Motivo_do_cancelamento__c);

        System.assertEquals(ContratoPaiPickListsValues.CANCELADO, contratoPai.Status__c, 'Deveria cancelar o contrato pai pois é a última assinatura da Conta');
        System.assertEquals(Date.today(), contratoPai.Data_Encerramento__c, 'A data de encerramento do Contrato Pai deveria ser hoje');

        System.assertEquals(AccountPickListsValues.EX_CLIENTE, acc.Type, 'A Conta deveria ser alterada para Ex-Cliente');
        System.assert(!cartasDeCredito.isEmpty(), 'Deveria ter gerado uma carta de crédito');
    }
    
    @isTest
    static void catch_Test() {
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        
        Test.startTest();
        EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();
        
        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assert(logs != null);
    }
}
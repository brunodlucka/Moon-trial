@isTest 
public class EfetuarCancelamentoAssinaturaUseCaseTest {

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
        
        Product2 prod2 = TestUtils.criarProdutoCompletoDuplo();
        insert prod2;
        PricebookEntry pbe2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod2, 200);
        insert pbe2;
        
        prod = TestUtils.criarProdutoMulta();
        insert prod;
        pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 2);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__QuoteLine__c quoteLine2 = TestUtils.criarLinhaDeCotacao(quote, prod2, pbe2, 2);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine2;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho, quoteLine);
		SBQQ__Subscription__c sub2 = TestUtils.criarAssinatura(true, acc, prod2, filho, quoteLine2);
        
        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto, sub);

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
        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
		List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        
		parametros.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
        parametros.casoId = [SELECT id FROM Case LIMIT 1].id;
        parametros.diariasUtilizadas = 2;
        parametros.multaNaoCompensatoria = 80;
        parametros.multaPermanenciaMinima = 20;
        parametros.multaAdesao = 150;
        parametros.valorPago = 0;
        parametros.saldoFinal = 0;
        parametros.motivoCancelamento = 'Suspeita de fraude';
        parametros.numAssinaturasAtivas = 1;
        parametros.debitosPendentes = 50;
        parametros.idsMultasEmAberto = new List<String>{'799523'};
		parametros.cancelamentoTotalOuParcial = 'Total';
		listaParametros.add(parametros);
        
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
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockDeletaAssinaturaVindi);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		System.debug('OOOIA>>' + listaParametros);
        Test.startTest();
        new EfetuarCancelamentoAssinaturaUseCase(listaParametros).iniciar();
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
        //System.assert(dados);
        System.assert(calloutDeleteTotal);

        // asserts das DMLs no SF
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id, Name, Status FROM Asset];

        System.assertEquals(AssetPickListsValues.CANCELADO, assets[0].Status, 'Deveria cancelar o Asset');
        System.assertEquals(AssetPickListsValues.CANCELADO, assets[1].Status, 'Deveria cancelar o Asset');

        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_QUITADO, assinatura.Status__c);
        System.assertEquals('Suspeita de fraude', assinatura.Motivo_do_cancelamento__c);
        
        List<SBQQ__QuoteLine__c> linhaCotacaoProdutoMultaAposUpdate = [SELECT Id, Name,DocEntry__c, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c, SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c WHERE SBQQ__ProductCode__c =: ConfiguracaoEmpresaUtils.PRODUTO_MULTA AND DocEntry__c != null];
        System.assert(linhaCotacaoProdutoMultaAposUpdate[0].DocEntry__c != null);
    }

    @isTest
    static void cancelarAssinaturaParcialTest() {
        Product2 prod = [SELECT id FROM Product2 LIMIT 1];
        Contract filho = TestUtils.obterPrimeiroContratoEncontrado();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);

        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
        parametros.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
        parametros.casoId = [SELECT id FROM Case LIMIT 1].id;
        parametros.diariasUtilizadas = 2;
        parametros.multaNaoCompensatoria = 50;
        parametros.multaPermanenciaMinima = 50;
        parametros.multaAdesao = 0;
        parametros.valorPago = 700;
        parametros.saldoFinal = 200;
        parametros.motivoCancelamento = 'Suspeita de fraude';
        parametros.numAssinaturasAtivas = 2;
        parametros.debitosPendentes = 50;
        parametros.idsMultasEmAberto = new List<String>{'799523'};
        parametros.cancelamentoTotalOuParcial = 'Parcial';
		List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        listaParametros.add(parametros);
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
        new EfetuarCancelamentoAssinaturaUseCase(listaParametros).iniciar();
        Test.stopTest();

        Boolean asOnHold = false;
        Boolean asApproved = false;
        Boolean dados = false;
        Boolean calloutDeleteParcial = false;
        Boolean deletouProdutoMulta = false;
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
            if(l.Endpoint__c == 'callout:Vindi/product_items/844033' && l.Metodo__c == 'DELETE'){
                calloutDeleteParcial = true;
            }
            if(l.Endpoint__c == 'callout:Vindi/product_items/799523' && l.Metodo__c == 'DELETE') {
                deletouProdutoMulta = true;
            }
        }
        System.assert(asOnHold);
        System.assert(asApproved);
        //System.assert(dados);
        System.assert(calloutDeleteParcial);
        System.assert(deletouProdutoMulta);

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
        List<SBQQ__QuoteLine__c> linhaCotacaoProdutoMultaAposUpdate = [SELECT Id, Name,DocEntry__c, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c, SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c WHERE SBQQ__ProductCode__c =: ConfiguracaoEmpresaUtils.PRODUTO_MULTA AND DocEntry__c != null];
        System.assert(linhaCotacaoProdutoMultaAposUpdate[0].DocEntry__c != null);
    }

    @isTest 
    static void cancelarAssinaturaSapPendenteTest(){
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = 'Pedido de Cancelamento Pendente';
        assunto.Segmentacao_URA__c = 'Central de Atendimento';
        assunto.Nivel_de_atendimento__c = '2º Nível';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0084';
        insert assunto;
		SBQQ__Subscription__c subdel = [SELECT ID, SBQQ__Product__r.IdVindi__c FROM SBQQ__Subscription__c WHERE  SBQQ__Product__r.IdVindi__c =: '160011'];
        delete subdel;
        
        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
        parametros.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().id;
        parametros.casoId = [SELECT id FROM Case LIMIT 1].id;
        parametros.diariasUtilizadas = 2;
        parametros.multaNaoCompensatoria = 50;
        parametros.multaPermanenciaMinima = 50;
        parametros.multaAdesao = 0;
        parametros.valorPago = 0;
        parametros.saldoFinal = -50;
        parametros.motivoCancelamento = 'Suspeita de fraude';
        parametros.numAssinaturasAtivas = 1;
        parametros.debitosPendentes = 100;
        parametros.idsMultasEmAberto = new List<String>{'799523'};
        List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        listaParametros.add(parametros);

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
        new EfetuarCancelamentoAssinaturaUseCase(listaParametros).iniciar();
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
    }
  
    @isTest 
    static void cancelarAssinaturaSapManualTest(){
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = 'Pedido de Cancelamento Pendente';
        assunto.Segmentacao_URA__c = 'Ouvidoria';
        assunto.Nivel_de_atendimento__c = '2º Nível';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0084';
        insert assunto;

        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();

        parametros.casoId = TestUtils.obterPrimeiroCasoEncontrado().id;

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
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		
        List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        listaParametros.add(parametros);
        
        Test.startTest();
        new EfetuarCancelamentoAssinaturaUseCase(listaParametros).realizarOperacoesSAPviaAcaoManual(parametros);
        Test.stopTest();
	
        Case caso = [SELECT id, status FROM Case WHERE id =:parametros.casoId];
        System.assert(caso != null);
        System.assertEquals(caso.Status, 'Novo');       
    }
    
    @isTest 
    static void cancelarAssinaturaTotalComDiariaUtilizadaTest() {
        
        SBQQ__Subscription__c assinaturaComDiaria = TestUtils.obterPrimeiraAssinaturaEncontrada();
        assinaturaComDiaria.DiariasUtilizadas__c = 1;
        update assinaturaComDiaria;
        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
		List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        
		parametros.subscriptionId = assinaturaComDiaria.id;
        parametros.casoId = [SELECT id FROM Case LIMIT 1].id;
        parametros.diariasUtilizadas = 2;
        parametros.multaNaoCompensatoria = 80;
        parametros.multaPermanenciaMinima = 20;
        parametros.multaAdesao = 150;
        parametros.valorPago = 0;
        parametros.saldoFinal = 0;
        parametros.motivoCancelamento = 'Suspeita de fraude';
        parametros.numAssinaturasAtivas = 1;
        parametros.debitosPendentes = 50;
        parametros.idsMultasEmAberto = new List<String>{'799523'};
		parametros.cancelamentoTotalOuParcial = 'Total';
		listaParametros.add(parametros);
        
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
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockDeletaAssinaturaVindi);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		System.debug('OOOIA>>' + listaParametros);
        Test.startTest();
        new EfetuarCancelamentoAssinaturaUseCase(listaParametros).iniciar();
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
        //System.assert(dados);
        System.assert(calloutDeleteTotal);

        // asserts das DMLs no SF
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id, Name, Status FROM Asset];

        System.assertEquals(AssetPickListsValues.CANCELADO, assets[0].Status, 'Deveria cancelar o Asset');
        System.assertEquals(AssetPickListsValues.CANCELADO, assets[1].Status, 'Deveria cancelar o Asset');

        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_QUITADO, assinatura.Status__c);
        System.assertEquals('Suspeita de fraude', assinatura.Motivo_do_cancelamento__c);
        
    }
}
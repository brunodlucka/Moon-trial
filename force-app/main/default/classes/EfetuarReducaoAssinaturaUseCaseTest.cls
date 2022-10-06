@isTest 
public class EfetuarReducaoAssinaturaUseCaseTest {
    @TestSetup 
    static void setup(){
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__PreserveBundleStructureUponRenewals__c = false;//Alteramos o valor do campo SBQQ__PreserveBundleStructureUponRenewals__c para permitir realizar a atualização da Assinatura
        insert filho;
        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;
        
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        prod.IdVindi__c = '172758';
        insert prod;
        Product2 prodMulta = TestUtils.criarProdutoMulta();
        insert prodMulta;
        Product2 prodAdm = TestUtils.criarProdutoTaxaAdministrativo();
        insert prodAdm;
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);
        
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 150);
        insert pbe;
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacao.SBQQ__PricebookId__c = Test.getStandardPricebookId();
        insert cotacao;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, prod, pbe, 4);
        linhaCotacao.IdVindiItemAssinatura__c = '813381';
        insert linhaCotacao;
        
        sub.SBQQ__QuoteLine__c = linhaCotacao.id;
        update sub;
        
        List<Asset> assets = new List<Asset>{
            	new Asset(AccountId = acc.id, Name = 'Credito1', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),  
          		new Asset(AccountId = acc.id, Name = 'Credito2', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
           		new Asset(AccountId = acc.id, Name = 'Credito3', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito4', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito5', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito6', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito7', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id)
        };
        
        insert assets;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
    static void reducaoDeAssinaturaRenovavelComMultaTest(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		
        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mock1);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);
		
        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock5);
        
        StaticResourceCalloutMock mock6 = new StaticResourceCalloutMock();
        mock6.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock6);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
		sub.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__RenewalQuantity__c = 10.0;
        update sub;

        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
		Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        CalculoValoresAssinaturaController.FlowInputs calculoInputs = new CalculoValoresAssinaturaController.FlowInputs();
        calculoInputs.assinaturaId = sub.id;
        calculoInputs.diasAlterados = 4;
        calculoInputs.tipoOperacao = 'REDUCAO';
        calculoInputs.isentarMultaNaoCompensatoria = false;
        calculoInputs.isentarMultaPermanenciaMinima = false;
        
        Test.startTest();
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura('566857');
        AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProduto('172758');
        
        CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraReducaoAssinaturaUseCase(sub, 4, productItem.cycles, productItem.uses);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();
        
        CalculoValoresAssinaturaController.FlowOutputs output = new CalculoValoresAssinaturaController.FlowOutputs();
        output.converterDo(resultado);

        List<EfetuarReducaoAssinaturaController.FlowInputs> reducaoInputsList = new List<EfetuarReducaoAssinaturaController.FlowInputs>();
        EfetuarReducaoAssinaturaController.FlowInputs reducaoInputs = new EfetuarReducaoAssinaturaController.FlowInputs();
        reducaoInputs.assinaturaId = sub.id;
        reducaoInputs.diasContratados = 7;
        reducaoInputs.diasAlterados = calculoInputs.diasAlterados;
        reducaoInputs.totalCiclos = output.totalCiclos;
        reducaoInputs.cicloAtual = output.cicloAtual;
        reducaoInputs.multaNaoCompensatoria = output.multaNaoCompensatoria;
        reducaoInputs.multaPermanenciaMinima = output.multaPermanenciaMinima;
        reducaoInputs.credito = output.credito;
        reducaoInputs.novaMensalidade = output.novaMensalidade;
        reducaoInputs.novoValorTotal = output.novoValorTotal;
        reducaoInputs.casoId = caso.Id;
        reducaoInputsList.add(reducaoInputs);

        EfetuarReducaoAssinaturaController.iniciar(reducaoInputsList);
        Test.stopTest();
     
        SBQQ__Subscription__c subAtualizada = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c quoteLine = new QuoteLineRepository().obterPorId(subAtualizada.SBQQ__QuoteLine__c);
        Decimal preco = new PricebookEntryRepository().obterPor(subAtualizada.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c).UnitPrice;
		
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        List<Carta_de_Credito__c> cartaCredito = [SELECT ID, Conta__c FROM Carta_de_Credito__c];
        List<Resgate__c> resgate = [SELECT ID FROM Resgate__c];
        List<Resgate_de_Credito__c> resgateCredito = [SELECT ID FROM Resgate_de_Credito__c];
        System.assertEquals(1, cartaCredito.size());
		System.assertEquals(1, resgate.size());
		System.assertEquals(1, resgateCredito.size());
        
        System.assertEquals(6.00, subAtualizada.SBQQ__RenewalQuantity__c);
        System.assertEquals('813532', subAtualizada.Id_Multa_Vindi__c);
        System.assertEquals(sub.SBQQ__Quantity__c - reducaoInputs.diasAlterados, subAtualizada.SBQQ__Quantity__c);
        System.assertEquals(reducaoInputs.multaPermanenciaMinima + reducaoInputs.multaNaoCompensatoria, subAtualizada.Multa__c);
        System.assertEquals(preco, subAtualizada.SBQQ__ListPrice__c);
        System.assertEquals(preco, subAtualizada.SBQQ__SpecialPrice__c);
        System.assertEquals(preco, subAtualizada.SBQQ__RegularPrice__c);
        System.assertEquals(preco, quoteLine.SBQQ__ListPrice__c);
        System.assertEquals(reducaoInputs.multaNaoCompensatoria + reducaoInputs.multaPermanenciaMinima, subAtualizada.Multa__c);
        
        List<SBQQ__QuoteLine__c> linhaCotacaoProdutoMultaAposUpdate = [SELECT Id, Name,DocEntry__c, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c, SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c WHERE SBQQ__ProductCode__c =: ConfiguracaoEmpresaUtils.PRODUTO_MULTA];
        System.assert(linhaCotacaoProdutoMultaAposUpdate[0].DocEntry__c != null);
        
        Boolean asOnHold = false;
        Boolean asApproved = false;
        Boolean dados = false;
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];
        for(Log__c l : logs) {
            if(l.Endpoint__c == 'callout:SAP/BlanketAgreements(999999)' && l.Metodo__c == 'PATCH'){
                if(l.Dados_Requisicao__c.Contains('"Status":"asOnHold"'))
                    asOnHold = true;
                if(l.Dados_Requisicao__c.Contains('"Status":"asApproved"'))
                    asApproved = true;
				if(l.Dados_Requisicao__c.Contains('"PlannedQuantity":3.0'))
                    dados = true;
            }
        }
       // System.assert(asOnHold);
        //System.assert(asApproved);
        ///System.assert(dados);
    }
	
    
    @isTest
    static void reducaoDeAssinaturaNaoRenovavelSemMultaTest(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		
        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mock1);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);
		
        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock5);
        
        StaticResourceCalloutMock mock6 = new StaticResourceCalloutMock();
        mock6.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock6);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
               
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
		sub.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__RenewalQuantity__c = 10.0;
        update sub;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        prod.IdVindi__c = '172758';
        insert prod;
        
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 150);
        insert pbe;
        
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacao.SBQQ__PricebookId__c = Test.getStandardPricebookId();
        insert cotacao;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, prod, pbe, 4);
        linhaCotacao.IdVindiItemAssinatura__c = '813381';
        insert linhaCotacao;
        
        SBQQ__Subscription__c subNaoRenovavel = TestUtils.criarAssinatura(false, conta, prod, contrato);        
		subNaoRenovavel.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        subNaoRenovavel.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        subNaoRenovavel.SBQQ__RenewalQuantity__c = 10.0;
        subNaoRenovavel.SBQQ__QuoteLine__c = linhaCotacao.id;
        insert subNaoRenovavel;
		
        CalculoValoresAssinaturaController.FlowInputs calculoInputs = new CalculoValoresAssinaturaController.FlowInputs();
        calculoInputs.assinaturaId = subNaoRenovavel.id;
        calculoInputs.diasAlterados = 4;
        calculoInputs.tipoOperacao = 'REDUCAO';
        calculoInputs.isentarMultaNaoCompensatoria = false;
        calculoInputs.isentarMultaPermanenciaMinima = false;
        
        Test.startTest();
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura('566857');
        AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProduto('172758');
        
        CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraReducaoAssinaturaUseCase(subNaoRenovavel, 4, productItem.cycles, productItem.uses);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();
        
        CalculoValoresAssinaturaController.FlowOutputs output = new CalculoValoresAssinaturaController.FlowOutputs();
        output.converterDo(resultado);

        List<EfetuarReducaoAssinaturaController.FlowInputs> reducaoInputsList = new List<EfetuarReducaoAssinaturaController.FlowInputs>();
        EfetuarReducaoAssinaturaController.FlowInputs reducaoInputs = new EfetuarReducaoAssinaturaController.FlowInputs();
        reducaoInputs.assinaturaId = subNaoRenovavel.id;
        reducaoInputs.diasContratados = 7;
        reducaoInputs.diasAlterados = calculoInputs.diasAlterados;
        reducaoInputs.totalCiclos = output.totalCiclos;
        reducaoInputs.cicloAtual = output.cicloAtual;
        reducaoInputs.multaNaoCompensatoria = output.multaNaoCompensatoria;
        reducaoInputs.multaPermanenciaMinima = output.multaPermanenciaMinima;
        reducaoInputs.credito = output.credito;
        reducaoInputs.novaMensalidade = output.novaMensalidade;
        reducaoInputs.novoValorTotal = output.novoValorTotal;
        reducaoInputs.casoId = caso.Id;
		reducaoInputsList.add(reducaoInputs);

        EfetuarReducaoAssinaturaController.iniciar(reducaoInputsList);
        
        Test.stopTest();
        SBQQ__Subscription__c AssinaturaRenovada = [SELECT Id, SBQQ__RenewalQuantity__c, SBQQ__Quantity__c, SBQQ__QuoteLine__c, SBQQ__SubscriptionType__c FROM SBQQ__Subscription__c WHERE SBQQ__SubscriptionType__c = 'Renewable'];
		
        System.assertEquals(SubscriptionPickListsValues.RENEWABLE, AssinaturaRenovada.SBQQ__SubscriptionType__c);
        System.assertEquals(6.00, AssinaturaRenovada.SBQQ__RenewalQuantity__c);
		List<Carta_de_Credito__c> cartaCredito = [SELECT ID, Conta__c FROM Carta_de_Credito__c];
        List<Resgate__c> resgate = [SELECT ID FROM Resgate__c];
        List<Resgate_de_Credito__c> resgateCredito = [SELECT ID FROM Resgate_de_Credito__c];
        System.assertEquals(1, cartaCredito.size());
		System.assertEquals(1, resgate.size());
		System.assertEquals(1, resgateCredito.size());
        
        Boolean asOnHold = false;
        Boolean asApproved = false;
        Boolean dados = false;
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];
        for(Log__c l : logs) {
            if(l.Endpoint__c == 'callout:SAP/BlanketAgreements(999999)' && l.Metodo__c == 'PATCH'){
                if(l.Dados_Requisicao__c.Contains('"Status":"asOnHold"'))
                    asOnHold = true;
                if(l.Dados_Requisicao__c.Contains('"Status":"asApproved"'))
                    asApproved = true;
				if(l.Dados_Requisicao__c.Contains('"PlannedQuantity":3.0'))
                    dados = true;
            }
        }
        //System.assert(asOnHold);
        //System.assert(asApproved);
        //System.assert(dados);
    }
    
    @isTest
    static void reducaoAssinaturaRenovavelSemMultaTest(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		
        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mock1);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);
		
        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock5);
        
        StaticResourceCalloutMock mock6 = new StaticResourceCalloutMock();
        mock6.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock6);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
		sub.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        sub.SBQQ__RenewalQuantity__c = 10.0;
        update sub;
        
        List<CalculoValoresAssinaturaController.FlowInputs> calculoInputsList = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs calculoInputs = new CalculoValoresAssinaturaController.FlowInputs();
        calculoInputs.assinaturaId = sub.id;
        calculoInputs.diasAlterados = 4;
        calculoInputs.tipoOperacao = 'REDUCAO';
        calculoInputs.isentarMultaNaoCompensatoria = false;
        calculoInputs.isentarMultaPermanenciaMinima = false;
        calculoInputsList.add(calculoInputs);
        
        Test.startTest();
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura('566857');
        AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProduto('172758');
        
        CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraReducaoAssinaturaUseCase(sub, 4, productItem.cycles, productItem.uses);
        calculadora.isentarMultaPermanenciaMinima();
        calculadora.isentarMultaNaoCompensatoria();
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();

        CalculoValoresAssinaturaController.FlowOutputs output = new CalculoValoresAssinaturaController.FlowOutputs();
        output.converterDo(resultado);
		
        List<EfetuarReducaoAssinaturaController.FlowInputs> reducaoInputsList = new List<EfetuarReducaoAssinaturaController.FlowInputs>();
        EfetuarReducaoAssinaturaController.FlowInputs reducaoInputs = new EfetuarReducaoAssinaturaController.FlowInputs();
        reducaoInputs.assinaturaId = sub.id;
        reducaoInputs.diasContratados = 7;
        reducaoInputs.diasAlterados = calculoInputs.diasAlterados;
        reducaoInputs.totalCiclos = output.totalCiclos;
        reducaoInputs.cicloAtual = output.cicloAtual;
        reducaoInputs.multaNaoCompensatoria = output.multaNaoCompensatoria;
        reducaoInputs.multaPermanenciaMinima = output.multaPermanenciaMinima;
        reducaoInputs.credito = output.credito;
        reducaoInputs.novaMensalidade = output.novaMensalidade;
        reducaoInputs.novoValorTotal = output.novoValorTotal;
        reducaoInputs.casoId = caso.Id;
        reducaoInputsList.add(reducaoInputs);

        EfetuarReducaoAssinaturaController.iniciar(reducaoInputsList);
        Test.stopTest();
        
        SBQQ__Subscription__c subAtualizada = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c quoteLine = new QuoteLineRepository().obterPorId(subAtualizada.SBQQ__QuoteLine__c);
        Decimal preco = new PricebookEntryRepository().obterPor(subAtualizada.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c).UnitPrice;

        System.assertEquals('813532', subAtualizada.Id_Multa_Vindi__c);
        System.assertEquals(sub.SBQQ__Quantity__c - reducaoInputs.diasAlterados, subAtualizada.SBQQ__Quantity__c);
        System.assertEquals(reducaoInputs.multaPermanenciaMinima + reducaoInputs.multaNaoCompensatoria, subAtualizada.Multa__c);
        System.assertEquals(preco, subAtualizada.SBQQ__ListPrice__c);
        System.assertEquals(preco, subAtualizada.SBQQ__SpecialPrice__c);
        System.assertEquals(preco, subAtualizada.SBQQ__RegularPrice__c);
        System.assertEquals(preco, quoteLine.SBQQ__ListPrice__c);
        System.assertEquals(reducaoInputs.multaNaoCompensatoria + reducaoInputs.multaPermanenciaMinima, subAtualizada.Multa__c);
        System.assert(subAtualizada.Multa__c == 0);
        
        List<Carta_de_Credito__c> cartaCredito = [SELECT ID, Conta__c FROM Carta_de_Credito__c];
        List<Resgate__c> resgate = [SELECT ID FROM Resgate__c];
        List<Resgate_de_Credito__c> resgateCredito = [SELECT ID FROM Resgate_de_Credito__c];
        System.assertEquals(1, cartaCredito.size());
		System.assertEquals(1, resgate.size());
		System.assertEquals(1, resgateCredito.size());
        
        Boolean asOnHold = false;
        Boolean asApproved = false;
        Boolean dados = false;
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c, Metodo__c FROM Log__c];
        for(Log__c l : logs) {
            System.debug('Dados_Requisicao__c >>> '+l.Metodo__c+' - '+l.Dados_Requisicao__c);
            if(l.Endpoint__c == 'callout:SAP/BlanketAgreements(999999)' && l.Metodo__c == 'PATCH'){
                if(l.Dados_Requisicao__c.Contains('"Status":"asOnHold"'))
                    asOnHold = true;
                if(l.Dados_Requisicao__c.Contains('"Status":"asApproved"'))
                    asApproved = true;
				if(l.Dados_Requisicao__c.Contains('"PlannedQuantity":3.0'))
                    dados = true;
            }
        }
        
        System.debug('dsadas'+logs[0]);
        //System.assert(asOnHold);
        //System.assert(asApproved);
        //System.assert(dados);
    }
    
    @isTest
    static void catchControllerTest() {
        EfetuarReducaoAssinaturaController.FlowInputs flowinputs = new EfetuarReducaoAssinaturaController.FlowInputs();
        
        Test.startTest();
        EfetuarReducaoAssinaturaController.iniciar(new List<EfetuarReducaoAssinaturaController.FlowInputs>{flowinputs});
        Test.stopTest();
        
        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assert(logs.size() != 0);
    }
	
}
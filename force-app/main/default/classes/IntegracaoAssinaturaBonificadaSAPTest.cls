@isTest
public class IntegracaoAssinaturaBonificadaSAPTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        insert opp;

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Name = 'Tranquilidade Duplo';
        basico.ProductCode = 'TRANQUILIDADEDUPLO';
        insert basico;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 200.0);
        insert entrada;
        
        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Cupom__c cupom = new Cupom__c();
        cupom.Qntde_desconto__c = 100;
        cupom.ProdutosPermitidos__c = 'Tranquilidade Duplo;Taxa de Adesão';
        insert cupom;

        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADICAO_DE_DIARIAS, false);
        quote.Cupom__c = cupom.Id;
        insert quote;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, basico, entrada, 2);
        linha.SBQQ__Discount__c = 100;
        linha.SBQQ__NetPrice__c = 0;
        insert linha;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, basico, contratoFilho, linha);

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assinatura));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assinatura));
        insert ativos;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Caso_Trigger__c = true;
        insert checkBoxTrigger;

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
    public static void testeViaTrigger(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Id assinaturaId = [SELECT Id FROM SBQQ__Subscription__c LIMIT 1].Id;
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(false, direito);
        admAssunto.Name = 'Bonificação de Diárias';
        insert admAssunto;

        Test.startTest();

            Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

            Case casoParaAtualizar = new Case(Id = caso.Id);
            casoParaAtualizar.Assinatura_Gerada__c = assinaturaId;
            casoParaAtualizar.BonificacaoDeDiariasAprovada__c = true;
            update casoParaAtualizar;

        Test.stopTest();
    }

    @isTest 
    public static void testeReagendamento(){

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinatura = [SELECT Id, SBQQ__Contract__c, SBQQ__Contract__r.ID_Assinatura_SAP__c FROM SBQQ__Subscription__c LIMIT 1];
        Id assinaturaId = assinatura.Id;
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(false, direito);
        admAssunto.Name = 'Bonificação de Diárias';
        insert admAssunto;

        Test.startTest();

            if(assinatura.SBQQ__Contract__c <> null){
                Contract contrato = new Contract(Id = assinatura.SBQQ__Contract__c);
                contrato.ID_Assinatura_SAP__c = null;
                update contrato;

                Case novoCaso = TestUtils.criarCaso(true, conta, contato, admAssunto);

                Case novoCasoParaAtualizar = new Case(Id = novoCaso.Id);
                novoCasoParaAtualizar.Assinatura_Gerada__c = assinaturaId;
                novoCasoParaAtualizar.BonificacaoDeDiariasAprovada__c = true;
                update novoCasoParaAtualizar;
            }

        Test.stopTest();

    }
}
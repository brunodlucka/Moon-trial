@isTest
public class BatchItensTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        List<Product2> listaProdutos = new List<Product2>{basico, multa};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, multa, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   linhaBasico.SBQQ__Renewal__c = false;
        				   linhaBasico.SBQQ__Existing__c = false;
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, multa, bookCompleto, 10);
                		   linhaCompleto.SBQQ__Renewal__c = false;
        				   linhaCompleto.SBQQ__Existing__c = false;
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();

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

        List<Item_de_manutencao__c> itens = new List<Item_de_manutencao__c>();

        Item_de_manutencao__c item = new Item_de_manutencao__c();
        item.Conta__c = conta.Id;
        item.Assinatura__c = assinaturas[0].Id;
        item.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI;
        item.CiclosTotais__c = 12;
        item.CiclosUtilizados__c = 2;
        itens.add(item);

        Item_de_manutencao__c itemInadimplente = new Item_de_manutencao__c();
        itemInadimplente.Conta__c = conta.Id;
        itemInadimplente.Assinatura__c = assinaturas[0].Id;
        itemInadimplente.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI;
        itemInadimplente.CiclosTotais__c = 12;
        itemInadimplente.CiclosUtilizados__c = 12;
        itemInadimplente.ValorEmAberto__c = 200;
        itens.add(itemInadimplente);

        insert itens;
    }

    @isTest
    static void itensVigentesTest() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();

            Database.executeBatch(new BatchItensVigentesMigracao());
        
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        //System.assertEquals('5015660', linhaComParcela[0].DocEntry__c);
        //System.assertEquals('4319244', linhaComParcela[0].DocNum__c);
        //System.assertEquals('7245385', linhaComParcela[0].TransNum__c);
    }

    @isTest
    static void itensInadimplentesTest() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();

            Database.executeBatch(new BatchItensInadimplentesMigracao());
        
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        System.assertEquals('5015660', linhaComParcela[0].DocEntry__c);
        System.assertEquals('4319244', linhaComParcela[0].DocNum__c);
        System.assertEquals('7245385', linhaComParcela[0].TransNum__c);
    }
}
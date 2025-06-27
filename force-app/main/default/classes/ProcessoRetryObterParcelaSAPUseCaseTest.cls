@isTest
global class ProcessoRetryObterParcelaSAPUseCaseTest {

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

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto, assBasico);

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assBasico, caso);
        Item_de_manutencao__c itemDiariasUtilizadas = factoryItem.definirItemDeDiariasUtilizadas(1, 500, 1, 12);
        insert itemDiariasUtilizadas;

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
    }

    @isTest
    static void processoRetryTest(){

        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();

        ParcelaSAPCallout.Parcela parcelaEncontradaNaConsulta = montarParcelaParaQuoteLine(linhas.get(0), conta, contrato);

        parcelaEncontradaNaConsulta.DocEntry = '5015658';
        parcelaEncontradaNaConsulta.DocNum = '4319242'; 
        parcelaEncontradaNaConsulta.TransNum = '7245383'; 
        
        getInvoicesHttpCalloutMock.addItemResult(parcelaEncontradaNaConsulta);

        String urlConsulta = GetSAPInvoicesHttpCalloutMock.createAStaticUrlForInvoices('$filter=CardCode eq \''+ conta.Id_SAP__c +'\' and NumAtCard eq \'' + contrato.ContractNumber + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines,Cancelled');
        
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            ProcessoRetryParcelaSAP__e novoEvento = new ProcessoRetryParcelaSAP__e();
            novoEvento.QuoteLineId__c = linhas[0].Id;
            novoEvento.CardCode__c    = conta.Id_SAP__c;
            novoEvento.NumAtCard__c   = contrato.ContractNumber;
            novoEvento.UCategory__c   = '17';
            novoEvento.UnitPrice__c   = 2106.30;
            novoEvento.Tentativa__c   = 1;

            EventBus.publish(novoEvento);

            new ProcessoRetryObterParcelaSAPUseCase(novoEvento).executar();
        Test.stopTest();

        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];

        System.assertEquals(parcelaEncontradaNaConsulta.DocEntry, linhaComParcela[0].DocEntry__c);
        System.assertEquals(parcelaEncontradaNaConsulta.DocNum, linhaComParcela[0].DocNum__c);
        System.assertEquals(parcelaEncontradaNaConsulta.TransNum, linhaComParcela[0].TransNum__c);

    }

    @isTest
    static void processoRetryItemDeManutencaoTest(){

        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Item_de_manutencao__c itemDiarias = [SELECT Id, Name FROM Item_de_manutencao__c LIMIT 1];
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();

        ParcelaSAPCallout.Parcela parcelaEncontradaNaConsulta = montarParcelaParaQuoteLine(linhas.get(0), conta, contrato);

        parcelaEncontradaNaConsulta.DocEntry = '5015658';
        parcelaEncontradaNaConsulta.DocNum = '4319242'; 
        parcelaEncontradaNaConsulta.TransNum = '7245383'; 
        parcelaEncontradaNaConsulta.DocumentLines[0].U_IdAux = itemDiarias.Name;
        
        getInvoicesHttpCalloutMock.addItemResult(parcelaEncontradaNaConsulta);

        String urlConsulta = GetSAPInvoicesHttpCalloutMock.createAStaticUrlForInvoices('$filter=CardCode eq \''+ conta.Id_SAP__c +'\' and NumAtCard eq \'' + contrato.ContractNumber + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines,Cancelled');
        
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        ProcessoRetryParcelaSAP__e novoEvento = new ProcessoRetryParcelaSAP__e();
        novoEvento.ItemDeManutencaoId__c = itemDiarias.Id;
        novoEvento.CardCode__c    = conta.Id_SAP__c;
        novoEvento.NumAtCard__c   = contrato.ContractNumber;
        novoEvento.UCategory__c   = '17';
        novoEvento.UnitPrice__c   = 2106.30;
        novoEvento.Tentativa__c   = 1;

        EventBus.publish(novoEvento);

        new ProcessoRetryObterParcelaSAPUseCase(novoEvento).executar();
        Test.stopTest();

        List<Item_de_manutencao__c> imDiariasUtil = [SELECT Id, DocEntry__c FROM Item_de_manutencao__c];

        System.assertEquals(parcelaEncontradaNaConsulta.DocEntry, imDiariasUtil[0].DocEntry__c);
    }

    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    private static final String COSTING_CODE = '11212200';

    private static ParcelaSAPCallout.Parcela montarParcelaParaQuoteLine(SBQQ__QuoteLine__c linha, Account conta, Contract contrato) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;

        Set<Id> linhaDeCotacaoId = new Set<Id>();
        linhaDeCotacaoId.add(linha.Id);
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacao(linhaDeCotacaoId);
        parcela.DocDate = !assinaturas.isEmpty() ? String.valueOf(assinaturas[0].CreatedDate) : null;

        parcela.DocDueDate = String.valueOf(contrato.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = conta.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(contrato.ContractNumber, contrato.StartDate, contrato.endDate);
        parcela.ControlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;        

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = obterUnitPrice(linha);
        item.Usage = USAGE;
        item.AgreementNo = contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.CostingCode2 = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }

    private static String montarComentario(String numeroContrato, Date startDate, Date endDate) {
        return 'Contrato filho ' +  numeroContrato + '. Validade de ' + startDate.format() + ' à ' + endDate.format();
    }

    private static Decimal obterUnitPrice(SBQQ__QuoteLine__c linha) {
        switch on linha.SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c {
            when 'Adesão', 'Adição de Diárias', 'Renovação', 'Reativação' {		
                return linha.SBQQ__NetTotal__c;
            }
            when else {		  
                return linha.SBQQ__ListTotal__c;
            }
        }
    }
}
@isTest 
public class ParcelaSAPCalloutTest {

    @TestSetup 
    static void setup(){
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

        request = new Request_Parameters__c();
        request.Name = 'AtualizarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CancelarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    static void criarParcelaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
      	parcela.CardCode = 'SFdev-000732';
        parcela.BPL_IDAssignedToInvoice = '1';
        parcela.DocType = 'I';
        parcela.DocDueDate = '2023-04-02';
        parcela.DocDate = '2022-05-13';
        parcela.NumAtCard = 'SUB-';
        parcela.SequenceCode = '-2';
        parcela.ControlAccount = '112010011';
        parcela.SequenceSerial = '655103';

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = '000000';
        item.Quantity = 1;
        item.UnitPrice = 4150.44;
        item.Usage = '22';
        item.AgreementNo = '621703';
        item.AgreementRowNumber = '1';
        item.CostingCode2 = '17';
        item.U_TypeId = '1';
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
        
        for(integer i = 0; i < 12; i++){
            ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
            parcelinha.Total = 99;
            parcelinha.DueDate = Date.Today().addMonths(i);
            parcelinhas.add(parcelinha);
        }

        parcela.DocumentInstallments = parcelinhas;

        Test.startTest();
            ParcelaSAPCallout.Parcela parcelaCriada = parcelaSAPCallout.criarParcela(parcela);
        Test.stopTest();
        System.debug('parcelaCriada: ' + parcelaCriada);

        System.assertEquals('5015660', parcelaCriada.DocEntry);
        System.assertEquals('4319244', parcelaCriada.DocNum);
        System.assertEquals('7245385', parcelaCriada.TransNum);
        System.assertEquals(true, parcelaCriada.criada());
    }

    @isTest
    static void atualizaParcelaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        mockParcela.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/Invoices(5015660)', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log,token);
        Data dueDate = new Data();
        dueDate.DocDueDate = Date.Today();
        
        Test.startTest();
            Integer statusCode = parcelaSAPCallout.atualizar('5015660', JSON.serialize(dueDate,true));
        Test.stopTest();

        System.assertEquals(200, statusCode);
    }

    @isTest
    static void cancelarParcelaTest() {
        
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        multiStaticMock.addRequestMock('callout:SAP/Invoices(5015660)/Cancel', new MockCancelarParcelaSAP());

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log,token);

        Test.startTest();
            Integer statusCode = parcelaSAPCallout.cancelar('5015660');
        Test.stopTest();

        Assert.areEqual(204, statusCode);

    }

    @isTest
    static void obterParcelaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        mockParcela.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/Invoices(5015660)', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log,token);
        Data dueDate = new Data();
        dueDate.DocDueDate = Date.Today();
        
        Test.startTest();
            ParcelaSAPCallout.Parcela parcela = parcelaSAPCallout.obter('5015660');
        Test.stopTest();

        System.assertEquals('5015660', parcela.DocEntry);
    }

    @IsTest
    static void deveConsultarInvoicesNoSap(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();
        //consulta sem resultado;
        String urlConsulta = 'callout:SAP/Invoices';
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);
        Test.startTest();
       List<ParcelaSAPCallout.Parcela> parcelas =  parcelaSAPCallout.recuperarParcelas();
        Test.stopTest();
        
        Assert.isTrue(getInvoicesHttpCalloutMock.RequestCount == 1);
        Assert.isNotNull(parcelas);
        Assert.IsTrue(parcelas.size() == 0);

    }

    @IsTest
    static void deveConsultarInvoicesNoSapComFiltro(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();
        //consulta sem resultado;

        String urlConsulta = 'callout:SAP/Invoices?$filter=CardCode+eq+\'C0000034\'';
        
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);
        Test.startTest();
       List<ParcelaSAPCallout.Parcela> parcelas =  parcelaSAPCallout.recuperarParcelas('CardCode eq \'C0000034\'', null);
        Test.stopTest();
        
        Assert.isTrue(getInvoicesHttpCalloutMock.RequestCount == 1);
        Assert.isNotNull(parcelas);
       

    }

    @IsTest
    static void deveConsultarInvoicesNoSapComSelectDePropriedades(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();
        
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();

        parcela.CardCode = 'C0137586';
        parcela.DocEntry = '9197980';
        parcela.DocNum = '6533830';
        parcela.TransNum = '14366394';
        
        getInvoicesHttpCalloutMock.addItemResult(parcela);

        String urlConsulta = 'callout:SAP/Invoices?$select=CardCode,DocEntry,DocNum,TransNum';
        
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);
        Test.startTest();
       List<ParcelaSAPCallout.Parcela> parcelas =  parcelaSAPCallout.recuperarParcelas(null, 'CardCode,DocEntry,DocNum,TransNum');
        Test.stopTest();
        
        Assert.isTrue(getInvoicesHttpCalloutMock.RequestCount == 1);
        Assert.isNotNull(parcelas);
        Assert.isTrue(parcelas.size() == 1);

        ParcelaSAPCallout.Parcela parcelaRecuperada = parcelas.get(0);

        Assert.isNotNull(parcelaRecuperada.CardCode);
        Assert.isNotNull(parcelaRecuperada.DocEntry);
        Assert.isNotNull(parcelaRecuperada.DocNum);
        Assert.isNotNull(parcelaRecuperada.TransNum);

        Assert.isNull(parcelaRecuperada.DocDate);
        Assert.isNull(parcelaRecuperada.DocDueDate);

       

    }

    @IsTest
    static void deveLancarExcessaoDoSapCasoNaoTenhaSucessoNaConsulta(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock()
        .changeStatusCodeResponse(500);
        //consulta sem resultado;
        String urlConsulta = 'callout:SAP/Invoices';
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        try {
            ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);
            Test.startTest();
           List<ParcelaSAPCallout.Parcela> parcelas =  parcelaSAPCallout.recuperarParcelas();
            Test.stopTest();

            Assert.fail('deveria lançar um exceção do tipo CallOutSAPException');
        } 
        catch (CallOutSAPException ex) {
            Assert.isTrue(ex != null);
            Assert.isTrue(ex.getMessage().contains('Houve um erro ao tentar consultar as parcelas'));
        }
        catch (Exception ex) {
            Assert.fail('Não deveria disparar nenhum outro tipo de exceção');
        }
    }

    private class Data{
        public Date DocDueDate {get; set;}
    }

    public class MockCancelarParcelaSAP implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(204);
            res.setStatus('No Content');
            return res;
        }        
    }

}
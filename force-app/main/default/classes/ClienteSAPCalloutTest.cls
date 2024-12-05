/**
 * @Author: Bruno Pereira
 * @Descrição: Integração com o SAP para utilização dos dados.
 * @Data: 29/10/2021
 */

@isTest
public class ClienteSAPCalloutTest {

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);

		Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
		admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;	
		insert admHotelariaCidade;        

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'CriaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'AtualizaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ObterAbsIdPorCodigoIbge';
        request.Endpoint__c = '/SQLQueries(\'sql02\')/List';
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

        insert requests;
    }

    private  static Administracao_Hotelaria__c obterCidade () {

        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.CIDADES LIMIT 1];
    }

    private  static Administracao_Hotelaria__c obterHotel () {

        return [SELECT Id, Name FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];
    }

    private static String montarPath(String idSap){
        return '(\'' + idSap + '\')';
    }    

    @isTest static void cadastrarClienteSapSucesso(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.cadastrar(acc, formaPagamento, banco);
        Test.stopTest();

        System.assert(callout.responseSucesso());
    }
    
    @isTest static void cadastrarClienteJuridicoSapSucesso(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Numero_do_Documento_1__c = '58552245000101';
        acc.Tipo_do_Documento__c = CustomerDocumentType.CNPJ;

        update acc;

        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        MockBusinessPaternRequest mockCadastro = new MockBusinessPaternRequest(200);

        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.cadastrar(acc, formaPagamento, banco);
        Test.stopTest();

        System.assert(callout.responseSucesso());
        Assert.isNotNull(mockCadastro.requestBody);
        Assert.isTrue(mockCadastro.requestBody.BPFiscalTaxIDCollection.size() == 1);
        Assert.isTrue(mockCadastro.requestBody.BPFiscalTaxIDCollection.get(0).TaxId0 == acc.Numero_do_Documento_2__c);
        
    }
    

    @isTest static void cadastrarClienteSapFalha(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapFalhaResource');
        mockCadastro.setStatusCode(400);
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);        

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.cadastrar(acc, formaPagamento, banco);
        Test.stopTest();

        System.assert(!callout.responseSucesso());
    }

    @isTest 
    static void atualizaClienteSapSomenteConta(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapSucesso');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        callout.atualizar(acc);
        callout.salvarLogs();
        Test.stopTest();

        List<Log__c> logs = [Select Id From Log__c];

        System.assertEquals(3, logs.size());
    }

    @isTest 
    static void atualizaClienteSapComContaFormaPagamentoEBanco(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapSucesso');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.atualizar(acc,formaPagamento,banco);
        callout.salvarLogs();
        Test.stopTest();

        List<Log__c> logs = [Select Id From Log__c];

        System.assertEquals(2, logs.size());
    }

    @IsTest
    public static void cadastrarHotelSAPComSucessoTest () {
        
        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(false, obterCidade());
        admHotelariaHotel.Pendente_sincronizacao_SAP__c = true;
        admHotelariaHotel.Registro_inserido_SAP__c = false;
        insert admHotelariaHotel;

        admHotelariaHotel = obterHotel();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource'); // PostCadastroHotelSapResource
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		
        Test.startTest();
		
        BatchSincronizacaoHoteisSAP teste = new BatchSincronizacaoHoteisSAP();
		Id batchId = Database.executeBatch(teste,1);
        
        Test.stopTest();

        Administracao_Hotelaria__c hotelEnviadoSAP = [SELECT Id, Name, Pendente_sincronizacao_SAP__c, Registro_inserido_SAP__c FROM Administracao_Hotelaria__c 
                                                        WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];

		System.assert(!hotelEnviadoSAP.Pendente_sincronizacao_SAP__c, 'Deveria ser falso, o registro não foi atualizado no SAP');
        System.assert(hotelEnviadoSAP.Registro_inserido_SAP__c, 'Deveria ser verdadeiro, o registro não foi cadastrado no SAP');
    }

    @IsTest
    public static void atualizarHotelSAPComSucessoTest () {

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(false, obterCidade());
        admHotelariaHotel.Pendente_sincronizacao_SAP__c = true;
        admHotelariaHotel.Registro_inserido_SAP__c = true;
        insert admHotelariaHotel;

        admHotelariaHotel = obterHotel();
        
		MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockAtualizacao = new StaticResourceCalloutMock();
        mockAtualizacao.setStaticResource('PatchAtualizarCadastroHotelSapResource');
        System.debug('admHotelariaHotel.Name '+admHotelariaHotel.Name);
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners'+montarPath(admHotelariaHotel.Name), mockAtualizacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		
        Test.startTest();
		
        BatchSincronizacaoHoteisSAP teste = new BatchSincronizacaoHoteisSAP();
		Id batchId = Database.executeBatch(teste,1);
        
        Test.stopTest();

        Administracao_Hotelaria__c hotelEnviadoSAP = [SELECT Id, Name, Pendente_sincronizacao_SAP__c, Registro_inserido_SAP__c FROM Administracao_Hotelaria__c 
                                                        WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];

		System.assert(!hotelEnviadoSAP.Pendente_sincronizacao_SAP__c, 'Deveria ser falso, o registro não foi atualizado no SAP');
        System.assert(hotelEnviadoSAP.Registro_inserido_SAP__c, 'Deveria ser verdadeiro, o registro não foi cadastrado no SAP');
    }
    
    public class MockBusinessPaternRequest implements HttpCalloutMock {

        public List<HttpResponse> responses {get; private set;}
        public Integer httpStatusCode {get; private set;}
        public ClienteSAPCallout.Customer requestBody {get; private set;}


        private StaticResourceRepository staticResourceRepo;
       
       public  MockBusinessPaternRequest(Integer httpStatusCode) {

            this.responses = new List<HttpResponse>();
            this.httpStatusCode = httpStatusCode;
            this.staticResourceRepo = new StaticResourceRepository();
       }

        public System.HttpResponse respond(System.HttpRequest httpRequest) {

            HttpResponse res =  new HttpResponse();

            this.requestBody = (ClienteSAPCallout.Customer)JSON.deserialize(httpRequest.getBody(), ClienteSAPCallout.Customer.class);

            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(this.httpStatusCode);

            if(this.httpStatusCode == 200) {

                StaticResource modelo = this.staticResourceRepo.obterPeloNome('PostCadastroSapResource');
                res.setBody(modelo.Body.toString());
                
            }

            this.responses.add(res);

            return res;
        
        }

        
    }
}
@isTest
public class PeriodoVindiCalloutTest {
   
    @TestSetup
    static void makeData(){
        
        Request_Parameters__c atualizaVindiPeriodRequest = new Request_Parameters__c ();
        atualizaVindiPeriodRequest.Name = 'AtualizarPeriodoVindi';
        atualizaVindiPeriodRequest.Endpoint__c = '/periods/{id}';
        atualizaVindiPeriodRequest.Content_Type__c = 'Application/json';
        atualizaVindiPeriodRequest.Method__c = 'POST';
        atualizaVindiPeriodRequest.TimeOut__c = 20000;
        atualizaVindiPeriodRequest.Named_Credential__c = 'Vindi';
        
        Request_Parameters__c consultarPeriodosVindiRequest = new Request_Parameters__c ();
        consultarPeriodosVindiRequest.Name = 'ConsultarPeriodosVindi';
        consultarPeriodosVindiRequest.Endpoint__c = '/periods';
        consultarPeriodosVindiRequest.Content_Type__c = 'Application/json';
        consultarPeriodosVindiRequest.Method__c = 'GET';
        consultarPeriodosVindiRequest.TimeOut__c = 20000;
        consultarPeriodosVindiRequest.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {atualizaVindiPeriodRequest , consultarPeriodosVindiRequest};

    }

    @IsTest
    static void deveDeserializarCorretamenteOObjetoDaClassePeriodDoCallout(){
        

        String jsonString = '{"id":12971563,"billing_at":"2024-04-23T00:00:00.000-03:00","cycle":1,"start_at":"2024-04-27T00:00:00.000-03:00","end_at":"2024-05-26T23:59:59.000-03:00","duration":2591999,"subscription":{"id":913756,"code":null,"plan":{"id":63984,"name":"Montreal Viagens","code":null},"customer":{"id":1894021,"name":"Converter Clientes 4","email":"converter@cliente4.com","code":null}},"created_at":"2024-04-23T12:15:39.000-03:00","updated_at":"2024-04-23T12:16:15.000-03:00"}';
        PeriodoVindiCallout.Period periodoEsperado = null;
        try {
            Test.startTest();
            periodoEsperado = (PeriodoVindiCallout.Period)JSON.deserialize(jsonString, PeriodoVindiCallout.Period.class);
            Test.stopTest();
        } catch (Exception ex) {
            Assert.fail(ex.getMessage());
        }
       
        Assert.isNotNull(periodoEsperado, 'O período não deveira ser nulo');
    }

    @IsTest
    static void deveConsultarUmaListaDePeriodosComSucesso(){
        

        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();

        PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

        List<PeriodoVindiCallout.Period> periods = vindiCallOut.listarPeriodosPeloIdAssinatura(idAssinatura);

        Test.stopTest();
        
        Assert.isTrue(mock.responses.size() > 0);
        Assert.isNotNull(periods);
        
    
    }


    @IsTest
    static void deveDispararExcecaoSeResponseForError500(){
        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 500);

        Test.setMock(HttpCalloutMock.class, mock);
        
        try {
            Test.startTest();
            
            PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());
            
            List<PeriodoVindiCallout.Period> periods = vindiCallOut.listarPeriodosPeloIdAssinatura(idAssinatura);
            
            Test.stopTest();

            Assert.fail('Deveria ter disparado a exception');
        } catch (CallOutVindiException ex) {
            Assert.isNotNull(ex, 'Deveria disparar uma exception não nula');
        }
        catch(Exception ex) {
            Assert.fail('Não deveria ter disparado uma exception generica');
        }
    }

    @IsTest
    static void deveInstanciarCorretamenteUmComandodeUpdateParaPeriodo(){
        
        PeriodoVindiCallout.Period periodo = new PeriodoVindiCallout.Period();

        periodo.id = 1;
        periodo.start_at = CSUtils.convertDateToDatetime(Date.today().addMonths(-1));
        periodo.end_at = CSUtils.convertDateToDatetime(Date.today());
        periodo.cycle = 1;
        periodo.billing_at = CSUtils.convertDateToDatetime(Date.today().addMonths(-1));

        Test.startTest();
        PeriodoVindiCallout.UpdatePeriodCommand command = periodo.createUpdateCommand();
        Test.stopTest();

        Assert.isNotNull(command);
        Assert.areEqual(Json.serialize(periodo.end_at), command.end_at);
        
    }
   

    @IsTest
    static void deveAlterarDataFimDePeriodo() {
        
        PeriodoVindiCallout.Period periodo = new PeriodoVindiCallout.Period();

        periodo.id = 1;
        periodo.start_at = CSUtils.convertDateToDatetime(Date.today().addMonths(-1));
        periodo.end_at = CSUtils.convertDateToDatetime(Date.today());
        periodo.cycle = 1;
        periodo.billing_at = CSUtils.convertDateToDatetime(Date.today().addMonths(-1));

        Datetime dataEsperada = (Datetime)Datetime.now().addDays(1).date();

        Test.startTest();
        PeriodoVindiCallout.UpdatePeriodCommand command = periodo.createUpdateCommand().changeEndAt(dataEsperada);
        Test.stopTest();


        Assert.areEqual(Json.serialize(dataEsperada), command.end_at);

    }

    @IsTest
    static void deveAtualizarCorretamenteADataFimDoPeriodo(){
        
        PeriodoVindiCallout.Period periodoTarget = new PeriodoVindiCallout.Period();

        periodoTarget.id = 1;
        periodoTarget.start_at = Date.today().addMonths(-1);
        periodoTarget.end_at = Date.today();
        periodoTarget.cycle = 1;
        periodoTarget.billing_at = Date.today().addMonths(-1);

        Datetime dataEsperada = Datetime.valueOf(periodoTarget.end_at.addDays(5));

        PeriodoVindiCallout.UpdatePeriodCommand updateCommand = periodoTarget.createUpdateCommand();

        updateCommand.changeEndAt(dataEsperada);

        MockPeriodUpdateRequest mock = new MockPeriodUpdateRequest(periodoTarget, 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

            PeriodoVindiCallout.Period result = vindiCallOut.atualizarPeriodo(periodoTarget.id, updateCommand);

        Test.stopTest();

        Assert.isTrue(mock.responses.size() > 0);
        Assert.isNotNull(result);
        Assert.areEqual(dataEsperada, result.end_at);
        
    }

    @IsTest
    static void deveEnviarCorretamenteOIddePeriodoNaAtualizacaodeDataFim(){

        String idEsperado = '13215302';
        
        PeriodoVindiCallout.Period periodoTarget = new PeriodoVindiCallout.Period();

        periodoTarget.id = Integer.valueOf(idEsperado);
        periodoTarget.start_at = Date.today().addMonths(-1);
        periodoTarget.end_at = Date.today();
        periodoTarget.cycle = 1;
        periodoTarget.billing_at = Date.today().addMonths(-1);

        Datetime dataEsperada = Datetime.valueOf(periodoTarget.end_at.addDays(5));

        PeriodoVindiCallout.UpdatePeriodCommand updateCommand = periodoTarget.createUpdateCommand();

        updateCommand.changeEndAt(dataEsperada);

        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(periodoTarget, 200);

        mock.addRequestMock('callout:Vindi/periods/' + idEsperado, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

            PeriodoVindiCallout.Period result = vindiCallOut.atualizarPeriodo(periodoTarget.id, updateCommand);

        Test.stopTest();

        Assert.isTrue(mockUpdateRequest.responses.size() == 1, 'Deveria requisitar a atualização do período com id ' + idEsperado);


        Assert.isNotNull(result);
        Assert.areEqual(dataEsperada, result.end_at);
        
    }

<<<<<<< HEAD
=======
    @isTest
    static void obterCicloPeloIdAssinaturaTest() {

        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();

        PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

        Integer ciclo = vindiCallOut.obterCicloPeloIdAssinatura(idAssinatura, 'desc');

        Test.stopTest();

        Assert.isNotNull(ciclo);
    }

    @isTest
    public static void obterPrimeiroCicloPeloIdAssinaturaTest() {

        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();

        PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

        Integer ciclo = vindiCallOut.obterPrimeiroCicloPeloIdAssinatura(idAssinatura);

        Test.stopTest();

        Assert.isNotNull(ciclo);        
    }

    @isTest
    public static void obterUltimoCicloPeloIdAssinaturaTest() {

        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();

        PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout(new Log());

        Integer ciclo = vindiCallOut.obterUltimoCicloPeloIdAssinatura(idAssinatura);

        Test.stopTest();

        Assert.isNotNull(ciclo);        
    }

    @isTest
    public static void obterUsosPorPeriodoTest() {

        Integer periodId = 12345;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
        mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods/12345/usages', mockObterUsosPorPeriodoResource);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PeriodoVindiCallout periodoVindiCallOut = new PeriodoVindiCallout(new Log());
        PeriodoVindiCallout.VindiUsageResponse usageResponse = periodoVindiCallOut.obterUsosPorPeriodo(periodId);
        Test.stopTest();

        Assert.isNotNull(usageResponse.usages);
        Assert.isNotNull(usageResponse.usages[0].id);
        Assert.isNotNull(usageResponse.usages[0].created_at);
        Assert.isNotNull(usageResponse.usages[0].product_item.id);
        Assert.isNull(usageResponse.usages[0].bill);
    }

    @isTest
    public static void obterPeriodosFuturosTest() {

        String idAssinatura = '73839443';
        Date dataDeCorte = Date.newInstance(2026, 09, 01);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
        mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A73839443+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PeriodoVindiCallout periodoVindiCallOut = new PeriodoVindiCallout(new Log());
        PeriodoVindiCallout.VindiPeriodResponse periodResponse = periodoVindiCallOut.obterPeriodosFuturos(idAssinatura, dataDeCorte);
        Test.stopTest();

        Assert.isNotNull(periodResponse);
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public class MockPeriodUpdateRequest implements HttpCalloutMock {
        public List<HttpResponse> responses {get; private set;}
        public List<PeriodoVindiCallout.UpdatePeriodCommand> comands {get; private set;}
        private PeriodoVindiCallout.Period targetPeriod;
        public Integer httpStatusCode {get; private set;}

        public MockPeriodUpdateRequest(PeriodoVindiCallout.Period targetPeriod, Integer httpStatusCode) {
            
            this.responses = new List<HttpResponse>();
            this.comands = new List<PeriodoVindiCallout.UpdatePeriodCommand>(); 
            this.targetPeriod = targetPeriod;
            this.httpStatusCode = httpStatusCode;
        }

        public System.HttpResponse respond(System.HttpRequest httpRequest) {

            PeriodoVindiCallout.UpdatePeriodCommand command =  (PeriodoVindiCallout.UpdatePeriodCommand) JSON.deserialize(httpRequest.getBody(), PeriodoVindiCallout.UpdatePeriodCommand.class);
          
            this.comands.add(command);
          
            HttpResponse res =  new HttpResponse();

            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(this.httpStatusCode);

            if(this.httpStatusCode == 200) {
                PeriodoVindiCallout.VindiPeriodResponse body = new PeriodoVindiCallout.VindiPeriodResponse();
                PeriodoVindiCallout.Period period = new PeriodoVindiCallout.Period();

                period.cycle = targetPeriod.cycle;
                period.id = targetPeriod.id;
                period.start_at = targetPeriod.start_at;
                period.billing_at = targetPeriod.billing_at;


                if(command.end_at != null) {
                    period.end_at = (DateTime)JSON.deserialize(command.end_at, Datetime.class);
                }

                body.period = period;

                res.setBody(JSON.serialize(body, true));
            }

            this.responses.add(res);

            return res;
        
        }
    }

    public class MockPeriodGetListRequest implements HttpCalloutMock {

        public List<HttpResponse> responses {get; private set;}
        public Integer httpStatusCode {get; private set;}

        public List<PeriodoVindiCallout.Period> periods {get; set;}
       
       public  MockPeriodGetListRequest(Datetime inicio, Integer httpStatusCode) {

            this.responses = new List<HttpResponse>();
            this.periods = new List<PeriodoVindiCallout.Period>();
            this.httpStatusCode = httpStatusCode;

            Datetime dataAtual = inicio;
            Integer seedId = 161875952;

            PeriodoVindiCallout.Period periodo= null;
            Integer count = 1;

             while (periodo == null || CustomDate.today().addDays(2) > periodo.end_at) {
                periodo = new PeriodoVindiCallout.Period();

                periodo.id = seedId + count;
                periodo.cycle = count;
                periodo.start_at = dataAtual;
                periodo.end_at = dataAtual.addMonths(1).addDays(-1);
                periodo.billing_at = dataAtual;

                periods.add(periodo);

                dataAtual = dataAtual.addMonths(1);
                count += 1;
             }

             periods.sort(new ComparadorPorCicloDesc());

            
       }

        public System.HttpResponse respond(System.HttpRequest httpRequest) {

            HttpResponse res =  new HttpResponse();

            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(this.httpStatusCode);

            if(this.httpStatusCode == 200) {

                PeriodoVindiCallout.VindiPeriodResponse body = new PeriodoVindiCallout.VindiPeriodResponse();
                body.periods = this.periods;
                
                res.setBody(JSON.serialize(body, true));
                res.setHeader('Total', String.valueOf(this.periods.size()));
            }

            this.responses.add(res);

            return res;
        
        }

        
    }

    public class ComparadorPorCicloDesc implements Comparator<PeriodoVindiCallout.Period> {
        public Integer compare(PeriodoVindiCallout.Period pA, PeriodoVindiCallout.Period pB) {
           

            if (pB.cycle > PA.cycle) {
                return 1;
            } else if (pB.cycle < pA.cycle) {
                return -1;
            } else {
                return 0;
            }
        }
    }

}
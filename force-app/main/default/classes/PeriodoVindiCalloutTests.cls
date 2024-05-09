
@isTest
public class PeriodoVindiCalloutTests {
    public PeriodoVindiCalloutTests() {

    }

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
        consultarPeriodosVindiRequest.Name = 'ConsultarPeridosVindi';
        consultarPeriodosVindiRequest.Endpoint__c = '/periods';
        consultarPeriodosVindiRequest.Content_Type__c = 'Application/json';
        consultarPeriodosVindiRequest.Method__c = 'GET';
        consultarPeriodosVindiRequest.TimeOut__c = 20000;
        consultarPeriodosVindiRequest.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {atualizaVindiPeriodRequest , consultarPeriodosVindiRequest};

    }

    @IsTest
    static void DeveConsultarUmaListaDePeriodosComSucesso(){
        

        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();

        PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout();

        List<PeriodoVindiCallout.Period> periods = vindiCallOut.ListarPeriodosPeloIdAssinatura(idAssinatura);

        Test.stopTest();
        
        Assert.isTrue(mock.responses.size() > 0);
        Assert.isNotNull(periods);
        
    
    }


    @IsTest
    static void DeveDispararExcecaoSeResponseForError500(){
        String idAssinatura = '73839443';

        MockPeriodGetListRequest mock = new MockPeriodGetListRequest(Date.today().addMonths(-15), 500);

        Test.setMock(HttpCalloutMock.class, mock);
        
        try {
            Test.startTest();
            
            PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout();
            
            List<PeriodoVindiCallout.Period> periods = vindiCallOut.ListarPeriodosPeloIdAssinatura(idAssinatura);
            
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
    static void DeveInstanciarCorretamenteUmComandodeUpdateParaPeriodo(){
        
        PeriodoVindiCallout.Period periodo = new PeriodoVindiCallout.Period();

        periodo.id = 1;
        periodo.start_at = Date.today().addMonths(-1);
        periodo.end_at = Date.today();
        periodo.cycle = 1;
        periodo.billing_at = Date.today().addMonths(-1);

        Test.startTest();
        PeriodoVindiCallout.UpdatePeriodCommand command = periodo.CreateUpdateCommand();
        Test.stopTest();

        Assert.isNotNull(command);
        Assert.areEqual(CSUtils.formatDateTimeUTC(periodo.billing_at), command.billing_at);
        Assert.areEqual(CSUtils.formatDateTimeUTC(periodo.end_at), command.end_at);
        
    }
   

    @IsTest
    static void DeveAlterarDataFimDePeriodo(){
        
        PeriodoVindiCallout.Period periodo = new PeriodoVindiCallout.Period();

        periodo.id = 1;
        periodo.start_at = Date.today().addMonths(-1);
        periodo.end_at = Date.today();
        periodo.cycle = 1;
        periodo.billing_at = Date.today().addMonths(-1);

        Date dataEsperada = Date.today().addDays(1);

        Test.startTest();
        PeriodoVindiCallout.UpdatePeriodCommand command = periodo.CreateUpdateCommand().ChangeEndAt(dataEsperada);
        Test.stopTest();

        Date actual = Date.valueOf(command.end_at);

        Assert.areEqual(dataEsperada, actual);

    }

    @IsTest
    static void DeveAlterarDataCobrancaCorretamente(){
        
        PeriodoVindiCallout.Period periodo = new PeriodoVindiCallout.Period();

        periodo.id = 1;
        periodo.start_at = Date.today().addMonths(-1);
        periodo.end_at = Date.today();
        periodo.cycle = 1;
        periodo.billing_at = Date.today().addMonths(-1);

        Date dataEsperada = periodo.billing_at.addDays(5);

        Test.startTest();
        PeriodoVindiCallout.UpdatePeriodCommand command = periodo.CreateUpdateCommand().ChangeBillingAt(dataEsperada);
        Test.stopTest();

        Date actual = Date.valueOf(command.billing_at);

        Assert.areEqual(dataEsperada, actual);

    }

    @IsTest
    static void deveAtualizarCorretamenteADataFimDoPeriodo(){
        
        PeriodoVindiCallout.Period periodoTarget = new PeriodoVindiCallout.Period();

        periodoTarget.id = 1;
        periodoTarget.start_at = Date.today().addMonths(-1);
        periodoTarget.end_at = Date.today();
        periodoTarget.cycle = 1;
        periodoTarget.billing_at = Date.today().addMonths(-1);

        Date dataEsperada = periodoTarget.end_at.addDays(5);

        PeriodoVindiCallout.UpdatePeriodCommand updateCommand = periodoTarget.CreateUpdateCommand();

        updateCommand.ChangeEndAt(dataEsperada);

        MockPeriodUpdateRequest mock = new MockPeriodUpdateRequest(periodoTarget, 200);

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            PeriodoVindiCallout vindiCallOut = new PeriodoVindiCallout();

            PeriodoVindiCallout.Period result = vindiCallOut.AtualisarPeriodo(periodoTarget.id, updateCommand);

        Test.stopTest();

        Assert.isTrue(mock.responses.size() > 0);
        Assert.isNotNull(result);
        Assert.areEqual(dataEsperada, result.end_at);
        
    }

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

                if(command.billing_at != null) {
                    period.billing_at = Date.valueOf(command.billing_at);
                }

                if(command.end_at != null) {
                    period.end_at = Date.valueOf(command.end_at);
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
       
       public  MockPeriodGetListRequest(Date inicio, Integer httpStatusCode) {

            this.responses = new List<HttpResponse>();
            this.periods = new List<PeriodoVindiCallout.Period>();
            this.httpStatusCode = httpStatusCode;

            Date dataAtual = inicio;
            Double seedId = 161875952;

            PeriodoVindiCallout.Period periodo= null;
            Integer count = 1;

             while (periodo == null || CustomDate.today().addDays(2) > periodo.end_at) {
                periodo = new PeriodoVindiCallout.Period();

                periodo.id = seedId + Double.valueOf(count);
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
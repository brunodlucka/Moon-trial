
@isTest
public class GerarParcTxProrrogacaoSAPTest {
    public GerarParcTxProrrogacaoSAPTest() {

    }

    @TestSetup
    static void makeData(){

    }

    @isTest
    static void deveIdentificarItemDeManutencaoDoTipoTaxaDeProrrogacaoSemParcelao(){
        
        SchedulableContext ctx = new FakeSchedulableContext();
        Test.startTest();
        GerarParcelaTaxaProrrogacaoSAPScheduler gerarParcelaSAPScheduler = new GerarParcelaTaxaProrrogacaoSAPScheduler();
        gerarParcelaSAPScheduler.execute(ctx);

        Test.stopTest();
        
    }

    public class FakeSchedulableContext implements SchedulableContext {
        public Id getTriggerId() {
            return Id.valueOf('0018B00000NoHqgQAF');
        }
    }
}
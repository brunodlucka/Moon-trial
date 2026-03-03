@isTest
public class AbatimentoFaturasInadimplentesTest {

    @TestSetup
    static void makeData(){
        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
    }
    
    @isTest
    public static void obterFaturasEmAtrasoTeste(){
        
        List<AbatimentoFaturasInadimplentesController.FlowInputs> inputs = new List<AbatimentoFaturasInadimplentesController.FlowInputs>();
        AbatimentoFaturasInadimplentesController.FlowInputs input = new AbatimentoFaturasInadimplentesController.FlowInputs();
        input.assinaturaVindiId = '566857';
        input.tipoOperacao = 'Consulta Elegibilidade';
        inputs.add(input);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            AbatimentoFaturasInadimplentesController.obterFaturasEmAtraso(inputs);
        Test.stopTest();

    }
}
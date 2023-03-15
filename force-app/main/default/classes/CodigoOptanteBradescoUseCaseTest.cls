@isTest
public class CodigoOptanteBradescoUseCaseTest {

    @TestSetup
    static void makeData(){
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'CodigoOptanteBradesco';
        empresa.Valor__c = '271187';
        insert empresa;
    }

    @isTest
    static void testObterAtualizarCodigoOptanteBradesco() {
        CodigoOptanteBradescoUseCase useCase = new CodigoOptanteBradescoUseCase();

        Test.startTest();
        String novoCodigoOptante = useCase.obterCodigoOptanteBradesco();
        useCase.atualizarCodigoOptanteBradesco();
        Test.stopTest();

        Empresa__c empresa = [SELECT Id, Valor__c FROM Empresa__c WHERE Name = 'CodigoOptanteBradesco' LIMIT 1];

        System.assertEquals('271188', novoCodigoOptante);
        System.assertEquals('271188', empresa.Valor__c);
    }
}
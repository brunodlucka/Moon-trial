/* Author: Bruno Pereira
   Date: 06/04/2022
   Class: SPbjectRepository
*/
@isTest
public class SObjectRepositoryTest {
    @isTest
    public static void getCustomSaveResult_TEST() {
		String classe = 'ClasseTestExecucaoAgendada';
        List<Account> contas = new List<Account>();
        
        Account conta = TestUtils.criarConta(true);
        conta.Name = 'Teste update';
        Account conta2 = TestUtils.criarConta(false);
        conta2.Email__c = 'testeup@teste.com';
        conta2.Numero_do_Documento_1__c = '74051974855';
        conta2.Name = 'Teste update2';
    	insert conta2;
        conta2.Email__c = 'email@test.com';
		contas.add(conta);
        contas.add(conta2);
        
 		List<Database.SaveResult> resultados = Database.update(contas,false);   

        Test.startTest();
        SObjectRepository.CustomSaveResult csResult = new SObjectRepository().getCustomSaveResult(resultados);
        Test.StopTest();

        System.assert(csResult != null);
    }
}
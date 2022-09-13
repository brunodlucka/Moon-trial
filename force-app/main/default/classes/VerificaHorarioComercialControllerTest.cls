@isTest
public class VerificaHorarioComercialControllerTest {

    @isTest
    public static void executarTest() {
        String nome = 'Chatbot';
        List<Boolean> retornoDaController = VerificaHorarioComercialController.executar(new List<String>{nome});

        BusinessHours bh = [SELECT Id, Name FROM BusinessHours WHERE Name =: nome];

        if(BusinessHours.isWithin(bh.Id, Datetime.now())) {
            System.assertEquals(retornoDaController.get(0), true, 'Deveria ser verdadeiro');
        }
        else {
            System.assertEquals(retornoDaController.get(0), false, 'Deveria ser falso');
        }
    }

    @isTest
    public static void cenarioExcecaoTest() {
        String nome = 'HorarioComercialInexistente';
        List<Boolean> retornoDaController = VerificaHorarioComercialController.executar(new List<String>{nome});

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        System.assertEquals(retornoDaController.get(0), false, 'Deveria retornar falso');
        System.assert(log != null, 'Deveria existir um log de exceção');
    }
}
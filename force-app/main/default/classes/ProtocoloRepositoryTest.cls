@isTest
public class ProtocoloRepositoryTest {
    public static final String PROTOCOLO_ID_INEXISTENTE = 'a1Z05000000DctEEAS';
    
    @TestSetup
    static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;
    }

    @isTest
    static void obterPorIdProtocolo() {
        Protocolo__c protocolId = [SELECT ID FROM Protocolo__c];

        Test.startTest();
        Protocolo__c protocol = new ProtocoloRepository().obterPorId(protocolId.Id);
        Test.stopTest();

        System.assert(protocol != null);
    }

    @isTest
    static void obterPorIdProtocolo_FAIL() {

        Test.startTest();
        Protocolo__c protocol = new ProtocoloRepository().obterPorId(PROTOCOLO_ID_INEXISTENTE);
        Test.stopTest();

        System.assert(protocol == null);
    }
    
    @isTest
    static void obterComContaPelosIdsTest() {
        Protocolo__c protocolo = [SELECT ID FROM Protocolo__c];

        Test.startTest();
        List<Protocolo__c> protocolos = new ProtocoloRepository().obterComContaPelosIds(new List<Id>{protocolo.Id});
        Test.stopTest();

        System.assert(!protocolos.isEmpty());
    }

    @isTest
    static void obterUltimoProtocoloCriadoDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        Protocolo__c protocol = new ProtocoloRepository().obterUltimoProtocoloCriadoDa(conta);
        Test.stopTest();

        System.assert(protocol != null);
    }
}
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
        Protocolo__c protocolID = [SELECT ID FROM Protocolo__c];

        Test.startTest();
        Protocolo__c protocol = new ProtocoloRepository().obterPorId(protocolID.Id);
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
}
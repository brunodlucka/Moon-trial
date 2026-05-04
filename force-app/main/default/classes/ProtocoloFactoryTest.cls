@isTest
public class ProtocoloFactoryTest {
    
    @isTest
    public static void criarProtocolo() {
        Id contaId = '500HZ000001O2g1YAC';
        Id contatoId = '500HZ000001O2g1YAC';
        String origem = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;

        Protocolo__c protocolo = new ProtocoloFactory().criarProtocolo(contaId, contatoId, origem);
        System.assert(protocolo != null);
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

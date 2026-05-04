public class ProtocoloFactory {

    public Protocolo__c criarProtocolo (Id contaId, Id contatoId, String origem) {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = contaId;
        protocolo.Contato__c = contatoId;
        protocolo.Origem__c = origem;
        return protocolo;
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

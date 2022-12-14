public class ProtocoloFactory {

    public Protocolo__c criarProtocolo (Id contaId, Id contatoId, String origem) {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = contaId;
        protocolo.Contato__c = contatoId;
        protocolo.Origem__c = origem;
        return protocolo;
    }
}

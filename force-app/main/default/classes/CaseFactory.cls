public class CaseFactory {
    public Case criarCasoDeAtendimento (
        Id idDaConta, Id idDoProtocolo, Id idDoAssunto
    ) {
        Case caso = new Case();

        caso.Priority = 'Baixa';
        caso.Status = 'Finalizado';
        caso.Categoria__c = 'Solicitação';
        caso.Tipo_de_atendimento__c = 'Receptivo';
        
        caso.AccountId = idDaConta;

        caso.Assunto__c = idDoAssunto;
        caso.Protocolo__c = idDoProtocolo;

        return caso;
    }
}
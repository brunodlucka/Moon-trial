public class CaseFactory {
    public Case criarCasoPortalFinanceiro(
        Id idDaConta,Id idDoContato , Id idDoProtocolo, Id idDoAssunto, String tema, Id idTipoRegistro
    ){
        Case caso = new Case();

        caso.Priority = CasePickListsValues.PRIORIDADE_BAIXA;
        caso.Status = CasePickListsValues.FINALIZADO;
        caso.Categoria__c = CasePickListsValues.SOLICITACAO;
        caso.AccountId = idDaConta;
        caso.ContactId = idDoContato;
        
        caso.Tema__c = tema;
        caso.Assunto__c = idDoAssunto;
        caso.Protocolo__c = idDoProtocolo;
        caso.RecordTypeId = idTipoRegistro;
        
        caso.Origin = CasePickListsValues.PORTAL_CLIENTE;

        return caso;
    }
    public Case criarCasoDeAtendimento (
        Id idDaConta, Id idDoProtocolo, Id idDoAssunto
    ) {
        Case caso = new Case();

        caso.Priority = CasePickListsValues.PRIORIDADE_BAIXA;
        caso.Status = CasePickListsValues.FINALIZADO;
        caso.Categoria__c = CasePickListsValues.SOLICITACAO;
        caso.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        
        caso.AccountId = idDaConta;
        
        caso.Assunto__c = idDoAssunto;
        caso.Protocolo__c = idDoProtocolo;
        
        caso.Origin = CasePickListsValues.URA;

        return caso;
    }

    public Case criarCasoDeAlteracaoHospede (
        Id idDaConta, Id idDoProtocolo, Id idDoAssunto, Id idTipoRegistro, Id idContato, Id idResgate
    ) {
        Case caso = new Case();

        caso.RecordTypeId = idTipoRegistro;
        caso.Protocolo__c = idDoProtocolo;
        caso.AccountId = idDaConta;
        caso.ContactId = idContato;
        caso.Assunto__c = idDoAssunto;
        caso.Status = CasePickListsValues.FINALIZADO;
        caso.Resgate__c = idResgate;

        return caso;
    }
}
public class CaseFactory {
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
    
    // Bloco de Codigo Adicionado por Maximiliano Alvarenga
    // 16/09/2022
    public Case criarCasoDeAlteracaoHospede (
        Id idDaConta, Id idDoProtocolo, Id idDoAssunto, Id idTipoRegistro, Id idContato
    ) {
        Case caso = new Case();
		
        caso.RecordTypeId = idTipoRegistro;
        caso.Protocolo__c = idDoProtocolo;
        caso.AccountId = idDaConta;
        caso.ContactId = idContato;
        caso.Assunto__c = idDoAssunto;
        caso.Status = CasePickListsValues.FINALIZADO;

        return caso;
    }
}
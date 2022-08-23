public class AdministracaodeAssuntosRepository extends AbstractRepository {

    public Administracao_de_Assuntos__c obterPor(String tipoDoWebhook) {
        List<Administracao_de_Assuntos__c> assuntos = [SELECT Id,
                                                            Ativo__c,
                                                            Direito__c,
                                                            Name,
                                                            Status_inicial__c,
                                                            Segmentacao_URA__c,
                                                            Tipo_do_Webhook__c
        FROM Administracao_de_Assuntos__c 
        WHERE Tipo_do_Webhook__c =: tipoDoWebhook
        AND Ativo__c = true];

        if (assuntos.size() > 0) {
            return assuntos[0];
        }
        return null;
    }

    public Administracao_de_Assuntos__c obterPorIdExterno(String idExterno){
        List<Administracao_de_Assuntos__c> assuntos = [SELECT Id,
                                                            Ativo__c,
                                                            Direito__c,
                                                            Name,
                                                            Status_inicial__c,
                                                            Segmentacao_URA__c,
                                                            Tipo_do_Webhook__c,
                                                            Id_externo__c
        FROM Administracao_de_Assuntos__c 
        WHERE Id_externo__c =: idExterno
        AND Ativo__c = true];

        if (assuntos.size() > 0) {
            return assuntos[0];
        }
        return null;
    }
}
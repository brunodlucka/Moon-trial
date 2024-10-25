/**
 * Controller para abastecer a fonte de dados utilizada no componente LWC tabelaComplementoSAP. (8086)
 * Autor: Leonardo Barão
 * Data: 02/09/2024
 */
public without sharing class ComplementoSAPController {
    
    @AuraEnabled
    public static List<ComplementoSAP__b> obterDocsTransacionaisComplementoSAP(Id resgateId) {
        try {
            return [SELECT Resgate__c, TipoDocumento__c, DocEntry__c, DocNum__c, TransNum__c 
                    FROM ComplementoSAP__b WHERE Resgate__c =: resgateId];
        } catch (Exception e) { throw new AuraHandledException(e.getMessage()); }
    }

    public static Boolean precisaCriarRegistroComplementoSAP(Id resgateId, String tipoDocumento) {
        List<ComplementoSAP__b> listComplemento = [SELECT Resgate__c, TipoDocumento__c FROM ComplementoSAP__b WHERE Resgate__c =: resgateId AND TipoDocumento__c =: tipoDocumento];

        return listComplemento.isEmpty();
    }
}
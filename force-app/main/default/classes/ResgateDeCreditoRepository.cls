public class ResgateDeCreditoRepository extends AbstractRepository {

    public List<Resgate_de_Credito__c> obterPorResgates(List<String> resgatesIds) {
        return [SELECT Id
            		FROM Resgate_de_Credito__c
                	WHERE Resgate__c IN: resgatesIds];
    }

    public List<Resgate_de_Credito__c> obterResgatesDeCreditoParaReconciliacao(Id cartaCreditoId) {
        return [SELECT Id, 
                        Carta_de_credito__c,
                        Carta_de_credito__r.DocEntry_SAP__c,
                        Carta_de_credito__r.TransNum_SAP__c,
                        QuoteLine__c,
                        QuoteLine__r.DocEntry__c,
                        QuoteLine__r.TransNum__c,
<<<<<<< HEAD
                        QuoteLine__r.IdVindiItemAssinatura__c,
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                        ItemDeManutencao__c,
                        ItemDeManutencao__r.DocEntry__c,
                        ItemDeManutencao__r.TransNum__c,
                        ItemDeManutencao__r.RecordTypeId,
                        ItemDeManutencao__r.Assinatura__r.Name,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        Valor_resgatado__c,
                        ReconNum__c,
                        RecordTypeId
                FROM Resgate_de_Credito__c
                WHERE Carta_de_credito__c =: cartaCreditoId
                AND ReconNum__c = null];
    }
}
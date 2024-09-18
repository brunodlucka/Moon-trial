/**
 * Repository para realizar as querys no BigObject ResgateCancelado__b (Criado pela demanda do complemento #7578).
 * Autor: Leonardo Barão
 * Data: 23/08/2024
 */
public class ResgateCanceladoRepository extends AbstractRepository {   
    public List<ResgateCancelado__b> retornaRegistrosResgateCancelado(Id resgateId) {
        return [SELECT Resgate__c, Assinatura__c, QuantidadeDiarias__c, ValorResgate__c
                 FROM ResgateCancelado__b WHERE Resgate__c =: resgateId];
    }
}
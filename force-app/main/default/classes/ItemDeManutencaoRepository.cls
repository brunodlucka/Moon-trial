public class ItemDeManutencaoRepository extends AbstractRepository {
    public Item_de_manutencao__c obterPorId(Id itemDeManutencaoId) {
        List<Item_de_manutencao__c> itens = [SELECT Id,
                                                Assinatura__c,
                                                Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                                                Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                                                Caso__c,
                                                Conta__c,
                                                Conta__r.Id_SAP__c,
                                                Conta__r.Id_SAP_txt__c,
                                                Assinatura_reconciliada__c,
                                                Diarias_utilizadas_reconciliadas__c,
                                                Multa_nao_compensatoria_reconciliada__c,
                                                DocEntry__c,
                                                DocEntry_primario__c,
                                                DocEntry_secundario__c,
                                                DocNum__c,
                                                DocNum_primario__c,
                                                DocNum_secundario__c,
                                                RecordTypeId,
                                                TransNum__c,
                                                TransNum_primario__c,
                                                TransNum_secundario__c,
                                                Valor__c,
                                                Valor_primario__c,
                                                Valor_secundario__c
                                            FROM Item_de_manutencao__c
                                            WHERE Id =: itemDeManutencaoId];  
        
        if (!itens.isEmpty()) {
            return itens[0];
        }

        return null;
    }

    public List<Item_de_manutencao__c> obterItensDeManutencaoPorTipoDeRegistro(Id contaId, Id assinaturaId, Id casoId, Id recordTypeId) {
        return [SELECT Id,
                    Assinatura__c,
                    Caso__c,
                    Conta__c,
                    Assinatura_reconciliada__c,
                    Diarias_utilizadas_reconciliadas__c,
                    Multa_nao_compensatoria_reconciliada__c,
                    DocEntry__c,
                    DocEntry_primario__c,
                    DocEntry_secundario__c,
                    DocNum__c,
                    DocNum_primario__c,
                    DocNum_secundario__c,
                    RecordTypeId,
                    TransNum__c,
                    TransNum_primario__c,
                    TransNum_secundario__c,
                    Valor__c,
                    Valor_primario__c,
                    Valor_secundario__c
                FROM Item_de_manutencao__c
                WHERE Assinatura__c =: assinaturaId
                AND Conta__c =: contaId
                AND Caso__c =: casoId
                AND RecordTypeId =: recordTypeId];
    }

    public List<Item_de_manutencao__c> obterTaxasDeProrrogacaoSemParcelaSap() {

        return [SELECT Id,
                    Valor__c,
                    CreatedDate,
                    Assinatura__r.Name,
                    Assinatura__r.SBQQ__SubscriptionStartDate__c,
                    Assinatura__r.SBQQ__EndDate__c,
                    Assinatura__r.Quant_total_de_meses_prorrogados__c,
                    Assinatura__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP_txt__c,
                    Assinatura__r.SBQQ__Account__c,
                    Assinatura__r.SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                    Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    Assinatura__r.SBQQ__Product__r.Control_Account__c,
                    Assinatura__r.SBQQ__Product__r.Categoria_SAP__c,
                    Caso__r.CreatedDate
                FROM Item_de_manutencao__c
                WHERE RecordTypeId =: ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO
                AND (DocEntry__c = null or DocEntry__c = '0')
                AND IdProductItemVindi__c != null];

    }
}
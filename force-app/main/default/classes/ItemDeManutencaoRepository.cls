public class ItemDeManutencaoRepository extends AbstractRepository {
    public Item_de_manutencao__c obterPorId(Id itemDeManutencaoId) {
        List<Item_de_manutencao__c> itens = [SELECT Id,
                                                Name,
                                                Assinatura__c,
                                                Assinatura__r.Name,
                                                Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                                                Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                                                Assinatura__r.SBQQ__Product__r.Control_Account__c,
                                                Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                                                Caso__c,
                                                Conta__c,
                                                Conta__r.Id_SAP__c,
                                                Conta__r.Id_SAP_txt__c,
                                                CartaDeCredito__c,
                                                CartaDeCredito__r.Id,
                                                CartaDeCredito__r.Conta__c,
                                                CartaDeCredito__r.Caso__c,
                                                DocEntry__c,
                                                DocNum__c,
                                                RecordTypeId,
                                                TransNum__c,
                                                Valor__c,
                                                ValorTotal__c,
                                                CiclosTotais__c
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
                    DocEntry__c,
                    DocNum__c,
                    RecordTypeId,
                    TransNum__c,
                    Valor__c
                FROM Item_de_manutencao__c
                WHERE Assinatura__c =: assinaturaId
                AND Conta__c =: contaId
                AND Caso__c =: casoId
                AND RecordTypeId =: recordTypeId];
    }

    public List<Item_de_manutencao__c> obterItensDeManutencaoPorTiposDeRegistro(List<Id> tiposDeRegistro, Set<String> Ids) {
        return [SELECT Id,
                    CiclosUtilizados__c,
                    ValorUtilizado__c,
                    IdVindi__c
                FROM Item_de_manutencao__c
                WHERE IdVindi__c IN: Ids
                AND RecordTypeId IN: tiposDeRegistro];
    }

    public List<Item_de_manutencao__c> obterTaxasDeProrrogacaoSemParcelaSap() {

        return [SELECT Id,
                    Name,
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
                AND IdVindi__c != null];
    }

    public List<Item_de_manutencao__c> obterItensDeManutencaoPorIdVindi(Set<String> Ids){
        return [SELECT Id,
                    Assinatura__c,
                    Assinatura__r.SBQQ__AdditionalDiscountAmount__c,
                    Caso__c,
                    Conta__c,
                    CiclosUtilizados__c,
                    ValorUtilizado__c,
                    IdVindi__c
                FROM Item_de_manutencao__c
                WHERE IdVindi__c IN: Ids];
    }

    public AggregateResult[] obterValorTotalDescontoAdicionalAssinatura(Id assinaturaId) {
        Set<Id> tiposRegistroDesconto = new Set<Id> { ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE };

        return [SELECT Assinatura__c, 
                        RecordTypeId tipoRegistro,
                        SUM(ValorTotal__c) valorTotal
                FROM Item_de_manutencao__c
                WHERE Assinatura__c =: assinaturaId
                AND RecordTypeId IN: tiposRegistroDesconto
                GROUP BY Assinatura__c, RecordTypeId];
    }

    public AggregateResult[] obterValorTotalDescontoAdicionalAssinatura(Set<Id> assinaturaIds) {
        Set<Id> tiposRegistroDesconto = new Set<Id> { ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE };

        return [SELECT Assinatura__c, 
                        RecordTypeId tipoRegistro,
                        SUM(ValorTotal__c) valorTotal
                FROM Item_de_manutencao__c
                WHERE Assinatura__c IN: assinaturaIds
                AND RecordTypeId IN: tiposRegistroDesconto
                GROUP BY Assinatura__c, RecordTypeId];
    }
    
    public List<Item_de_manutencao__c> obterMultaNaoCompensatoriaPorIdVindi(Set<String> Ids){
        return [SELECT Id,
                    CiclosUtilizados__c,
                    ValorUtilizado__c,
                    IdVindi__c
                FROM Item_de_manutencao__c
                WHERE IdVindi__c IN: Ids
                AND RecordTypeId =: ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA];
    }
    
    public List<Item_de_manutencao__c> obterDescontosDeRetencaoDaAssinatura(Id assinaturaId) {
        return [SELECT Id,
                    Name,
                    Assinatura__c,
                    Caso__c,
                    Conta__c,
                    CiclosTotais__c,
                    CiclosUtilizados__c,
                    CiclosRestantes__c,
                    ValorUtilizado__c,
                    ValorPercentual__c,
                    Valor__c,
                    ValorTotal__c,
                    DocEntry__c
                FROM Item_de_manutencao__c
                WHERE Assinatura__c =: assinaturaId
                AND RecordTypeId =: ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO
                AND CiclosRestantes__c > 0];
    }

    public List<Item_de_manutencao__c> obterDescontosDaAssinatura(Id assinaturaId) {
        Set<String> tiposDesconto = new Set<String> { 
                                        ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE,
                                        ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO
                                    };
        return [SELECT Id,
                        Name,
                        Assinatura__c,
                        Caso__c,
                        Conta__c,
                        CiclosTotais__c,
                        CiclosUtilizados__c,
                        CiclosRestantes__c,
                        ValorUtilizado__c,
                        ValorPercentual__c,
                        Valor__c,
                        ValorTotal__c,
                        RecordTypeId,
                        CartaDeCredito__c
                    FROM Item_de_manutencao__c
                    WHERE Assinatura__c =: assinaturaId
                    AND RecordTypeId IN: tiposDesconto
                    AND CiclosRestantes__c > 0];
    }

    /** utilizado pela calculadora de redução */
    public Item_de_manutencao__c obterItemDeManutencaoValoresPagosMaisRecente(Id assinaturaId) {
        List<Item_de_manutencao__c> itensValoresPagos = [SELECT Id, 
                                                                Quantidade__c,
                                                                ValorTotal__c,
                                                                CiclosTotais__c,
                                                                CartaDeCredito__c
                                                        FROM Item_de_manutencao__c
                                                        WHERE RecordTypeId =: ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS
                                                        AND Assinatura__c =: assinaturaId
                                                        AND CartaDeCredito__c != null
                                                        ORDER BY CreatedDate DESC 
                                                        LIMIT 1];

        if (!itensValoresPagos.isEmpty()) return itensValoresPagos[0];

        return null;
    }

    /** utilizado pela calculadora de redução */
    public List<Item_de_manutencao__c> obterValoresPagosGeradosPelaAssinatura(Id assinaturaId) {
        return [SELECT Id, 
                        Quantidade__c,
                        ValorTotal__c,
                        CiclosTotais__c,
                        CartaDeCredito__c
                FROM Item_de_manutencao__c
                WHERE RecordTypeId =: ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS
                AND Assinatura__c =: assinaturaId
                AND CartaDeCredito__c != null
                ORDER BY CreatedDate ASC];
    }

    /** utilizado pela calculadora de redução */
    public List<Item_de_manutencao__c> obterItensDeManutencaoDescontoAbatimentoAssinaturaRestantes(Id assinaturaId) {
        Set<String> tiposDesconto = new Set<String> { 
                                        ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE,
                                        ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA,
                                        ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO
                                    };
        return [SELECT Id,
                        Name,
                        Assinatura__c,
                        Caso__c,
                        Conta__c,
                        CiclosTotais__c,
                        CiclosUtilizados__c,
                        CiclosRestantes__c,
                        ValorUtilizado__c,
                        ValorPercentual__c,
                        Valor__c,
                        ValorTotal__c,
                        RecordTypeId
                    FROM Item_de_manutencao__c
                    WHERE Assinatura__c =: assinaturaId
                    AND RecordTypeId IN: tiposDesconto
                    AND CiclosRestantes__c > 0];
    }

    /** utilizado pela calculadora de redução */
    public List<Item_de_manutencao__c> obterItensDeManutencaoMultasAssinaturaRestantes(Id assinaturaId) {
        Set<String> tiposMulta = new Set<String> { 
                                    ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA
                                };
        return [SELECT Id,
                        Name,
                        Assinatura__c,
                        Caso__c,
                        Conta__c,
                        CiclosTotais__c,
                        CiclosUtilizados__c,
                        CiclosRestantes__c,
                        ValorUtilizado__c,
                        ValorPercentual__c,
                        ValorRestante__c,
                        Valor__c,
                        ValorTotal__c,
                        RecordTypeId
                    FROM Item_de_manutencao__c
                    WHERE Assinatura__c =: assinaturaId
                    AND RecordTypeId IN: tiposMulta
                    AND CiclosRestantes__c > 0];
    }

    public List<Item_de_manutencao__c> obterItensDeManutencaoPorCaso(Id casoId) {
        return [SELECT Id,
                        Name,
                        Assinatura__c,
                        Assinatura__r.Name,
                        Assinatura__r.SBQQ__Product__r.Control_Account__c,
                        Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                        Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c, 
                        Caso__c,
                        Assunto__r.Name,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        CiclosTotais__c,
                        CiclosUtilizados__c,
                        CiclosRestantes__c,
                        Quantidade__c,
                        ValorUtilizado__c,
                        ValorPercentual__c,
                        Valor__c,
                        ValorTotal__c,
                        ValorLiquido__c,
                        ValorProporcional__c,
                        RecordTypeId,
                        CartaDeCredito__c,
                        CartaDeCredito__r.Caso__r.Assunto_do_Caso__c,
                        DocEntry__c,
                        DocNum__c,
                        TransNum__c,
                        ReconNum__c,
                        PagamentoQuitado__c
                    FROM Item_de_manutencao__c
                    WHERE Caso__c =: casoId];
    }  
    
    public List<Item_de_manutencao__c> obterItensDeManutencaoPorIdDaFatura(String idFaturaVindi, String vindiId) {
        return [SELECT Id,
                        IdFaturaVindi__c,
                        DocEntry__c,
                        DocEntryRef__c,
                        Assinatura__r.Name,
                        IdVindi__c,
                        Valor__c,
                        ValorLiquido__c,
                        Conta__r.Id_SAP_txt__c, 
                        Conta__r.Id_SAP__c, 
                        Conta__r.Id_Vindi__c, 
                        Conta__r.Numero_do_Documento_1__c
                    FROM Item_de_manutencao__c
                    WHERE (DocEntry__c != null OR DocEntryRef__c != null) 
                        AND IdVindi__c != null AND ((IdFaturaVindi__c = :idFaturaVindi AND RecordTypeId = :ItemDeManutencaoTipoDeRegistro.MULTA AND ValorLiquido__c > 0) 
                        OR 
                        (RecordTypeId NOT IN (:ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, :ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS)
                        AND Conta__r.Id_Vindi__c = :vindiId)) ORDER BY Assinatura__r.Name];

    }  

    public List<Item_de_manutencao__c> obterItensDebitosPendentesParaCancelamento(Set<Id> assinaturaIds) {
        Set<Id> tiposDeRegistroIds = new Set<Id> {
            ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA,
            ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO
        };

        return [SELECT Id,
                        Name,
                        Assinatura__c,
                        Assinatura__r.Name,
                        Assinatura__r.SBQQ__Product__r.Control_Account__c,
                        Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                        Caso__c,
                        Assunto__r.Name,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        CiclosTotais__c,
                        CiclosUtilizados__c,
                        CiclosRestantes__c,
                        ValorUtilizado__c,
                        Valor__c,
                        ValorTotal__c,
                        ValorLiquido__c,
                        ValorRestante__c,
                        RecordTypeId,
                        IdVindi__c,
                        DocEntry__c,
                        DocNum__c,
                        TransNum__c
                    FROM Item_de_manutencao__c
                    WHERE CiclosRestantes__c > 0
                    AND RecordTypeId IN: tiposDeRegistroIds
                    AND Assinatura__c IN: assinaturaIds
                    AND ItemInativadoPorCancelamento__c = false];
    }
    
    public List<Item_de_manutencao__c> obterItensParaReprocessamento(Set<Id> contaIds) {
        return [
            SELECT 
                Id,
                Assinatura__c,
                Caso__c
            FROM Item_de_manutencao__c
            WHERE Conta__c IN: contaIds
            AND Cancelamento_Involuntario_Retry__c = true
        ];
    }
}
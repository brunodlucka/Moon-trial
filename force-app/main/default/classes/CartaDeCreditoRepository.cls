public class CartaDeCreditoRepository extends AbstractRepository {
    public Carta_de_Credito__c obterPorId (Id id) {
        return [
            SELECT Id, 
                Valor_inicial__c,
                Valor_resgatado__c,
                Valor_disponivel__c,
                Data_de_emissao__c,
                Data_de_validade__c,
                ReconcileAmount_SAP__c,
                Origem__c,
                Conta__c,
                Conta__r.Name, 
                Conta__r.Id_SAP__c,
                Conta__r.Id_SAP_txt__c,
                Conta__r.BillingCity,
                Conta__r.BillingStreet,
                Conta__r.BillingState,
                Conta__r.BillingPostalCode,
                Conta__r.Celular__c,
                Conta__r.Id_Vindi__c,
                Conta__r.Numero_do_Documento_2__c,
                Caso__c,
                Caso__r.Assinatura__r.UnitPrice_SAP__c,
                Caso__r.Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                Caso__r.Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                Caso__r.Assunto_do_Caso__c,
            	DocEntry_SAP__c,
            	TransNum_SAP__c,
            	TransNum_para_diarias_utilzadas__c
            	
            FROM Carta_de_Credito__c WHERE Id = :id
        ];
    }

    public List<Carta_de_Credito__c>  obterCartasSemVinculoSAP() {
        ParametrosMigracaoRESAP__mdt paramsMigracao = ParametrosMigracaoRESAP__mdt.getInstance('Padrao');
        System.debug('Params Migracao::: ' + paramsMigracao);

        return [
            SELECT Id, 
                Name,
                Valor_inicial__c,
                Valor_resgatado__c,
                Valor_disponivel__c,
                Data_de_emissao__c,
                Data_de_validade__c,
                ReconcileAmount_SAP__c,
                Conta__r.Name, 
                Conta__r.Id_SAP__c,
                Conta__r.Id_SAP_txt__c,
                Conta__r.BillingCity,
                Conta__r.BillingStreet,
                Conta__r.BillingState,
                Conta__r.BillingPostalCode,
                Conta__r.Celular__c,
                Conta__r.Id_Vindi__c,
                Conta__r.Numero_do_Documento_2__c,
                Caso__r.Assinatura__r.UnitPrice_SAP__c,
                Caso__r.Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                Caso__r.Assinatura__r.SBQQ__Product__r.Categoria_SAP__c,
                Caso__r.Assunto_do_Caso__c, 
            	DocEntry_SAP__c,
            	TransNum_SAP__c,
            	TransNum_para_diarias_utilzadas__c,
                Criado_No_SAP__c,
                Origem__c
            FROM Carta_de_Credito__c 
            WHERE Criado_No_SAP__c = false
            AND Conta__r.Type =: paramsMigracao.TipoClienteCC__c
            AND CreatedDate >=: paramsMigracao.DataCorteCC__c
            LIMIT 50
        ];
    }

    public List<Carta_de_Credito__c> obterPorIds (List<Id> ids) {
        return [
            SELECT Id,
                Origem__c,
                DocEntry_SAP__c,
                Valor_inicial__c,
                Valor_resgatado__c,
                Valor_disponivel__c,
                Data_de_emissao__c,
                Data_de_validade__c,
                ReconcileAmount_SAP__c,
                Conta__r.Name, 
                Conta__r.Id_SAP__c,
                Conta__r.Id_SAP_txt__c,
                Conta__r.BillingCity,
                Conta__r.BillingStreet,
                Conta__r.BillingState,
                Conta__r.BillingPostalCode,
                Conta__r.Celular__c,
                Conta__r.Id_Vindi__c,
                Conta__r.Numero_do_Documento_2__c,
                Caso__r.Assinatura__r.UnitPrice_SAP__c,
                Caso__r.Valor_Pago_Assinaturas_Canceladas__c,
                Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                AssinaturaCancelada__r.Valor_Total_Liquido_da_Assinatura__c,
                Valor_pago__c,
                DocEntry_para_diarias_utilzadas__c,
                TransNum_para_diarias_utilzadas__c,
                Valor_total_multas__c,
                Valor_diarias_utilizadas__c,
                DocEntry_para_multa__c,
                TransNum_para_multa__c

            FROM Carta_de_Credito__c WHERE Id IN :ids
        ];
    }

    public List<AggregateResult> obterValorTotalCartaDeCreditoPorAssinatura(Id assinaturaId) {
        return [SELECT SUM(Valor_inicial__c) valorTotal FROM Carta_de_Credito__c 
                WHERE Caso__c != null AND Caso__r.Assinatura__c =: assinaturaId
                AND Caso__r.Status =: CasePickListsValues.FINALIZADO];
    }

    public Carta_de_Credito__c obterCartaDeCreditoPorIdDeCaso(Id casoId) {
        List<Carta_de_Credito__c> cartas = [SELECT Id, 
                                                    Valor_inicial__c,
                                                    Valor_resgatado__c,
                                                    Valor_disponivel__c,
                                                    Data_de_emissao__c,
                                                    Data_de_validade__c,
                                                    ReconcileAmount_SAP__c,
                                                    Origem__c,
                                                    Conta__c,
                                                    Conta__r.Name, 
                                                    Conta__r.Id_SAP__c,
                                                    Conta__r.Id_SAP_txt__c,
                                                    Conta__r.BillingCity,
                                                    Conta__r.BillingStreet,
                                                    Conta__r.BillingState,
                                                    Conta__r.BillingPostalCode,
                                                    Conta__r.Celular__c,
                                                    Conta__r.Id_Vindi__c,
                                                    Conta__r.Numero_do_Documento_2__c,
                                                    Caso__c,
                                                    Caso__r.Assinatura__r.UnitPrice_SAP__c,
                                                    Caso__r.Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                                                    Caso__r.Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                                                    Caso__r.Assunto_do_Caso__c,
                                                    DocEntry_SAP__c,
                                                    TransNum_SAP__c,
                                                    TransNum_para_diarias_utilzadas__c
                                                FROM Carta_de_Credito__c
                                                WHERE Caso__c =: casoId];
        
        if (cartas != null && cartas.size() > 0)
            return cartas[0];

        return null;
    }
}
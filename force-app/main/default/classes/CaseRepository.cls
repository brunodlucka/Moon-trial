/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Case
 * @Data: 10/11/2021
 */

 public class CaseRepository extends AbstractRepository {
    public Case obterPorId (Id idDoCaso) {
        List<Case> casos = [
            SELECT Id,
                CaseNumber,
                Desconto_aprovado__c,
                AccountId,
                Account.Id,
                Account.Name,
            	Account.Email__c,
                Account.Id_SAP__c,
                Account.Id_SAP_txt__c,
                Account.Id_Vindi__c,
                Account.Marcacao_De_Reserva_Em_Processamento__c,
                Account.Id_Assinatura_Vindi__c,
                Assinatura__c,
                Assinatura__r.SBQQ__Product__r.Control_Account__c,
                Assinatura__r.SBQQ__Product__r.IdSAP__c,
                Assinatura_Gerada__c,
                Ciclos_descontados__c,
                CreatedDate,
                ContactId,
                Credito__c,
                Protocolo__c,
            	Protocolo__r.Name,
                Nivel_de_atendimento__c,
                Tipo_de_atendimento__c,
                Assunto__c,
                Assunto__r.Id_externo__c,
                Status,
                Categoria__c,
                Type,
                Reason,
                IsClosed,
                Subject,
                Description,
                Origin,
                Comments,
                EntitlementId,
                RecordTypeId,
                Multa_por_permanencia_minima__c,
                Multa_nao_compensatoria__c,
                Multa_de_Adesao__c,
                Debitos_pendentes__c,
                Valor_Diarias_Utilizadas__c,
                Saldo_Final__c,
                Motivo_do_cancelamento__c,
                Tipo_de_cancelamento__c,
                Valor_pago_da_assinatura__c,
                Valor__c,
                Quant_de_meses_prorrogados__c,
                Assinatura__r.SBQQ__Quantity__c,
                DiariasAlteradas__c,
                TipoDeManutencao__c,
                Cancelamento_Parcial_ou_Total__c,
                MotivoPerdaoNoShow__c,
                ValorDeMultaCobrado__c,
                Id_Fatura_Vindi__c 
            FROM Case 
            WHERE Id = :idDoCaso
        ];

        if (casos.size() > 0) {
            return casos[0];
        }
        
        return null;
    }

    public List<Case> obterPorIds(List<Id> casosIds) {
        return [SELECT Id,
                        Assinatura__r.id,
                        CaseNumber,
                        Assinatura__r.SBQQ__Contract__r.id,
                        AccountId,
                        Assinatura__c,
                        Assinatura_Gerada__c,
                        ContactId,
                        Credito__c,
                        Protocolo__c,
                        Nivel_de_atendimento__c,
                        Tipo_de_atendimento__c,
                        Assunto__c,
                        Status,
                		Assunto__r.Id_externo__c,
                        Categoria__c,
                        RecordTypeId
        FROM Case 
        WHERE Id IN: casosIds];
    }

    public Case obterCasoAbertoPor(String faturaId) {
        List<Case> casos = [SELECT Id,
                                CaseNumber,
                                AccountId,
                                ContactId,
                            	Id_Fatura_Vindi__c,
                                Protocolo__c,
                                Nivel_de_atendimento__c,
                                Tipo_de_atendimento__c,
                                Assunto__c,
                                Status,
                                Categoria__c,
                                Type,
                                Reason,
                                IsClosed,
                                Subject,
                                Description,
                                Origin,
                                Comments,
                                EntitlementId
        FROM Case 
        WHERE Id_Fatura_Vindi__c =: faturaId
        AND IsClosed =: false];

        if (casos.size() > 0) {
            return casos[0];
        }
        return null;
    }

    public List<Case> obterCasosDeSegundoNivelAbertosOuFechadosRecentementeDa(Account conta, Date diaFechadoRecente) {
        return [SELECT Id,
                        CaseNumber,
                        Protocolo__r.Name,
                        Categoria__c,
                        Status,
                        Assunto__r.Name,
                        CreatedDate,
                        ClosedDate,
                        isClosed,
                        Data_destino__c
                FROM Case
                WHERE AccountId =: conta.Id
                AND Nivel_de_atendimento__c =: CasePickListsValues.SEGUNDO_NIVEL
                AND Assunto__r.Envio_de_email__c = true
                AND ((IsClosed = false 
                OR (IsClosed = true
                AND ClosedDate >=: diaFechadoRecente)))];
    }

    public List<Case> obterCasosInativosParaFinalizacao(Date dataCorteInativos) {
        return [SELECT Id,
                        CaseNumber,
                        Protocolo__r.Name,
                        Categoria__c,
                        Status,
                        Assunto__r.Name,
                        CreatedDate,
                        ClosedDate,
                        isClosed,
                        Data_destino__c,
                        Nivel_de_atendimento__c,
                        Motivo_da_finalizacao__c,
                        LastModifiedDate 
                FROM Case
                WHERE LastModifiedDate <=: dataCorteInativos
                    AND Status !=: CasePickListsValues.FINALIZADO 
                    AND Nivel_de_atendimento__c =: CasePickListsValues.PRIMEIRO_NIVEL
                    AND Assunto__r.Id_externo__c !=: 'AS-0083'
                    AND Categoria__c !=: CasePickListsValues.FIDELIZA];
    }

    public Case obterCasoDeInadimplenciaViaIdFatura(String idFatura){
        List<Case> caso = [ SELECT ID,
                        CaseNumber,
                        Status,
                        Id_Fatura_Vindi__c,
                        OwnerId,
                        RecordTypeId
                        FROM Case
                        WHERE Id_Fatura_Vindi__c =: idFatura AND
                              RecordTypeId =: CasoTipoDeRegistro.COBRANCA AND
                              Status !=: CasePickListsValues.FINALIZADO
                        LIMIT 1];
        if(caso.size()>0){
            return caso[0];
        }
        return null;
    }

    
    public Case obterCasoDeCobrancaManualViaIdFatura(String idFatura){
        List<Case> caso = [ SELECT ID,
                        Status,
                        Id_Fatura_Vindi__c,
                        OwnerId,
                        RecordTypeId,
                        Motivo_do_cancelamento__c,
                        AccountId
                        FROM Case
                        WHERE Id_Fatura_Vindi__c =: idFatura AND
                              RecordTypeId =: CasoTipoDeRegistro.COBRANCA AND
                              Status !=: CasePickListsValues.FINALIZADO AND
                              Assunto__r.Name = 'Cobrança Manual'
                        LIMIT 1];
        if(caso.size()>0){
            return caso[0];
        }
        return null;
    }

    public List<Case> obterCasosInadimplentesAbertoPor(List<Id> accountIds) {
        return [SELECT Id,
                    AccountId,
                    Assunto__r.Id_externo__c,
                    IsClosed,
                    Vencimento_da_fatura__c,
                	Id_Fatura_Vindi__c
                FROM Case 
                WHERE AccountId IN : accountIds
                AND Assunto__r.Id_externo__c = 'AS-0083'
                AND IsClosed =: false
                ORDER BY Vencimento_da_fatura__c];
    }

    public Case obterCasoPor(String faturaId) {
        List<Case> casos = [SELECT Id,
                            	Id_Fatura_Vindi__c,
                                Assunto__r.Id_externo__c
        FROM Case 
        WHERE Id_Fatura_Vindi__c =: faturaId
        AND Assunto__r.Id_externo__c = 'AS-0083'];

        if (casos.size() > 0) {
            return casos[0];
        }
        return null;
    }

    public Case obterCasoNaoFinalizadoCobrancaManualPor(Id accountId) {
        List<Case> casos = [SELECT Id,
                        CaseNumber,
                        AccountId,
                        Assunto__r.Id_externo__c,
                        OwnerId,
                        Protocolo__c,
                        Protocolo__r.Name,
                        QuantidadeDeFaturas__c, 
                        ValorTotalEmAtraso__c, 
                        VencimentoDaFaturaMaisAntiga__c,
                        Ids_Faturas_Inadimplentes_Vindi__c 
                FROM Case 
                WHERE AccountId =: accountId
                AND Assunto__r.Id_externo__c = 'AS-0083'
                AND Status != 'Finalizado' LIMIT 1];

        if (casos.size() > 0) {
            return casos[0];
        }
        
        return null;                
    }

    public List<Case> obterCasosNaoFinalizadosCobrancaManualPor(Set<Id> accountIds) {
        return [SELECT Id,
                        CaseNumber,
                        AccountId,
                        Assunto__r.Id_externo__c,
                        OwnerId,
                        Protocolo__c,
                        Protocolo__r.Name
                FROM Case 
                WHERE AccountId IN: accountIds
                AND Assunto__r.Id_externo__c = 'AS-0083'
                AND Status != 'Finalizado'];                
    }    

    public Map<Id, List<Case>> obterMapCasosNaoFinalizadosCobrancaManualPor(Set<Id> accountIds) {

        Map<Id, List<Case>> casosPorContaMap = new Map<Id, List<Case>>();

        List<Case> casos = [SELECT Id,
                                    CaseNumber,
                                    AccountId,
                                    Assunto__r.Id_externo__c,
                                    OwnerId,
                                    Protocolo__c,
                                    Protocolo__r.Name,
                                    QuantidadeDeFaturas__c, 
                                    ValorTotalEmAtraso__c, 
                                    VencimentoDaFaturaMaisAntiga__c,
                                    Ids_Faturas_Inadimplentes_Vindi__c
                            FROM Case 
                            WHERE AccountId IN: accountIds
                            AND Assunto__r.Id_externo__c = 'AS-0083'
                            AND Status != 'Finalizado'];
        
        for(Case caso : casos) {

            if(!casosPorContaMap.containsKey(caso.AccountId)) {
                casosPorContaMap.put(caso.AccountId, new List<Case>());
            }

            casosPorContaMap.get(caso.AccountId).add(caso);
        }
        return casosPorContaMap;
                            
    }  

    public List<Case> obterCasosNaoFinalizadosCobrancaManualMesmoProtocolo(Case caso) {
        return [SELECT Id,
                        CaseNumber,
                        AccountId,
                        Assunto__r.Id_externo__c,
                        OwnerId,
                        Protocolo__c,
                        Protocolo__r.Name
                FROM Case 
                WHERE Id !=: caso.Id
                AND Protocolo__c =: caso.Protocolo__c
                AND Assunto__r.Id_externo__c = 'AS-0083'
                AND Status != 'Finalizado'];                
    }    
    
    public Case obterCasoRelacionadoPelaAssinaturaGerada(String assinaturaGeradaId) {
        List<Case> casos = [SELECT Id, 
                                Multa_nao_compensatoria__c, 
                                Multa_por_permanencia_minima__c,
                                Assinatura__c,
                                Assinatura__r.SBQQ__RenewalQuantity__c,
                                Assinatura__r.Status__c,
                                DiariasAlteradas__c,
                                Credito__c,
                                Assunto__c,
                                Assunto__r.Name,
                                Assinatura_Gerada__r.SBQQ__RenewalQuantity__c
                            FROM Case 
                            WHERE Assinatura_Gerada__c =: assinaturaGeradaId
                            AND Assunto__r.Id_externo__c != 'AS-0100'
                            LIMIT 1];

        if (!casos.isEmpty()) return casos[0];

        return null;
    }

    public Case obterCasoRelacionadoMigracaoNovosPlanos(String assinaturaGeradaId) {
        List<Case> casos = [SELECT Id,
                                    Assinatura__c,
                                    Assinatura__r.DiariasUtilizadas__c,
                                    Assinatura__r.SBQQ__NetPrice__c,
                                    Assinatura__r.SBQQ__Quantity__c,
                                    Assinatura__r.Valor_Total_Liquido_da_Assinatura__c,
                                    Assinatura__r.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c
                            FROM Case 
                            WHERE Assinatura_Gerada__c =: assinaturaGeradaId 
                            AND Assinatura__c !=: assinaturaGeradaId
                            AND Assunto__r.Id_externo__c =: IdExternoDeAdministracaodeAssuntos.MIGRACAO_PLANO
                            LIMIT 1];

        if (!casos.isEmpty()) return casos[0];

        return null;
    }

    public DateTime obterDataDeEncerramentoDoCaso(String Id){

        List<Case> caso = [SELECT ClosedDate FROM Case WHERE Id = :Id];

        if (!caso.isEmpty()) return caso[0].ClosedDate;

        return null;
    }

    public Case obterCasoDeCancelamentoDeReservaEmAberto(Id contaId) {

        List<Case> casos = [SELECT Id 
                            FROM Case 
                            WHERE AccountId =: contaId 
                            AND Assunto__r.Id_externo__c = 'AS-0102'
                            AND Status !=: CasePickListsValues.FINALIZADO];

        if (!casos.isEmpty()) return casos[0];

        return null;
    }

    public String obterMotivoPerdaoNoShowPorResgateId(String resgateId){
        List<Case> caso = [SELECT Id, MotivoPerdaoNoShow__c 
                           FROM Case 
                           WHERE Resgate__c = :resgateId 
                           AND MotivoPerdaoNoShow__c != null 
                           AND Assunto__r.Id_externo__c =: IdExternoDeAdministracaodeAssuntos.REVISAO_NO_SHOW];

        if(caso.size() > 0){
            return caso[0].MotivoPerdaoNoShow__c;
        }
        return null;
    }

    public Case obterCasoPerdaoNoShowPorResgateId(String resgateId){
        List<Case> caso = [SELECT Id 
                    FROM Case 
                    WHERE Resgate__c = :resgateId 
                    AND MotivoPerdaoNoShow__c != null 
                    AND Assunto__r.Id_externo__c =: IdExternoDeAdministracaodeAssuntos.REVISAO_NO_SHOW];

        if(caso.size() > 0){
            return caso[0];
        }
        return null;

    }
}
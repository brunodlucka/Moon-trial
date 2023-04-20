/**
 * @Author: Bruno Pereira
 * @Descrição: Repositorio do objeto Contract
 * @Data: 13/09/2021
 */

public class ContractRepository extends AbstractRepository {

    public Contract obterPor(String contractId) {
        List<Contract> contratos = [SELECT Id,
                                    AccountId,
                                    ContractTerm,
                                    Data_do_primeiro_vencimento__c,
                                    Data_do_ultimo_vencimento__c,
                                    Contrato_Pai__c,
                                    Contrato_Pai__r.Name,
                                    Contrato_Pai__r.Em_Carencia_Contratual__c,
                                    Id_Assinatura_SAP__c,
                                    ContractNumber,
                                    SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                                    SBQQ__Opportunity__r.Origem_da_Oportunidade__c,
                                    SBQQ__Opportunity__r.Assinatura_para_Antecipacao_de_Renovacao__c,
                                    SBQQ__Quote__c,
                                    SBQQ__PreserveBundleStructureUponRenewals__c,
                                    StartDate,
                                    EndDate,
                                    Status,
                                    Data_de_cancelamento__c
                                    FROM Contract
                                    WHERE Id =: contractId];

    if(contratos.size() > 0)
        return contratos[0];
    return null;
    }

   public List<Contract> obterPor(List<String> contractIds) {
        return [SELECT Id,
                        AccountId,
                        ContractTerm,
                        Contrato_Pai__c,
                        //Name,
                        Contrato_Pai__r.Name,
                        Id_Assinatura_SAP__c,
                        ContractNumber,
                        SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__c,
                        StartDate,
                        EndDate,
                        Status,
                        Data_de_cancelamento__c
                        FROM Contract
                        WHERE Id IN: contractIds];
    }

    public List<Contract> contratosA29DiasDoVencimento() {
        return [SELECT EndDate,
                CreatedDate,
                SBQQ__RenewalForecast__c,
                AccountId,
                ContractNumber,
                Status
                FROM Contract
                WHERE EndDate =: Date.Today().addDays(29) AND SBQQ__RenewalForecast__c = false AND Status =: ContratoFilhoPickListsValues.ATIVO];
    }

    public List<Contract> contratosEncerrandoHoje() {
        return [SELECT EndDate,
                CreatedDate,
                SBQQ__RenewalForecast__c,
                AccountId,
                SBQQ__RenewalQuoted__c,
                ContractNumber,
                Status
                FROM Contract 
                WHERE EndDate =: Date.Today() AND SBQQ__RenewalForecast__c = true AND SBQQ__RenewalQuoted__c = false];
    }

    public List<Contract> obterContratosAtivosDa(Account conta) {
        return [SELECT Id,
                        AccountId,
                        ContractTerm,
                        Contrato_Pai__c,
                        ContractNumber,
                        SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                        StartDate,
                        EndDate,
                        Status
                    FROM Contract
                    WHERE AccountId =: conta.Id
                    AND Status =: ContratoFilhoPickListsValues.ATIVO
                    AND SBQQ__Opportunity__r.Tipo_da_Oportunidade__c !=: OpportunityPickListsValues.RENOVACAO];
    }

    public List<Contract> obterPor(Set<Id> contractIds) {
        return [SELECT Id,
                        AccountId,
                        ContractTerm,
                        Contrato_Pai__c,
                        //Name,
                        Contrato_Pai__r.Name,
                        Id_Assinatura_SAP__c,
                        ContractNumber,
                        SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__c,
                        StartDate,
                        EndDate,
                        Status,
                        Data_de_cancelamento__c
                        FROM Contract
                        WHERE Id IN: contractIds];
    }

    // public List<Contract> obterCasosParaCongelamentoPor(List<String> contractIds) {
    //     return [SELECT Id,
    //                     AccountId,
    //                     ContractTerm,
    //                     Contrato_Pai__c,
    //                     Contrato_Pai__r.Name,
    //                     Id_Assinatura_SAP__c,
    //                     ContractNumber,
    //                     SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
    //                     SBQQ__Quote__c,
    //                     StartDate,
    //                     EndDate,
    //                     Status,
    //                     Data_de_cancelamento__c
    //                     FROM Contract
    //                     WHERE Id IN: contractIds
    //                     AND Data_inicio_congelamento__c = null];
    //                     // AND Congelamento_realizado__c = false];
    // }

    public List<Contract> obterCasosParaCongelamentoPor(Id accountId) {
        return [SELECT Id,
                        AccountId,
                        ContractTerm,
                        Contrato_Pai__c,
                        Contrato_Pai__r.Name,
                        Id_Assinatura_SAP__c,
                        ContractNumber,
                        SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                        SBQQ__RenewalOpportunity__r.StageName,
                        SBQQ__Quote__c,
                        StartDate,
                        EndDate,
                        Status,
                        Data_de_cancelamento__c
                        FROM Contract
                        WHERE AccountId =: accountId
                        AND SBQQ__RenewalOpportunity__r.StageName !=: OpportunityPickListsValues.FECHADOGANHO
                        AND Data_inicio_congelamento__c = null];
    }

    public List<Contract> obterContratosAtivosSemIdAssinaturaSap() {
        return [SELECT Id,
                        AccountId,
                        ContractTerm,
                        Data_do_primeiro_vencimento__c,
                        Data_do_ultimo_vencimento__c,
                        Contrato_Pai__c,
                        Contrato_Pai__r.Name,
                        Contrato_Pai__r.Em_Carencia_Contratual__c,
                        Id_Assinatura_SAP__c,
                        ContractNumber,
                        SBQQ__Opportunity__r.Tipo_da_Oportunidade__c,
                        SBQQ__Opportunity__r.Origem_da_Oportunidade__c,
                        SBQQ__Quote__c,
                        SBQQ__PreserveBundleStructureUponRenewals__c,
                        StartDate,
                        EndDate,
                        Status,
                        Data_de_cancelamento__c  
                FROM Contract 
                WHERE ID_Assinatura_SAP__c = null 
                AND Status =: ContratoFilhoPickListsValues.ATIVO];
    }
}
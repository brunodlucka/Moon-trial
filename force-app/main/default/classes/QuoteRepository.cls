public class QuoteRepository extends AbstractRepository {

    public SBQQ__Quote__c obterPorId(Id quoteId) {
        List<SBQQ__Quote__c> quotes = [SELECT 
                        Id,
                        SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                        SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                        SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                        SBQQ__Opportunity2__r.Banco__c,
                        SBQQ__Opportunity2__r.Carencia__c,
                        SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Account__c,
                        SBQQ__Opportunity2__c,
                        SBQQ__Opportunity2__r.Origem_da_Oportunidade__c,
                        Forma_de_Pagamento__c,
                        SBQQ__NetAmount__c,
                        Cliente_deseja_ser_fidelizado__c,
                        SBQQ__AdditionalDiscountAmount__c,//valor do desconto
                        SBQQ__AverageCustomerDiscount__c,// desc. medio do cliente
                        SBQQ__AveragePartnerDiscount__c, //desc. medio do parceiro
                        SBQQ__CustomerAmount__c, //valor do cliente
                        SBQQ__CustomerDiscount__c, //Desc. Adicional
                        SBQQ__DaysQuoteOpen__c, //dias de cotacao aberto
                        SBQQ__DistributorDiscount__c, //desconto de distribuidor
                        SBQQ__EndDate__c, // data final
                        SBQQ__ExpirationDate__c, //expira em
                        SBQQ__TotalCustomerDiscountAmount__c, //valor total desconto cliente
                        Dados_Pagamento_Enviado_a_Vindi__c,
                        SBQQ__Status__c,
                        Recorrencia__c,
                        Parcelamento__c,
                        DataProvavelVencimento__c
                FROM SBQQ__Quote__c WHERE Id =: quoteId];
                
            if(quotes.size() > 0)
                return quotes[0];
            return null;
    }

    public List<SBQQ__Quote__c> obterPorIds(Set<Id> quotesIds) {
        return [SELECT Id,
                    SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                    SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                    SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                    SBQQ__Opportunity2__r.Banco__c,
                    SBQQ__Opportunity2__r.Carencia__c,
                    SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                    SBQQ__Account__c,
                    SBQQ__Opportunity2__c,
                    Forma_de_Pagamento__c,
                    SBQQ__NetAmount__c,
                    Cliente_deseja_ser_fidelizado__c,
                    SBQQ__AdditionalDiscountAmount__c,
                    SBQQ__AverageCustomerDiscount__c,
                    SBQQ__AveragePartnerDiscount__c,
                    SBQQ__CustomerAmount__c,
                    SBQQ__CustomerDiscount__c,
                    SBQQ__DaysQuoteOpen__c,
                    SBQQ__DistributorDiscount__c,
                    SBQQ__EndDate__c,
                    SBQQ__ExpirationDate__c,
                    SBQQ__TotalCustomerDiscountAmount__c,
                    Dados_Pagamento_Enviado_a_Vindi__c,
                    SBQQ__Opportunity2__r.Origem_da_Oportunidade__c, 
                    SBQQ__Status__c, 
                    Recorrencia__c, 
                    Parcelamento__c
                FROM SBQQ__Quote__c WHERE Id IN: quotesIds];
    }

    public SBQQ__Quote__c obterPor(Id accountId) {
        List<SBQQ__Quote__c> quotes = [SELECT 
                        Id,
                        SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                        SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                        SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                        SBQQ__Account__c,
                        SBQQ__Opportunity2__c,
                        Forma_de_Pagamento__c,
                        Cliente_deseja_ser_fidelizado__c,
                        SBQQ__AdditionalDiscountAmount__c,//valor do desconto
                        SBQQ__AverageCustomerDiscount__c,// desc. medio do cliente
                        SBQQ__AveragePartnerDiscount__c, //desc. medio do parceiro
                        SBQQ__CustomerAmount__c, //valor do cliente
                        SBQQ__CustomerDiscount__c, //Desc. Adicional
                        SBQQ__DaysQuoteOpen__c, //dias de cotacao aberto
                        SBQQ__DistributorDiscount__c, //desconto de distribuidor
                        SBQQ__EndDate__c, // data final
                        SBQQ__ExpirationDate__c, //expira em
                        SBQQ__TotalCustomerDiscountAmount__c, //valor total desconto cliente
                        Dados_Pagamento_Enviado_a_Vindi__c,
                        SBQQ__Primary__c
                FROM SBQQ__Quote__c 
                WHERE SBQQ__Account__c =: accountId
                AND SBQQ__Primary__c = true];
                
            if(quotes.size() > 0)
                return quotes[0];
            return null;
    }

    public SBQQ__Quote__c obterPorIdOportunidade(String OpportunityId) {
        return [SELECT 
                    Id,
                    SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                    SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                    SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                    SBQQ__Account__c,
                    SBQQ__Opportunity2__c,
                    Forma_de_Pagamento__c,
                    SBQQ__ListAmount__c,
                    Cliente_deseja_ser_fidelizado__c,
                    SBQQ__AdditionalDiscountAmount__c,//valor do desconto
                    SBQQ__AverageCustomerDiscount__c,// desc. medio do cliente
                    SBQQ__AveragePartnerDiscount__c, //desc. medio do parceiro
                    SBQQ__CustomerAmount__c, //valor do cliente
                    SBQQ__CustomerDiscount__c, //Desc. Adicional
                    SBQQ__DaysQuoteOpen__c, //dias de cotacao aberto
                    SBQQ__DistributorDiscount__c, //desconto de distribuidor
                    SBQQ__EndDate__c, // data final
                    SBQQ__ExpirationDate__c, //expira em
                    SBQQ__TotalCustomerDiscountAmount__c, //valor total desconto cliente
                    Dados_Pagamento_Enviado_a_Vindi__c,
                    SBQQ__Primary__c
                FROM SBQQ__Quote__c 
                WHERE SBQQ__Opportunity2__c =: opportunityId];
    }

    public SBQQ__Quote__c obterCotacaoDeAdesaoMaisRecenteDa(Id accountId) {
        return [SELECT
                        Id,
                        SBQQ__Account__c,
                        SBQQ__Opportunity2__c,
                        Forma_de_Pagamento__c,
                        SBQQ__NetAmount__c,
                        Cliente_deseja_ser_fidelizado__c,
                        SBQQ__EndDate__c, // data final
                        SBQQ__ExpirationDate__c, //expira em
                        SBQQ__TotalCustomerDiscountAmount__c, //valor total desconto cliente
                        Dados_Pagamento_Enviado_a_Vindi__c,
                        SBQQ__Type__c,
                        SBQQ__Primary__c
                FROM SBQQ__Quote__c 
                WHERE SBQQ__Account__c =: accountId
                AND SBQQ__Type__c =: QuotePickListsValues.ADESAO
                AND SBQQ__Primary__c = true
                ORDER BY CreatedDate desc LIMIT 1];
    }

    public List<SBQQ__Quote__c> obterCotacoesSemClienteSap() {
        return [SELECT Id, 
                       SBQQ__Account__c
                FROM SBQQ__Quote__c 
                WHERE SBQQ__Account__r.Cliente_Inserido_no_SAP__c = false
                and SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c = 'Adesão'
                and SBQQ__Account__r.Type in ('Cliente', 'Ex-Cliente')];
    }

    public List<SBQQ__Quote__c> obterCotacoesComDadosDaOportunidadePor(Set<Id> quoteIds) {
        return [SELECT
                        Id,
                        SBQQ__Account__c,
                        SBQQ__Opportunity2__r.AccountId, 
                        SBQQ__Opportunity2__r.Carencia__c, 
                        SBQQ__Opportunity2__r.CiclosDePagamento__c, 
                        SBQQ__Opportunity2__r.CloseDate, 
                        SBQQ__Opportunity2__r.ContactId, 
                        SBQQ__Opportunity2__r.Data_de_Vencimento__c, 
                        SBQQ__Opportunity2__r.Forma_de_Pagamento__c, 
                        SBQQ__Opportunity2__r.name, 
                        SBQQ__Opportunity2__r.Origem_da_Oportunidade__c, 
                        SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Opportunity2__r.CPF__c
                FROM SBQQ__Quote__c 
                WHERE Id IN :quoteIds];
    }

    public List<SBQQ__Quote__c> obterCotacoesPorCasoDeManutencao(Id casoId, Id contaId) {
        return [SELECT
                        Id,
                        CotacaoFutura__c,
                        CasoManutencao__c,
                        SBQQ__Account__c
                FROM SBQQ__Quote__c 
                WHERE CasoManutencao__c = :casoId AND SBQQ__Account__c = :contaId];
    }
}
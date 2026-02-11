public class OpportunityRepository extends AbstractRepository {

    public Opportunity obterPorId(String opportunityId) {
        return [SELECT 
                        Id,
                        Name,
                        AccountId,
                        ContactId,
                        Amount,
                        StageName,
                        IdVindiPerfilPagamento__c,
                        Forma_de_Pagamento__c,
                        Assinatura_Para_Renovacao_Escolhida__c,
                        Credito_de_Upgrade__c,
                        Assinatura_para_Upgrade__c,
                        Caso_de_Upgrade__c,
                        Bypass_Validacao__c,
                        Data_de_Vencimento__c,
                        Parecer_do_Analista__c,
                        CPF__c,
                        Tipo_da_Oportunidade__c,
                        SBQQ__Contracted__c,
                        Data_do_Limite_de_Credito__c,
                        ClearSale_Score_Geral__c,
                        ClearSale_Engajamento_Digital__c,
                        ClearSale_Potencial_de_Consumo__c,
                        ClearSale_Compra__c,
                        ClearSale_Pagamento__c,
                        ClearSale_Relacionados__c,
                        ClearSale_Dispositivo__c,
                        ClearSale_Demografia__c,
                        ClearSale_Localidade__c,
                        CreatedDate,
                        Origem_da_Oportunidade__c,
                        SBQQ__PrimaryQuote__c,
                        Account.Id_Vindi__c,
                        DataDeNascimentoDoCliente__c,
                        ContadorEnvioBiometriaFacialRetry__c,
                        ContadorReenvioValidacao__c
                FROM Opportunity
                WHERE Id =: opportunityId];
    }

    public List<Opportunity> obterPorIds(List<String> opportunityIds) {
        return [SELECT 
                        Id,
                        AccountId,
                        Amount,
                        StageName,
                        IdVindiPerfilPagamento__c,
                        Forma_de_Pagamento__c,
                        Bypass_Validacao__c,
                        Data_de_Vencimento__c,
                        Parecer_do_Analista__c,
                        CPF__c,
                        Tipo_da_Oportunidade__c,
                        SBQQ__Contracted__c,
                        Data_do_Limite_de_Credito__c,
                        AdimplenteNaAntecipacaoRenovacao__c
                FROM Opportunity
                WHERE Id IN : opportunityIds];
    }

    public Opportunity obterPor(String opportunityId) {
        List<Opportunity> opps = [SELECT 
                                    Id, 
                                    StageName,
                                    AccountId,
                                    IdVindiPerfilPagamento__c,
                                    Forma_de_Pagamento__c,
                                    Bypass_Validacao__c,
                                    Data_de_Vencimento__c,
                                    CPF__c,
                                  	Data_do_Limite_de_Credito__c
                            FROM Opportunity
                            WHERE Id =: opportunityId];

        if(opps.size() > 0)
            return opps.get(0);

        return null;
    }

     public List<Opportunity> obterPor(String accountId, List<String> fases) {
        List<Opportunity> oportunidades = [SELECT 
                                                    Id,
                                                    AccountId, 
                                                    StageName,
                                                    IdVindiPerfilPagamento__c,
                                                    Forma_de_Pagamento__c,
                                                    Bypass_Validacao__c,
                                                    Data_de_Vencimento__c,
                                                    CPF__c
                                            FROM Opportunity
                                            WHERE AccountId =: accountId
                                            AND StageName IN: fases];
        return oportunidades;
    }

    public List<Opportunity> obterPorTipo(String accountId, List<String> tipos) {
        return [SELECT 
                    Id,
                    Carencia__c,
                    Forma_de_Pagamento__c,
                    Data_de_Vencimento__c
            FROM Opportunity
            WHERE AccountId =: accountId
            AND Tipo_da_Oportunidade__c IN: tipos];
    }

    public List<Opportunity> obterPorCPF(String CPF) {
        return [SELECT 
                        Id,
                        CPF__c,
                        ClearSale_Score_Geral__c,
                        ClearSale_Engajamento_Digital__c,
                        ClearSale_Potencial_de_Consumo__c,
                        ClearSale_Compra__c,
                        ClearSale_Pagamento__c,
                        ClearSale_Relacionados__c,
                        ClearSale_Dispositivo__c,
                        ClearSale_Demografia__c,
                        ClearSale_Localidade__c,
                        ClearSale_DataDaConsulta__c
                FROM Opportunity
                WHERE CPF__c =: CPF 
                AND ClearSale_DataDaConsulta__c = LAST_N_DAYS:60
                    ORDER BY ClearSale_DataDaConsulta__c DESC LIMIT 1];
    }

    public List<Opportunity> oportunidadesRenovacaoQueEncerraramOntem() {
        return [SELECT Id, 
                    StageName,
                    SBQQ__PrimaryQuote__c,
                    IdVindiPerfilPagamento__c,
                    Forma_de_Pagamento__c,
                    Bypass_Validacao__c,
                    CloseDate,
                    Tipo_da_Oportunidade__c,
                    Data_de_Vencimento__c
                FROM Opportunity
                WHERE CloseDate =: Date.today().addDays(-1) AND StageName = 'Em Renovação' AND SBQQ__PrimaryQuote__c != null AND Tipo_da_Oportunidade__c = 'Renovação'];
    }

    public List<Opportunity> obterOportunidadesAbertasOuFechadasRecentementeDa(Account conta, Date diaFechadoRecente) {
        return [SELECT 
                        Id,
                        Name,
                        StageName,
                        Tipo_da_Oportunidade__c,
                        SBQQ__PrimaryQuote__c,
                        SBQQ__PrimaryQuote__r.SBQQ__NetAmount__c,
                        CloseDate,
                        CreatedDate
                FROM Opportunity
                WHERE AccountId =: conta.Id
                AND ((IsClosed = false 
                OR (IsClosed = true
                AND CloseDate >=: diaFechadoRecente)))];
    }

    public List<Opportunity> obterOportunidadesDeRenovacaoDeContratosCancelados(List<Contract> contratosCancelados) {
        return [SELECT
                    ID,
                    StageName,
                    SBQQ__RenewedContract__c,
                    Bypass_Validacao__c,
                    Motivo_do_Insucesso__c 
                    FROM Opportunity
                    WHERE SBQQ__RenewedContract__c IN: contratosCancelados
                    AND StageName !=: OpportunityPickListsValues.FECHADOGANHO];
    }

    public String obterEmailDaOportunidade(Id id){
        Opportunity opEmail = [select Account.Email__c  from Opportunity where Id =: id].get(0);
        return opEmail.Account.Email__c;
    }

    public Opportunity obterPorAssinatura(String idAssinatura) {
        List<SBQQ__Subscription__c> subscription = [select 
                                                            SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__c  
                                                    FROM SBQQ__Subscription__c 
                                                    WHERE Id =: idAssinatura LIMIT 1];

        if(subscription.size() == 0)
            return null;

        return obterPorId(subscription.get(0).SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__c );
    }

    public List<Opportunity> buscarOportunidadeParaGanhar(String subscriptionVindiId, String customerVindiId) {
        return [SELECT Id, Data_de_Vencimento__c
                FROM Opportunity 
                WHERE (Account.Id_Assinatura_Vindi__c =: subscriptionVindiId OR Account.Id_Vindi__c =: customerVindiId)
                AND (Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ADESAO OR Tipo_da_Oportunidade__c =: OpportunityPickListsValues.REATIVACAO)
                AND StageName =: OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS
                LIMIT 1];
    }

    public List<Opportunity> buscarOportunidadesInativasParaPerdaAutomatica() {
        return [SELECT Id, 
                        Name, 
                        StageName, 
                        AccountId, 
                        Account.Id_Vindi__c, 
                        Motivo_do_Insucesso__c
                FROM Opportunity 
                WHERE LastStageChangeInDays >=: ConfiguracaoEmpresaUtils.obterDiasOportunidadePendente()
                AND Tipo_de_Pendencia__c =: OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS
                AND (Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ADESAO OR Tipo_da_Oportunidade__c =: OpportunityPickListsValues.REATIVACAO)
                AND StageName =: OpportunityPickListsValues.PENDENTE];
    }

    public List<Opportunity> buscarOportunidadeParaPendenciar(String customerVindiId) {
        return [SELECT Id, Name, Tipo_da_Oportunidade__c, AccountId
                FROM Opportunity 
                WHERE Account.Id_Vindi__c =: customerVindiId
                AND (Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ADESAO OR Tipo_da_Oportunidade__c =: OpportunityPickListsValues.REATIVACAO)
                AND StageName =: OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS
                LIMIT 1];
    }

    public List<Opportunity> obterOportunidadesParaCosultaDeBiometria() {

        List<String> statusScoreBiometrico = new List<String> {
            OpportunityPickListsValues.RESULTADO_PENDENTE, 
            OpportunityPickListsValues.FALHA_AO_CONSULTAR
        };

        return [SELECT 
                        Id,
                        DataDeConsultaDaBiometria__c,
                        ScoreBiometrico__c,
                        StatusDaBiometriaFacial__c,
                        ClearSaleTransactionId__c,
                        Carencia__c
                FROM Opportunity
                WHERE ScoreBiometrico__c IN: statusScoreBiometrico
                      AND StatusDaBiometriaFacial__c = :OpportunityPickListsValues.ENVIADA
                      AND ClearSaleTransactionId__c != null
                      AND StageName = :OpportunityPickListsValues.ANALISE_CREDITO];
    }

    public List<Opportunity> obterOportunidadesParaRetryClearSales() {
        return [
            SELECT 
                Id,
                Name,
                CPF__c,
                AccountId,
                ContactId,
                ContadorEnvioBiometriaFacialRetry__c,
                DataDeNascimentoDoCliente__c
            FROM Opportunity
            WHERE StageName =: OpportunityPickListsValues.ANALISE_CREDITO
            AND Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ADESAO
            AND (ContadorEnvioBiometriaFacialRetry__c <= 5 OR ContadorEnvioBiometriaFacialRetry__c = null)
            AND ClearSaleTransactionId__c = null
        ];
    }

    public List<Opportunity> obterOportunidadeParaRetryValidacaoBancaria(String oportunidadeId) {
        return [
            SELECT 
                Id,
                ContadorReenvioValidacao__c,
                ReenviarParaValidacaoBancaria__c
            FROM Opportunity
            WHERE StageName =: OpportunityPickListsValues.PENDENTE
            AND ContadorReenvioValidacao__c < 5
            AND ReenviarParaValidacaoBancaria__c = true
            AND Id =: oportunidadeId
        ];
    }
}
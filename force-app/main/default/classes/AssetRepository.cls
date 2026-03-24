/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Asset
 * @Data: 06/12/2021
 */

 public class AssetRepository extends AbstractRepository {

    public List<Asset> obterPor(List<Id> assinaturaIds) {
        return [SELECT Id,
                        Name,
                        AccountId,
                        SBQQ__CurrentSubscription__c, //Assinatura Atual
                        Price,
                        Status,
                		Credito__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        Data_de_Utilizacao__c,
                        Utilizacao__c,
                        CreatedDate,
                        Data_Validade_Inicio__c,
                        Data_Validade_Fim__c,
                        SBQQ__CurrentSubscription__r.Name,
                        Account.Name,
                        Account.Numero_do_Documento_2__c,
                        AtivoFuturo__c,
                        Resgate__c,
                        Valor_de_resgate__c,
                        SBQQ__CurrentSubscription__r.SBQQ__StartDate__c, 
                        SBQQ__CurrentSubscription__r.SBQQ__EndDate__c
        FROM Asset
        WHERE SBQQ__CurrentSubscription__c IN: assinaturaIds];
    }

    public List<Asset> obterPor(Id assinaturaId) {
        return [SELECT Id,
                        Name,
                        AccountId,
                        SBQQ__CurrentSubscription__c, //Assinatura Atual
                        Price,
                        Status,
                		Credito__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        Data_de_Utilizacao__c,
                        Utilizacao__c,
                        CreatedDate,
                        Data_Validade_Fim__c,
                        SBQQ__CurrentSubscription__r.Name,
                        Account.Name,
                        Account.Numero_do_Documento_2__c
        FROM Asset
        WHERE SBQQ__CurrentSubscription__c =: assinaturaId];
    }

    public List<Asset> obterPor(String assinaturaId, List<String> status, Integer take) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c, //Assinatura Atual
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Data_de_Utilizacao__c
                            FROM Asset
                            WHERE SBQQ__CurrentSubscription__c =: assinaturaId
                            AND Status IN: status
                            LIMIT: take];
        return Assets;
    }

    public List<Asset> obterPor(List<String> assinaturasIds, List<String> status) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Data_de_Utilizacao__c,
                                    Resgate__c,
                                    Resgate__r.Name
                            FROM Asset
                            WHERE SBQQ__CurrentSubscription__c IN: assinaturasIds
                            AND Status IN: status];
        return Assets;
    }

    public List<Asset> obterPorContrato(Set<Id> contratosId, List<String> status) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__Contract__c,
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Data_de_Utilizacao__c
                            FROM Asset
                            WHERE SBQQ__CurrentSubscription__r.SBQQ__Contract__c IN: contratosId
                            AND Status IN: status];
        return Assets;
    }

    public List<Asset> obterPor(String accountId, List<String> status) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    Status,
                                    AccountId,
                                    SBQQ__CurrentSubscription__c, 
                                    Price,
                                    Data_de_Utilizacao__c,
                                    Utilizacao__c,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Resgate__c,
                                    Resgate__r.Name
                            FROM Asset
                            WHERE AccountId =: accountId
                            AND Status IN: status];
        return Assets;
    }
    
    public List<Asset> diariasQueVaoExpirar(){
        List<Asset> assets = [SELECT 
                                    Id,
                                    Name,
                                    Vigencia_da_Diaria__c,
                                    AccountId,
                                    Data_Validade_Inicio__c,
                                    Data_Validade_Fim__c,
                                    SBQQ__CurrentSubscription__c,
                                    Preco_liquido__c,
                                    Preco_de_lista__c,
                                    SBQQ__CurrentSubscription__r.AssinaturaBonificada__c
                               FROM Asset 
                               WHERE Data_Validade_Fim__c < :Date.Today() 
                               AND Status = 'Disponível'];
        return assets;

    }

    public List<Asset> obterPor(Resgate__c resgate, List<String> status) {
        List<Asset> assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Resgate__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Data_de_Utilizacao__c
                            FROM Asset
                            WHERE Resgate__c =: resgate.Id
                            AND Status IN: status];
        return assets;
    }

    public List<Asset> obterPorResgates(List<String> resgatesIds, List<String> status) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__NetPrice__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__Discount__c,
                                    SBQQ__CurrentSubscription__r.AssinaturaBonificada__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__Contract__r.Status,
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Resgate__c,
                                    Data_de_Utilizacao__c,
                                    Valor_de_resgate__c,
                                    Product2Id,
                                    Product2.IdSAP__c,
                                    Product2.Categoria_SAP__c,
                                    Product2.Control_Account__c,
                                    DocEntry__c,
                                    DocEntry_PC__c,
                                    Preco_liquido__c,
                                    Preco_de_lista__c,
                                    Product2.Valor_Maximo__c,
                                    AtivoFuturo__c,
                                    ValorDeUtilizacao__c
                            FROM Asset
                            WHERE Resgate__c IN: resgatesIds
                            AND Status IN: status];
        return Assets;
    }

    public List<Asset> obterAtivosVinculadosAoResgate(String resgateId){
        List<Asset> Assets = [SELECT Id,
                                     DocEntry__c,
                                     DocEntry_PC__c,
                                     Valor_de_resgate__c,
                                     SBQQ__CurrentSubscription__c,
                                     SBQQ__CurrentSubscription__r.Name,
                                     SBQQ__CurrentSubscription__r.SBQQ__EndDate__c,
                                     SBQQ__CurrentSubscription__r.SBQQ__StartDate__c,
                                     SBQQ__CurrentSubscription__r.SBQQ__ProductName__c,
                                     SBQQ__CurrentSubscription__r.SBQQ__Product__r.Valor_Maximo__c                                     
                              FROM Asset
                              WHERE Resgate__c = :resgateId];
        return Assets;
    }

    public List<Asset> obterPorResgatesParaPedidos(List<String> resgatesIds, List<String> status) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__Discount__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__NetPrice__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__ListPrice__c,
                                    SBQQ__CurrentSubscription__r.AssinaturaBonificada__c,
                                    SBQQ__CurrentSubscription__r.SBQQ__Contract__r.Status,
                                    SBQQ__CurrentSubscription__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Resgate__c,
                                    Data_de_Utilizacao__c,
                                    Valor_de_resgate__c,
                                    Product2Id,
                                    Product2.IdSAP__c,
                                    Product2.Categoria_SAP__c,
                                    Product2.Control_Account__c,
                                    DocEntry__c,
                                    DocEntry_PC__c,
                                    Preco_liquido__c,
                                    ValorDeUtilizacao__c
                            FROM Asset
                            WHERE Resgate__c IN: resgatesIds
                            AND Status IN: status
                            AND (DocEntry__c = null OR DocEntry_PC__c = null)];
                            
        return Assets;
    }

    public List<Asset> obterDaConta(Id contaId, Date dataInicio, Date dataFim) {
        Time horaInicio = Time.newInstance(0, 0, 0, 0);
        Time horaFim = Time.newInstance(23, 59, 59, 0);

       return [SELECT
                    Id,
                    Name,
                    CreatedDate,
                    Data_Validade_Fim__c,
                    Status,
                    Utilizacao__c,
                    Data_de_Utilizacao__c,
                    AccountId,
                    SBQQ__CurrentSubscription__r.Name,
                    Account.Name,
                    Account.Numero_do_Documento_2__c
                FROM Asset
                WHERE AccountId =: contaId 
                AND Name LIKE 'Diária %' 
                AND CreatedDate >=: Datetime.newInstance(dataInicio, horaInicio)
                AND CreatedDate <=: Datetime.newInstance(dataFim, horaFim)
                ORDER BY LastModifiedDate DESC];
    }

    public List<Asset> obterDaAssinatura(Id assinaturaId, Date dataInicio, Date dataFim) {
        Time horaInicio = Time.newInstance(0, 0, 0, 0);
        Time horaFim = Time.newInstance(23, 59, 59, 0);

        return [SELECT
                    Id,
                    Name,
                    CreatedDate,
                    Data_Validade_Fim__c,
                    Status,
                    Utilizacao__c,
                    Data_de_Utilizacao__c,
                    AccountId,
                    SBQQ__CurrentSubscription__r.Name,
                    Account.Name,
                    Account.Numero_do_Documento_2__c
                FROM Asset
                WHERE SBQQ__CurrentSubscription__c =: assinaturaId
                AND Name LIKE 'Diária %' 
                AND CreatedDate >=: Datetime.newInstance(dataInicio, horaInicio)
                AND CreatedDate <=: Datetime.newInstance(dataFim, horaFim)
                ORDER BY LastModifiedDate DESC];
    }

    public List<Asset> obterDisponiveisPorContaComLimite (Id idDaConta, Integer limite) {
        return [SELECT Id FROM Asset WHERE AccountId = :idDaConta AND Status = 'Disponível' LIMIT :limite];
    }

    /**
     * @author Daniel Fehnle @ Deloitte
     * @date 23/08/2022
     * @description Busca ativos com status disponíveis relacionados ao set de Ids de Assinatura passado por parâmetro.
     * @param setIdAssinaturas Set de Ids de Assinaturas relacionadas com os Ativos
     * @return Lista de Ativos disponíveis
     */
    public List<Asset> obterDisponiveisPorAssinatura(Set<Id> setIdAssinaturas)
    {
        return [SELECT Id, SBQQ__CurrentSubscription__c FROM Asset 
                WHERE SBQQ__CurrentSubscription__c IN :setIdAssinaturas 
                AND Status = :AssetPickListsValues.DISPONIVEL];
    }

    /**
     * @author Daniel Fehnle @ Deloitte
     * @date 25/08/2022
     * @description Busca a quantidade de ativos com status disponíveis relacionados ao set de Ids de Assinatura passado por parâmetro.
     * @param setIdAssinaturas Set de Ids de Assinaturas relacionadas com os Ativos
     * @return AggregateResult com a quantidade de Ativos disponíveis por Assinatura
     */
    public List<AggregateResult> obterDisponiveisPorAssinaturaGroupBy(Set<Id> setIdAssinaturas)
    {
        return [SELECT COUNT(Id) totalDiarias, SBQQ__CurrentSubscription__c FROM Asset 
                WHERE SBQQ__CurrentSubscription__c IN :setIdAssinaturas 
                AND Status = :AssetPickListsValues.DISPONIVEL
                GROUP BY SBQQ__CurrentSubscription__c];
    }


    /**
     * @author Daniel Fehnle @ Deloitte
     * @date 03/10/2022
     * @description Busca o tipo de produto relacionado com a assinatura e o resgate
     * @param resgateId Id do resgate relacionado com os Ativos
     * @return String com o tipo de produto (DUPLO ou FAMILIA)
     */
    public String obterTipoDeProdutoPorAssinatura(Id resgateId)
    {
        String tipoProduto = 'FAMILIA';

        for(AggregateResult ativo: [SELECT COUNT(Id), ProductCode
                                    FROM Asset WHERE Resgate__c =: resgateId GROUP BY ProductCode])
        {
            String codigoProduto = (String) ativo.get('ProductCode');
            if(codigoProduto.containsIgnoreCase('DUPLO'))
            {
                tipoProduto = 'DUPLO';
                break;
            }
        }
        return tipoProduto;
    }
    
    /**
     * @author Daniel Fehnle @ Deloitte
     * @date 06/10/2022
     * @description Busca o tipo de produto relacionado com a assinatura e o resgate 
     *              (Ordenado pelo valor minimo do Produto relacionado)
     * @param resgateId Id do resgate relacionado com os Ativos
     * @return String com o tipo de produto (DUPLO ou FAMILIA)
     */
    public List<Asset> obterAtivosReservadosOrdenadosPorOrdemDeClassificacao(Set<String> setResgateIds, Set<String> status) 
    {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c,
                                    Price,
                                    Status,
                                    Product2Id,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Resgate__c,
                                    Data_de_Utilizacao__c,
                                    Valor_de_resgate__c
                            FROM Asset
                            WHERE Resgate__c IN: setResgateIds
                            AND Status IN: status
                            ORDER BY Product2.SBQQ__SortOrder__c ASC];
        return Assets;
    }
    
    /**
     * @author Daniel Fehnle @ Deloitte
     * @date 19/10/2022
     * @description Busca a quantidade de ativos prorrogados para validação de Congelamento de Contrato
     * @param String Lista com Ids de Assinaturas
     * @return Quantidade de ativos prorrogados
     */    
    public Integer obterTotalDeAtivosProrrogados(List<String> lstAssinaturasId)
    {
        return [SELECT COUNT() 
                FROM Asset 
                WHERE SBQQ__CurrentSubscription__c IN :lstAssinaturasId 
                AND Quant_de_prorrogacoes__c > 0];
    }

    public List<Asset> obterResgatesParaGerarPedidoDeVenda(Date dataMinimaDeValidacao) {
        return [SELECT Resgate__c
                FROM Asset
                WHERE Resgate__c != NULL
                AND DocEntry__c = NULL
                AND Resgate__r.CriadoNoSAP__c = false
                AND Resgate__r.Administracao_Hotelaria__r.Name != NULL
                AND Resgate__r.Check_out__c <=: dataMinimaDeValidacao
                AND Resgate__r.RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                AND Resgate__r.Legado__c = false
                AND (Resgate__r.Status__c = 'Utilizado' OR(Resgate__r.Status__c = 'Cancelado' AND Resgate__r.CancelamentoComMulta__c=true))
                ORDER BY Resgate__c];
    }


     public List<Asset> obterDisponiveisPorAssinatura(Set<Id> setIdAssinaturas, Date dataDeCheckIn)
     {
         return [SELECT Id, AccountId, SBQQ__CurrentSubscription__c, SBQQ__CurrentSubscription__r.SBQQ__Account__c, Product2.Valor_Maximo__c FROM Asset
         WHERE SBQQ__CurrentSubscription__c IN :setIdAssinaturas
         AND Data_de_validade_projetada__c >= :dataDeCheckIn
         AND (Status = :AssetPickListsValues.DISPONIVEL OR Status = :AssetPickListsValues.INDISPONIVEL)];
     }

     public List<AggregateResult> obterDisponiveisPorAssinaturaGroupBy(Set<Id> setIdAssinaturas, Date dataDeCheckIn)
     {
         return [SELECT COUNT(Id) totalDiarias, SBQQ__CurrentSubscription__c FROM Asset
         WHERE SBQQ__CurrentSubscription__c IN :setIdAssinaturas
         AND (Status = :AssetPickListsValues.DISPONIVEL OR Status = :AssetPickListsValues.INDISPONIVEL)
         AND Data_de_validade_projetada__c >= :dataDeCheckIn
         GROUP BY SBQQ__CurrentSubscription__c];
     } 

     public List<Asset> obterPorManutencaoTemporaria(String assinaturaId, List<String> status, Integer take) {
        List<Asset> Assets = [SELECT 
                                    Id,
                                    Name,
                                    AccountId,
                                    Data_Validade_Fim__c,
                                    Data_Validade_Inicio__c,
                                    Quant_de_prorrogacoes__c,
                                    Quant_de_meses_prorrogados__c,
                                    SBQQ__CurrentSubscription__c, //Assinatura Atual
                                    Price,
                                    Status,
                                    SBQQ__SubscriptionStartDate__c,
                                    SBQQ__SubscriptionEndDate__c,
                                    Data_de_Utilizacao__c
                            FROM Asset
                            WHERE SBQQ__CurrentSubscription__c =: assinaturaId
                            AND Status IN: status AND Manutencao_temporaria__c = false
                            LIMIT: take];
        return Assets;
    }
    
    // query utilizada para abastecer o batch ApropriacaoAtivosExpiradosBatch
    public AggregateResult[] obterAtivosExpiradosParaApropriacao() {
        return new List<AggregateResult>();
    }

    public List<Asset> obterDisponiveisEIndisponiveisPorAssinatura(Id assinaturaId) {
        return [SELECT Id, 
                    Manutencao_temporaria__c,
                    Status, 
                    SBQQ__CurrentSubscription__c 
                FROM Asset
                WHERE SBQQ__CurrentSubscription__c =: assinaturaId
                AND (Status =: AssetPickListsValues.DISPONIVEL OR Status =: AssetPickListsValues.INDISPONIVEL)];
    }

    public List<Asset> obterDisponiveisEReservadosPorAssinatura(Set<Id> assinaturaIds) {
        return [SELECT Id, 
                    Data_Validade_Fim__c,
                    Status,
                    AccountId,
                    AtivoFuturo__c,
                    SBQQ__CurrentSubscription__c,
                    SBQQ__CurrentSubscription__r.SBQQ__StartDate__c,
                    SBQQ__CurrentSubscription__r.SBQQ__EndDate__c,
                    SBQQ__CurrentSubscription__r.SBQQ__Contract__r.EndDate,
                    SBQQ__CurrentSubscription__r.SBQQ__QuoteLine__r.DocEntry__c
                FROM Asset
                WHERE SBQQ__CurrentSubscription__c IN :assinaturaIds
                AND (Status =: AssetPickListsValues.DISPONIVEL OR Status =: AssetPickListsValues.RESERVADO)];
    }

    public List<Asset> obterAtivosReservadosPorAssinatura(Set<Id> assinaturaIds){
        return [SELECT Id,
                       Status,
                       AccountId,
                       SBQQ__CurrentSubscription__c
                FROM Asset
                WHERE SBQQ__CurrentSubscription__c IN :assinaturaIds
                AND Status =: AssetPickListsValues.RESERVADO];
    }
}
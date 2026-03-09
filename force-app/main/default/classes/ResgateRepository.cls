/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Resgate__c
 * @Data: 19/01/2022
 */

public class ResgateRepository extends AbstractRepository {

    public Resgate__c obterPorId(Id resgateId) {
        List<Resgate__c> resgates = [SELECT Id,
                                            Name,
                                            IdSAP__c,
                                            CreatedDate,
                                            Numero_da_reserva__c,
                                            ValorComplementoSemMargem__c,
                                            ValorOriginalDoComplemento__c,
                                            Caso__c,
                                            Detalhes__c,
                                            Diferenca__c,
                                            Credito_convertido__c,
                                            Valor_do_pacote__c,
                                            Fatura__c,
                                            IdVindiFatura__c,
                                            Status__c,
                                            Administracao_Hotelaria__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.PrazoPagamento__c,
                                            Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                                            Administracao_Hotelaria__r.Amenidades__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                                            Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                                            CartaDeCredito__c,
                                            CartaDeCredito__r.Valor_inicial__c,
                                            CartaDeCredito__r.Data_de_validade__c,
                                            Check_in__c,
                                            Check_out__c,
                                            Data_Cancelamento_Gratis__c,
                                            Conta__c,
                                            Conta__r.Name,
                                            Conta__r.Email__c,
                                            Conta__r.Id_Assinatura_Vindi__c,
                                            Conta__r.Id_SAP__c,
                                            Conta__r.Id_SAP_txt__c,
                                            Pontuacao_da_reserva__c,
                                            Legado__c,
                                            RecordTypeId,
                                            Valor__c,
                                            IdVindiComplemento__c,
                                            QuantidadeParcelasComplemento__c,
                                            ValorComplemento__c,
                                            CancelamentoComMulta__c,
                                            DataProximoVencimento__c,
                                            Valor_de_reembolso__c,
                                            ValorDeUtilizacao__c,
                                            DataDoCancelamento__c,
                                            Quartos_confirmados__c,
                                            DocEntryParcelaoComplemento__c,
                                            ReconNum__c
                                    FROM Resgate__c
                                    WHERE Id =: resgateId];

        if(resgates.size() > 0)
            return resgates[0];
        return null;
    }
	
    public List<Resgate__c> obterPorIds(List<Id> resgatesIds) {
        return [SELECT Id,
                        Name,
                        IdSAP__c,
                        CreatedDate,
                        Numero_da_reserva__c,
                        Caso__c,
                        Detalhes__c,
                        Diferenca__c,
                        Credito_convertido__c,
                        Valor_do_pacote__c,
                        Fatura__c,
                        IdVindiFatura__c,
                        Status__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Administracao_Hotelaria__r.Amenidades__c,
                        Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        CartaDeCredito__c,
                        CartaDeCredito__r.Valor_inicial__c,
                        CartaDeCredito__r.Data_de_validade__c,
                        Check_in__c,
                        Check_out__c,
                        Data_Cancelamento_Gratis__c,
                        Conta__c,
                        Conta__r.Name,
                        Conta__r.Email__c,
                        Conta__r.Id_Assinatura_Vindi__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        Pontuacao_da_reserva__c,
                        Legado__c,
                        RecordTypeId,
                        Valor__c,
                        IdVindiComplemento__c,
                        QuantidadeParcelasComplemento__c,
                        ValorComplemento__c,
                        CancelamentoComMulta__c,
                        DataProximoVencimento__c,
                        Valor_de_reembolso__c,
                        ValorDeUtilizacao__c
                FROM Resgate__c
                WHERE Id IN: resgatesIds];
    }

    public Resgate__c obterPorNumeroDaReserva(String numeroDaReserva) {
        List<Resgate__c> resgates = [SELECT Id,
                                            Name,
                                            Pontuacao_da_reserva__c,
                                            Numero_da_reserva__c,
                                            Caso__c,
                                            Conta__c,
                                            Conta__r.Id_Assinatura_Vindi__c,
                                            Status__c,
                                            Check_in__c,
                                            Check_out__c,
                                            Data_Cancelamento_Gratis__c,
                                            Administracao_Hotelaria__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Amenidades__c,
                                            Administracao_Hotelaria__r.Hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                                            Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                                            CartaDeCredito__c,
                                            CartaDeCredito__r.Valor_inicial__c,
                                            CartaDeCredito__r.Data_de_validade__c,
                                            Legado__c,
                                            RecordTypeId,
                                            Valor__c,
                                            IdVindiComplemento__c,
                                            QuantidadeParcelasComplemento__c,
                                            ValorComplemento__c,
                                            CancelamentoComMulta__c,
                                            ValorDeUtilizacao__c
                                    FROM Resgate__c 
                                    WHERE Numero_da_reserva__c =: numeroDaReserva
                                    AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA];

        if(resgates.size() > 0)
            return resgates[0];
        return null; 
    }

    public Resgate__c obterPorIdCasoAndCheckinAndCheckout(Id idDoCaso, Date dataDeCheckIn, Date dataDeCheckOut) {
        system.debug('obterPorIdCasoAndCheckinAndCheckout: '+idDoCaso + ', ' + dataDeCheckIn + ', ' + dataDeCheckOut);
        List<Resgate__c> resgates = [SELECT Id,
                                            Name,
                                            Pontuacao_da_reserva__c,
                                            Numero_da_reserva__c,
                                            Caso__c,
                                            Conta__c,
                                            Status__c,
                                            Check_in__c,
                                            Check_out__c,
                                            Data_Cancelamento_Gratis__c,
                                            Administracao_Hotelaria__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Amenidades__c,
                                            Administracao_Hotelaria__r.Hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                                            Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                                            Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                                            Legado__c,
                                            RecordTypeId
                                    FROM Resgate__c 
                                    WHERE Caso__c =: idDoCaso
                                    //AND Check_in__c =: dataDeCheckIn
                                    //AND Check_out__c =: dataDeCheckOut
                                    AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA];

        system.debug('obterPorIdCasoAndCheckinAndCheckout resgates.size(): '+resgates.size());              
        if(resgates.size() > 0)
            return resgates[0];
        return null; 
    }

    // Query utilizada para gerar os pedidos de compra
    public List<Resgate__c> obterResgateDeReservasMontreal(Date dataMinimaDeValidacao) {
        return [SELECT Id,
                        Name,
                        Caso__c,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        CriadoNoSAP__c,
                        Status__c,
                        Check_in__c,
                        Check_out__c,
                        Numero_da_reserva__c,
                        Administracao_Hotelaria__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Name,
                        Administracao_Hotelaria__r.Amenidades__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Pool__c,
                        Administracao_Hotelaria__r.CardCodeSAPFormula__c,
                        CancelamentoComMulta__c,
                        Valor__c,
                        Pontuacao_da_reserva__c,
                        RecordTypeId,
                        IdVindiComplemento__c,
                        ValorComplemento__c,
                        ValorComplementoSemMargem__c,
                        QuantidadeParcelasComplemento__c,
                        ValorDeUtilizacao__c 
                FROM Resgate__c 
                WHERE CriadoNoSAP__c = false
                AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                AND Administracao_Hotelaria__r.Name != null
                AND Check_out__c <: dataMinimaDeValidacao
                AND Legado__c = false
                AND (Status__c IN (:ResgatePickListsValues.UTILIZADO,
                                   :ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL) OR (Status__c = :ResgatePickListsValues.CANCELADO AND CancelamentoComMulta__c = true))];

    }

    // Query utilizada para gerar os pedidos após fluxo de No-Show
    public List<Resgate__c> obterResgateDeReservasMontrealPorId(String resgateId) {
        return [SELECT Id,
                        Name,
                        Caso__c,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        CriadoNoSAP__c,
                        Status__c,
                        Check_in__c,
                        Check_out__c,
                        Numero_da_reserva__c,
                        Administracao_Hotelaria__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Name,
                        Administracao_Hotelaria__r.Amenidades__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Pool__c,
                        Administracao_Hotelaria__r.CardCodeSAPFormula__c,
                        CancelamentoComMulta__c,
                        Valor__c,
                        Pontuacao_da_reserva__c,
                        RecordTypeId,
                        IdVindiComplemento__c,
                        ValorComplemento__c,
                        ValorComplementoSemMargem__c,
                        QuantidadeParcelasComplemento__c,
                        ValorDeUtilizacao__c 
                FROM Resgate__c 
                WHERE Id = :resgateId
                AND CriadoNoSAP__c = false
                AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                AND Administracao_Hotelaria__r.Name != null];
    }

    // Query utilizada para gerar os pedidos de venda, baseado numa lista de resgates populado pelo método obterResgatesParaGerarPedidoDeVenda da classe AssetRepository
    public List<Resgate__c> obterResgateDeReservasMontrealParaGerarPedidoDeVenda(Set<Id> setResgatesId) {
        return [SELECT Id,
                    Name,
                    Caso__c,
                    Conta__c,
                    CriadoNoSAP__c,
                    Status__c,
                    Check_in__c,
                    Check_out__c,
                    Numero_da_reserva__c,
                    Administracao_Hotelaria__c,
                    Administracao_Hotelaria__r.Nome_padrao__c,
                    Administracao_Hotelaria__r.Name,
                    Administracao_Hotelaria__r.Amenidades__c,
                    Administracao_Hotelaria__r.Hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                    Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                    Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Pool__c,
                    CancelamentoComMulta__c,
                    Valor__c,
                    Pontuacao_da_reserva__c,
                    RecordTypeId,
                    ValorDeUtilizacao__c
            FROM Resgate__c 
            WHERE Id IN: setResgatesId];
    }

    // Query utilizada para integrar os pedidos de venda e compra baseado num Set de números de reserva, utilizado pelo script de execução manual
    public List<Resgate__c> obterResgateDeReservasMontrealPorNumeroDaReserva(Set<String> setNumerosReserva) {
        return [SELECT Id,
                        Name,
                        Caso__c,
                        Conta__c,
                        CriadoNoSAP__c,
                        Status__c,
                        Check_in__c,
                        Check_out__c,
                        Numero_da_reserva__c,
                        Administracao_Hotelaria__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Name,
                        Administracao_Hotelaria__r.Amenidades__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Pool__c,
                        CancelamentoComMulta__c,
                        Valor__c,
                        Pontuacao_da_reserva__c,
                        RecordTypeId,
                        ValorDeUtilizacao__c 
                FROM Resgate__c 
                WHERE Numero_da_reserva__c IN: setNumerosReserva];
    }


    public List<Resgate__c> obterPorAccountId(String accountId, List<String> status, String recordTypeId) {
        return [ SELECT Id,
                            Name,
                            Caso__c,
                            Conta__c,
                            Detalhes__c,
                            Diferenca__c,
                            Credito_convertido__c,
                            Valor_do_pacote__c,
                            Fatura__c,
                            IdVindiFatura__c,
                            Status__c,
                            Pontuacao_da_reserva__c,
                            RecordTypeId
            FROM Resgate__c 
            WHERE Conta__c =: accountId 
            AND Status__c IN: status 
            AND RecordTypeId =: recordTypeId];
    }
    
    public List<Resgate__c> obterPorQueryDinamica(List<String> campos, String query) {
        String selectString = 'SELECT Id';
        String fromObjAndWhere = ' FROM Resgate__c WHERE ';
        
        for(String campo : campos) {
            selectString += ', '+campo;
        }
        return Database.query(selectString+fromObjAndWhere+query);
    }

    public List<Resgate__c> obterUltimasReservasDaConta(Id contaId, List<String> status, Integer limite) {
        return [SELECT Id,
                        Name,
                        Numero_da_reserva__c,
                        Caso__c,
                        Detalhes__c,
                        Diferenca__c,
                        Status__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Check_in__c,
                        Check_out__c,
                        Conta__c,
                        Conta__r.Name,
                        Conta__r.Email__c,
                        Pontuacao_da_reserva__c,
                        RecordTypeId
                FROM Resgate__c
                WHERE Conta__c =: contaId
                AND Status__c IN: status
                AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                ORDER BY CreatedDate DESC
                LIMIT : limite];
    }

    public List<Resgate__c> obterPorNomeDoResgate(Set<String> setNomesResgate) {
        return [SELECT Id,
                        Name,
                        IdSAP__c,
                        CriadoNoSAP__c,
                        Valor_de_reembolso__c,
                        RecordTypeId
                FROM Resgate__c 
                WHERE Name IN: setNomesResgate];        
    }

    public List<Resgate__c> obterResgatesDeConversaoParaIntegracaoDePedidos() {
        return [SELECT Id,
                        Name,
                        Conta__c,
                        IdSAP__c,
                        CriadoNoSAP__c,
                        Status__c,
                        Conta__r.Id_SAP_txt__c,
                        Conta__r.Id_SAP__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Caso__c,
                        ValorDeUtilizacao__c
                FROM Resgate__c 
                WHERE CriadoNoSAP__c = false
                AND RecordTypeId =: ResgateTipoDeRegistro.CONVERSAO
                AND Legado__c = false
                AND Status__c =: ResgatePickListsValues.CONCLUIDO
                AND Id IN (SELECT Resgate__c 
                            FROM Asset 
                            WHERE Resgate__c != null 
                            AND Status =: AssetPickListsValues.EM_CONVERSAO
                            AND (DocEntry__c = null OR DocEntry_PC__c = null))];
    }    

    public List<Resgate__c> obterResgatesDeRessarcimentoParaIntegracaoDePedidos() {
        return [SELECT Id,
                        Name,
                        Conta__c,
                        IdSAP__c,
                        CriadoNoSAP__c,
                        Status__c,
                        Valor_de_reembolso__c,
                        ValorDeUtilizacao__c
                FROM Resgate__c 
                WHERE CriadoNoSAP__c = false
                AND RecordTypeId =: ResgateTipoDeRegistro.RESSARCIMENTO
                AND Legado__c = false
                AND Status__c =: ResgatePickListsValues.CONCLUIDO
                AND Id IN (SELECT Resgate__c 
                            FROM Asset 
                            WHERE Resgate__c != null 
                            AND Status =: AssetPickListsValues.CONVERTIDO
                            AND (DocEntry__c = null OR DocEntry_PC__c = null))];
    }   

    public List<Resgate__c> obterResgatesComComplementoParaIntegracaoComSAP() {
        return [SELECT Id, 
                        Conta__c, 
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        Conta__r.Id_Assinatura_Vindi__c,
                        CreatedDate, 
                        Check_in__c,
                        Check_out__c,
                        DataProximoVencimento__c,
                        Numero_da_reserva__c,
                        IdVindiComplemento__c,
                        QuantidadeParcelasComplemento__c,
                        ValorComplemento__c
                FROM Resgate__c
                WHERE ValorComplemento__c > 0
                AND RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                AND Status__c !=: ResgatePickListsValues.CANCELADO
                AND DocEntryParcelaoComplemento__c = null];
    }

    public List<Resgate__c> obterResgatePeloIdVindiComplemento(String idVindiComplemento) {
        return [SELECT Id, 
                        Conta__c, 
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        Conta__r.Id_Assinatura_Vindi__c,
                        CreatedDate, 
                        Check_in__c,
                        Check_out__c,
                        DataProximoVencimento__c,
                        Numero_da_reserva__c,
                        IdVindiComplemento__c,
                        QuantidadeParcelasComplemento__c,
                        ValorComplemento__c
                FROM Resgate__c
                WHERE IdVindiComplemento__c =: idVindiComplemento];
    }

    public List<Resgate__c> obterResgateClubeMontrealConfirmada(Set<Id> contasIds) {
        return [SELECT Id,
                        Conta__r.Id,
                        Check_in__c 
                FROM Resgate__c 
                WHERE RecordType.Name =: ResgatePickListsValues.RESERVA_CLUBE_MONTREAL 
                AND Conta__c IN: contasIds
                AND Status__c =: ResgatePickListsValues.CONFIRMADO];
    }

    public List<Resgate__c> obterDadosParaIntegracaoDeCartaExpirada(List<Id> resgatesIds){
        return [SELECT Id,
                        Name,
                        Conta__c,
                        CartaDeCredito__c, 
                        Conta__r.Id_SAP__c,
                        CartaDeCredito__r.Name,
                        ValorTotalDeCreditoExpirado__c,
                        CartaDeCredito__r.Data_de_validade__c
                FROM Resgate__c
                WHERE Id IN :resgatesIds];
    }

    public List<Resgate__c> obterResgateDeAtivosExpiradosPorConta(Set<Id> contasIds){
        return [SELECT Id, Conta__c
                FROM Resgate__c
                WHERE Conta__c IN :contasIds
                 AND RecordTypeId = :ResgateTipoDeRegistro.REGISTROS_EXPIRADOS
                 AND CreatedDate = TODAY
                 AND CartaDeCredito__C = null];
    }

    public List<Resgate__c> obterDadosParaIntegracaoDeDiariasExpirada(List<Id> resgatesIds){
        return [SELECT Id,
                        Name,
                        Conta__c,
                        Conta__r.Id_SAP__c,
                        ValorTotalAtivosExpirados__c
                FROM Resgate__c
                WHERE Id IN :resgatesIds];
    }

    public List<Resgate__c> obterDadosDeComplemento(String idVindi){
        return [SELECT Name, IdVindiComplemento__c, DocEntryParcelaoComplemento__c 
                FROM Resgate__c 
                WHERE RecordTypeId =: ResgateTipoDeRegistro.RESERVA 
                    AND QuantidadeParcelasComplemento__c > 0 
                    AND IdVindiComplemento__c != null 
                    AND Status__c != :ResgatePickListsValues.CANCELADO
                    AND DocEntryParcelaoComplemento__c != null 
                    AND Conta__r.Id_Vindi__c = :idVindi];
    }
}
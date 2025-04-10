/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Contrato Pai
 * @Data: 10/11/2021
 */

public without sharing class ContratoPaiRepository extends AbstractRepository {

    public Contrato_Pai__c obterPor(Id accountId) {
        List<Contrato_Pai__c> contratosPai = [SELECT Id,
                                                Name,
                                                Conta__c,
                                                Banco__c,
                                                Forma_Pagamento__c,
                                                Status__c,
                                                Data_Ultima_Alteracao_Forma_Pagamento__c,
                                                Data_Vencimento__c,
                                                DataDoProvavelVencimento__c,
                                                Id_Assinatura_Vindi__c,
                                                Data_Inicio__c,
                                                Data_Encerramento__c,
                                                Isento_Taxa_Adesao__c,
                                                Em_Carencia_Contratual__c,
                                                Previsao_Liberacao_Carencia__c,
                                                Conta__r.Id_Vindi__c,
                                                Carencia__c
                                            FROM Contrato_Pai__c
                                            WHERE Conta__c =: accountId
                                            AND Status__c =: ContratoPaiPickListsValues.ATIVO];

        if (contratosPai.size() > 0) {
            return contratosPai[0];
        }
        return null;
    }

    public List<Contrato_Pai__c> obterPor(List<Id> accountId) {
        return [SELECT Id,
                        Name,
                        Conta__c,
                        Banco__c,
                        Forma_Pagamento__c,
                        Status__c,
                        Data_Ultima_Alteracao_Forma_Pagamento__c,
                        Data_Vencimento__c,
                        Id_Assinatura_Vindi__c,
                        Data_Inicio__c,
                        Data_Encerramento__c,
                        Isento_Taxa_Adesao__c,
                        Contador_de_casos_de_inadimplencia__c,
                        Conta__r.Id_Vindi__c
                    FROM Contrato_Pai__c
                    WHERE Conta__c IN: accountId
                    AND Status__c =: ContratoPaiPickListsValues.ATIVO];

    }

    public Contrato_Pai__c obterPorId(Id id) {
        List<Contrato_Pai__c> contratosPai = [SELECT Id,
                                                Name,
                                                Conta__c,
                                                Banco__c,
                                                Data_Ultima_Alteracao_Forma_Pagamento__c,
                                                Forma_Pagamento__c,
                                                Status__c,
                                                Data_Vencimento__c,
                                                Data_Encerramento__c,
                                                Id_Assinatura_Vindi__c,
                                                Dia_Vencimento__c,
                                                Conta__r.Email__c,
                                                Conta__r.Id_Vindi__c,
                                                Carencia__c,
                                                Em_Carencia_Contratual__c,
                                                Isento_Taxa_Adesao__c,
                                                DataDoProvavelVencimento__c
                                            FROM Contrato_Pai__c
                                            WHERE Id =: id
                                            AND Status__c =: ContratoPaiPickListsValues.ATIVO];

        if (contratosPai.size() > 0) {
            return contratosPai[0];
        }
        return null;
    }

    public Contrato_Pai__c obterPorAccountIdTodosOsStatus(Id accountId) {
        List<Contrato_Pai__c> contratosPai = [SELECT Id,
                                                Name,
                                                Conta__c,
                                                Banco__c,
                                                Forma_Pagamento__c,
                                                Status__c,
                                                Data_Ultima_Alteracao_Forma_Pagamento__c,
                                                Data_Vencimento__c,
                                                Id_Assinatura_Vindi__c,
                                                Data_Inicio__c,
                                                Data_Encerramento__c,
                                                Isento_Taxa_Adesao__c,
                                                Em_Carencia_Contratual__c,
                                                Previsao_Liberacao_Carencia__c,
                                                Conta__r.Id_Vindi__c,
                                                Carencia__c
                                            FROM Contrato_Pai__c
                                            WHERE Conta__c =: accountId];

        if (contratosPai.size() > 0) {
            return contratosPai[0];
        }
        return null;
    }

    public Contrato_Pai__c obterPorIdTodosOsStatus(Id id) {
        List<Contrato_Pai__c> contratosPai = [SELECT Id,
                                                Name,
                                                Conta__c,
                                                Banco__c,
                                                Data_Ultima_Alteracao_Forma_Pagamento__c,
                                                Forma_Pagamento__c,
                                                Status__c,
                                                Data_Vencimento__c,
                                                Data_Encerramento__c,
                                                Id_Assinatura_Vindi__c,
                                                Dia_Vencimento__c,
                                                Conta__r.Email__c,
                                                Conta__r.Id_Vindi__c,
                                                Conta__r.Name,
                                                Conta__r.Numero_do_Documento_2__c,
                                                Carencia__c,
                                                Em_Carencia_Contratual__c,
                                                Isento_Taxa_Adesao__c
                                            FROM Contrato_Pai__c
                                            WHERE Id =: id];

        if (contratosPai.size() > 0) {
            return contratosPai[0];
        }
        return null;
    }

    public List<Contrato_Pai__c> obterContratosQueExcederamLimiteDeCobranca(Integer limiteDeCobranca) {
        return [SELECT Id,
                    Name,
                    Conta__c,
                    Data_Ultima_Alteracao_Forma_Pagamento__c,
                    Forma_Pagamento__c,
                    Status__c,
                    Contador_de_casos_de_inadimplencia__c,
                    Data_Vencimento__c,
                    Data_Inicio__c,
                    Data_Encerramento__c,
                    Id_Assinatura_Vindi__c,
                    Dia_Vencimento__c,
                    Conta__r.Email__c,
                    Carencia__c,
                    Em_Carencia_Contratual__c,
                    Isento_Taxa_Adesao__c
                FROM Contrato_Pai__c
                WHERE  Contador_de_casos_de_inadimplencia__c =: limiteDeCobranca
                AND Status__c !=: ContratoPaiPickListsValues.CANCELADO];
    }

    public List<Contrato_Pai__c> obterContratoComAgendamentoDeAlteracaoDiaVencimentoParaHoje() {
        return [SELECT  Id,
                        Dia_Vencimento__c,
                        Id_Assinatura_Vindi__c,
                        Data_de_Agendamento_Dia_Vencimento__c,
                        Conta__c,
                        Data_Ultima_Alteracao_Forma_Pagamento__c,
                        DataDoProvavelVencimento__c
    FROM Contrato_Pai__c
    WHERE  Data_de_Agendamento_Dia_Vencimento__c = TODAY];
    
    }
}
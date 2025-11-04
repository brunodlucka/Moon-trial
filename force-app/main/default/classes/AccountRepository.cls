/**
 * @Author: Bruno Pereira
 * @Descrição: Repositorio do objeto Account
 * @Data: 13/09/2021
 */

public class AccountRepository extends AbstractRepository {

    public Account obterPorId(String accountId) {
        List<Account> contas = [SELECT Id,
                                Id_Vindi__c,
                                Cliente_Inserido_no_SAP__c,
                                Name,
                                Email__c,
                                Codigo_IBGE__c,
                                Data_Ulitma_Analise_Credito__c,
                                Limite_Credito_Disponivel__c,
                                Limite_de_Credito__c,
                                Limite_de_Credito_Utilizado__c,
                                Numero_do_Documento_1__c,
                                Data_de_Nascimento__c,
                                Numero_do_Documento_2__c,
                                Tipo_do_Documento__c,
                                Description,
                                BillingStreet,
                                BillingPostalCode,
                                BillingCity,
                                BillingState,
                                BillingCountry,
                                Bairro__c,
                                Complemento__c,
                                Numero_Local__c,
                                Phone,
                                IdFixo__c,
                                Celular__c,
                                IdCelular__c,
                                CreatedDate,
                                LastModifiedDate,
                                Type,
                                Extensao__c,
                                Id_Assinatura_Vindi__c,
                                Validade_da_Analise_de_Credito__c,
                                Retorno_Serasa__c,
                                Id_SAP__c,
                                Id_SAP_txt__c,
                                Data_de_Ativacao__c,
                                Informacoes_complemt_desatualizadas__c,
                                Marcacao_De_Reserva_Em_Processamento__c,
                                IDSAPFornecedorTxt__c,
                                IDSAPFornecedor__c
        FROM Account
        WHERE Id =: accountId];

        if(contas.size() > 0)
            return contas[0];
        return null;
    }

    public List<Account> obterPorIds(List<Id> accountIds) {
        List<Account> contas = [SELECT Id,
                                id_Vindi__c,
                                Name,
                                Email__c,
                                Codigo_IBGE__c,
                                Data_Ulitma_Analise_Credito__c,
                                Limite_Credito_Disponivel__c,
                                Limite_de_Credito_Utilizado__c,
                                Numero_do_Documento_1__c,
                                Data_de_Nascimento__c,
                                Numero_do_Documento_2__c,
                                Tipo_do_Documento__c,
                                Description,
                                BillingStreet,
                                BillingPostalCode,
                                BillingCity,
                                BillingState,
                                BillingCountry,
                                Cliente_Inserido_no_SAP__c,
                                Bairro__c,
                                Numero_Local__c,
                                Phone,
                                IdFixo__c,
                                Celular__c,
                                IdCelular__c,
                                CreatedDate,
                                LastModifiedDate,
                                Type,
                                Complemento__c,
                                Extensao__c,
                                Id_Assinatura_Vindi__c,
                                Id_SAP__c,
                                Id_SAP_txt__c,
                                Validade_da_Analise_de_Credito__c,
                                Retorno_Serasa__c,
                                Limite_de_Credito__c,
                                Informacoes_complemt_desatualizadas__c,
                                Data_de_Ativacao__c,
                                Marcacao_De_Reserva_Em_Processamento__c,
                                IDSAPFornecedorTxt__c,
                                IDSAPFornecedor__c,
                                (SELECT Id, RecordType.DeveloperName, firstName FROM Contacts WHERE Principal__c = true)

        FROM Account
        WHERE Id IN : accountIds];

        if(contas.size() > 0)
            return contas;
        return null;
    }

    public Account obterPeloCPF(String cpf) {
        List<Account> contas = [SELECT Id,
                                id_Vindi__c,
                                Name,
                                Email__c,
                                Codigo_IBGE__c,
                                Numero_do_Documento_1__c,
                                Data_de_Nascimento__c,
                                Numero_do_Documento_2__c,
                                Tipo_do_Documento__c,
                                Description,
                                BillingStreet,
                                BillingPostalCode,
                                BillingCity,
                                BillingState,
                                BillingCountry,
                                Bairro__c,
                                Complemento__c,
                                Numero_Local__c,
                                Phone,
                                IdFixo__c,
                                Celular__c,
                                IdCelular__c,
                                Type,
                                Extensao__c,
                                Id_SAP__c,
                                Id_SAP_txt__c,
                                Id_Assinatura_Vindi__c
        FROM Account
        WHERE Numero_do_Documento_1__c =: cpf];

        if(contas.size() > 0)
            return contas[0];
        return null;
    }

    public Account obterPeloEmail(String email) {
        List<Account> contas = [SELECT Id,
                                id_Vindi__c,
                                Name,
                                Email__c,
                                Codigo_IBGE__c,
                                Data_Ulitma_Analise_Credito__c,
                                Limite_Credito_Disponivel__c,
                                Numero_do_Documento_1__c,
                                Data_de_Nascimento__c,
                                Numero_do_Documento_2__c,
                                Tipo_do_Documento__c,
                                Description,
                                BillingStreet,
                                BillingPostalCode,
                                BillingCity,
                                BillingState,
                                BillingCountry,
                                Bairro__c,
                                Numero_Local__c,
                                Phone,
                                Celular__c,
                                IdCelular__c,
                                Type,
                                Extensao__c,
                                Id_Assinatura_Vindi__c
        FROM Account
        WHERE Email__c =: email];

        if(contas.size() > 0)
            return contas[0];
        return null;
    }

    public Account obterPorIdVindi(String idVindi) {
        List<Account> contas = [SELECT Id,
                                Id_Vindi__c,
                                Name,
                                Email__c,
                                Codigo_IBGE__c,
                                Numero_do_Documento_1__c,
                                Data_de_Nascimento__c,
                                Numero_do_Documento_2__c,
                                Tipo_do_Documento__c,
                                Description,
                                BillingStreet,
                                BillingPostalCode,
                                BillingCity,
                                BillingState,
                                BillingCountry,
                                Bairro__c,
                                Numero_Local__c,
                                Phone,
                                IdFixo__c,
                                Celular__c,
                                IdCelular__c,
                                CreatedDate,
                                LastModifiedDate,
                                Type,
                                Extensao__c,
                                Id_Assinatura_Vindi__c,
                                (SELECT Id FROM Contacts WHERE Principal__c = true LIMIT 1)
        FROM Account
        WHERE Id_Vindi__c =: idVindi];

        if(contas.size() > 0)
            return contas[0];
        return null;
    }

    public List<Account> obterContasParaReprocessamentoDeCancelamentoInvoluntario() {
        return [
            SELECT Id
            FROM Account
            WHERE Cancelamento_Involuntario_Retry__c = true
        ];
    }
}
/**
 * Controller API REST para ganhar oportunidade de adesão/reativação. 
 * Autor: Leonardo Barão
 * Data: 09/04/2024
 */
@RestResource(urlMapping='/v1/ganhar-oportunidade/*')
global without sharing class GanharOportunidadeController {
 
    @HttpPost
    global static void ganharOportunidade() {

        String reqURI = RestContext.request.requestURI;
        String infosURL = reqURI.substring(reqURI.lastIndexOf('/') + 1); 
        String oportunidadeId = infosURL.substringBefore('-');
        String startAt = infosURL.substringAfter('-');
        Savepoint sp = Database.setSavepoint();

        if (String.isNotEmpty(oportunidadeId)) {
            try {
                Opportunity opRetornada = new OpportunityRepository().obterPorId(oportunidadeId);

                atualizarConta(opRetornada.AccountId);
                atualizarOportunidade(opRetornada.Id, startAt);
                atualizarCotacao(opRetornada.SBQQ__PrimaryQuote__c);
                
                String body = String.format('A oportunidade {0} de {1} foi ganha com sucesso.', new List<String> { opRetornada.Name, opRetornada.Tipo_da_Oportunidade__c });
                RestContext.response.responseBody = Blob.valueOf(body);
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);    
            } catch (Exception ex) {
                System.debug('Exception GanharOportunidadeController >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
                Database.rollback(sp);
                RestContext.response.responseBody = Blob.valueOf('Message: ' + ex.getMessage() + ' -> Stack: ' + ex.getStackTraceString());
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);    
            }
        } else {
            RestContext.response.responseBody = Blob.valueOf('Não foi possível obter o parâmetro do ID da oportunidade na URL.');
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);
        }
    }

    private static void atualizarConta(Id contaId) {
        Account conta = new Account(
            Id = contaId,
            Type = AccountPickListsValues.CLIENTE,
            Data_de_Ativacao__c = Date.today()
        );
        update conta;
    }

    private static void atualizarOportunidade(Id oportunidadeId, String startAt) {
        Opportunity op = new Opportunity(
            Id = oportunidadeId,
            CloseDate = Date.today(),
            StageName = OpportunityPickListsValues.FECHADOGANHO,
            SBQQ__Contracted__c = true,
            Data_de_Vencimento__c = startAt
        );
        update op;
    }

    private static void atualizarCotacao(Id cotacaoId) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c(
            Id = cotacaoId,
            SBQQ__StartDate__c = Date.today()
        );
        update cotacao;
    }

    public class Periodo {
        public Integer cycle { get; set; }
        public String start_at { get; set; }
    }
}
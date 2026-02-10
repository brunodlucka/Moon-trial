/**
 * Scheduler utilizada para retentativa de envio da oportunidade para a Vindi, quando o limite de requisições foi atingido.
 * Ao atualizar a Oportunidade para o Stage = Validação de Dados Bancários a classe EnviarOppValidacaoBancariaUseCase será acionada.
 * Máximo de tentativas: 5
 * Data: 10/02/2026
 * Classe de testes: RetryValidacaoBancariaPendenteTest
 */

public without sharing class RetryValidacaoBancariaPendenteScheduler implements Schedulable {

    Id oportunidadeId;
    Integer delayMinutos;

    public RetryValidacaoBancariaPendenteScheduler(Id oportunidadeId, Integer delayMinutos) {
        this.oportunidadeId = oportunidadeId;
        this.delayMinutos = delayMinutos;
    }

    public void execute(SchedulableContext sc) {

        OpportunityRepository oportunidadeRepo = new OpportunityRepository();

        //Aqui eu optei por realizar a consulta, por mais que só utilizamos o Id da Oppt, para garantir que ela continua no Stage Pendente (evitar problema por ação manual após o agendamento).
        List<Opportunity> oportunidade = oportunidadeRepo.obterOportunidadeParaRetryValidacaoBancaria(this.oportunidadeId);

        if(oportunidade.size() > 0){

            Opportunity oportunidadeParaAtualizar = new Opportunity();
            oportunidadeParaAtualizar.Id = oportunidade[0].Id;
            oportunidadeParaAtualizar.ReenviarParaValidacaoBancaria__c = false;
            oportunidadeParaAtualizar.Bypass_Validacao__c = true;
            oportunidadeParaAtualizar.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;

            oportunidadeRepo.atualizar(oportunidadeParaAtualizar);
        }

    }

    public static void scheduleRetry(Id oportunidadeId, Integer delayMinutos) {
        Datetime dt = System.now().addMinutes(delayMinutos);

        String cron = String.format('{0} {1} {2} {3} {4} ? {5}',
            new List<String>{
                String.valueOf(dt.second()),
                String.valueOf(dt.minute()),
                String.valueOf(dt.hour()),
                String.valueOf(dt.day()),
                String.valueOf(dt.month()),
                String.valueOf(dt.year())
            });

        String jobName = 'Retry_' + oportunidadeId + '_' + dt.getTime();
        System.schedule(jobName, cron, new RetryValidacaoBancariaPendenteScheduler(oportunidadeId, delayMinutos));
    }
}
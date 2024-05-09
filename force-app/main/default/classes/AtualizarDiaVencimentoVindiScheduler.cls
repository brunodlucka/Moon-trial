public class AtualizarDiaVencimentoVindiScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    Log log;
    ContratoPaiRepository contratoPaiRepository;
    
    public AtualizarDiaVencimentoVindiScheduler() {
        this.log = new Log();
        this.contratoPaiRepository = new ContratoPaiRepository();
    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 20); // não alterar o BatchSize
      }
    
      public List<Contrato_Pai__c> start(Database.BatchableContext bc) {
        return contratoPaiRepository.obterContratoComAgendamentoDeAlteracaoDiaVencimentoParaHoje();
      }

      public void execute(
        Database.BatchableContext bc,
        List<Contrato_Pai__c> contratosPai
      ) {
        Contrato_Pai__c contratoPai;
        
        try {

        contratoPai = contratosPai.get(0);

        if(contratoPai?.Id_Assinatura_Vindi__c == null) {
          throw new GenericException('Id Assinatura Vindi não encontrado');
        }

        System.enqueueJob(new AtualizarDiaVencimentoVindiUseCase.AtualizarVencimento(contratoPai));

        } catch (Exception ex) {
          Log logExcecao = new Log();
          logExcecao.excecaoSemSalvar(ex);
          logExcecao.setContaId(contratoPai?.Conta__c);
          logExcecao.salvar();
        }
      }
      
      public void finish(Database.BatchableContext bc) {
        System.debug('Finalizou batch de criar Parcelas no SAP.');
      }
}
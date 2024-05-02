/**
 * @Author: David Ferreira
 * @Descrição: Trigger de Disparo do Contrato Pai
 * @Data: 03/12/2021
 */
public class AtualizarDiaVencimentoVindiUseCase {

    public Map<Id, Contrato_Pai__c> oldRecordMap;
    public List<Contrato_Pai__c> newRecordList;

    public AtualizarDiaVencimentoVindiUseCase(List<Contrato_Pai__c> newRecordList,Map<Id, Contrato_Pai__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
    }

    public void executar() {
        for(Contrato_Pai__c ConPai : newRecordList){
            if(alterouDiaVencimento(oldRecordMap.get(ConPai.Id), ConPai)){
                System.enqueueJob(new AtualizarVencimento(conPai));
           }
       }
    }

    public class AtualizarVencimento implements Queueable, Database.AllowsCallouts {
        ContratoPaiRepository contratoPaiRepo;
        Contrato_Pai__c contratoPai;
        AssinaturaVindiCallout assinaturaVindiCallout;
        PeriodoVindiCallout periodoVindiCallout;

        public AtualizarVencimento(Contrato_Pai__c contratoPai) {
            this.contratoPaiRepo = new ContratoPaiRepository();
            this.contratoPai = contratoPai;
            this.assinaturaVindiCallout = new AssinaturaVindiCallout();
            this.periodoVindiCallout = new PeriodoVindiCallout();
        }

        public void execute(QueueableContext context) {
            try{
                contratoPai = contratoPaiRepo.obterPorId(contratoPai.Id);

                List<PeriodoVindiCallout.Period> periods =  this.periodoVindiCallout.ListarPeriodosPeloIdAssinatura(contratoPai.Id_Assinatura_Vindi__c);

                if(periods.size() == 0 ) return;
    
                PeriodoVindiCallout.Period last = periods.get(0);

                PeriodoVindiCallout.UpdatePeriodCommand updateCommand = calcularDataPeriodo(contratoPai, last);

                if(updateCommand != null ){

                    PeriodoVindiCallout.Period subResponse = periodoVindiCallout.AtualisarPeriodo(last.id, updateCommand);
                    System.debug('SUB->' + subResponse);
                    if(subResponse != null){
                        contratoPai.Ultima_Atualizacao_Dia_Vencimento__c = Date.today();
                        contratoPaiRepo.atualizar(contratoPai);
                    }
                }

                AssinaturaVindiCallout.salvarLogs(null);
            }
            catch(Exception e){
                new Log().excecao(e);
            }
        }

        private PeriodoVindiCallout.UpdatePeriodCommand calcularDataPeriodo(Contrato_Pai__c contratoPai, PeriodoVindiCallout.Period period){
            
            PeriodoVindiCallout.UpdatePeriodCommand command = period.CreateUpdateCommand();
            Integer diaVencimento = Integer.valueOf(contratoPai.Dia_Vencimento__c);

            Date endAt = Date.newInstance(period.end_at.year(), period.end_at.month(), diaVencimento);
        
            if(endAt < period.end_at) {
                endAt = endAt.addMonths(1);
            }

            // atualizar data para n dias antes da cobrança

            endAt = endAt.addDays(-1);

            command.ChangeEndAt(endAt);


            return command;

        }

    }

    public Boolean alterouDiaVencimento(Contrato_Pai__c oldConPai, Contrato_Pai__c newConPai){
        return oldConPai.Dia_Vencimento__c != newConPai.Dia_Vencimento__c;
    }
}
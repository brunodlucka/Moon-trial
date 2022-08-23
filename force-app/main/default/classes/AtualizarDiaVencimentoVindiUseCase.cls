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

        public AtualizarVencimento(Contrato_Pai__c contratoPai) {
            this.contratoPaiRepo = new ContratoPaiRepository();
            this.contratoPai = contratoPai;
            this.assinaturaVindiCallout = new AssinaturaVindiCallout();
        }

        public void execute(QueueableContext context) {
            try{
                contratoPai = contratoPaiRepo.obterPorId(contratoPai.Id);
                AssinaturaVindiCallout.SubscriptionUpdateDueDay subDueDay = montarSubscriptionUpdateDueDay(contratoPai);
                AssinaturaVindiCallout.SubscriptionResponse subResponse = assinaturaVindiCallout.atualizarDataVencimento(subDueDay, contratoPai.Id_Assinatura_Vindi__c);
                System.debug('SUB->' + subResponse);
                if(subResponse?.subscription != null){
                    contratoPai.Ultima_Atualizacao_Dia_Vencimento__c = Date.today();
                    contratoPaiRepo.atualizar(contratoPai);
                }
                AssinaturaVindiCallout.salvarLogs(null);
            }
            catch(Exception e){
                new Log().excecao(e);
            }
        }

        private assinaturaVindiCallout.SubscriptionUpdateDueDay montarSubscriptionUpdateDueDay(Contrato_Pai__c contratoPai){

            AssinaturaVindiCallout.SubscriptionUpdateDueDay subDueDay = new AssinaturaVindiCallout.SubscriptionUpdateDueDay();
            subDueDay.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(contratoPai.Banco__c);
            subDueDay.billing_trigger_type = 'day_of_month';
            subDueDay.billing_trigger_day = contratoPai.Dia_Vencimento__c;

            return subDueDay;

        }

    }

    public Boolean alterouDiaVencimento(Contrato_Pai__c oldConPai, Contrato_Pai__c newConPai){
        return oldConPai.Dia_Vencimento__c != newConPai.Dia_Vencimento__c;
    }
}
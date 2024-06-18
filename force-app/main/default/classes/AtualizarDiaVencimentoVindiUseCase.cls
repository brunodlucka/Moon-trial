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
        PeriodoVindiCallout periodoVindiCallout;
        Log log;

        public AtualizarVencimento(Contrato_Pai__c contratoPai) {
            this.contratoPaiRepo = new ContratoPaiRepository();
            this.contratoPai = contratoPai;
            this.log = new Log();
            this.periodoVindiCallout = new PeriodoVindiCallout(log);
        }

        public void execute(QueueableContext context) {
            try{
                contratoPai = contratoPaiRepo.obterPorId(contratoPai.Id);

                List<PeriodoVindiCallout.Period> periods =  this.periodoVindiCallout.listarPeriodosPeloIdAssinatura(contratoPai.Id_Assinatura_Vindi__c);

                if(periods.size() == 0 ) return;
    
                PeriodoVindiCallout.Period last = periods.get(0);

                PeriodoVindiCallout.UpdatePeriodCommand updateCommand = calcularDataPeriodo(contratoPai, last);

                
                if(checarAgendamentoAlteracao(last,updateCommand, contratoPai)) {
                    
                    Date dataAgendamento = Date.newInstance(CustomDate.today().year(), CustomDate.today().month(), last.billing_at.dayGmt());
                    
                    if(dataAgendamento <= CustomDate.today()) {
                        dataAgendamento = dataAgendamento.addMonths(1);
                    }

                    contratoPai.Data_de_Agendamento_Dia_Vencimento__c = dataAgendamento;
                    contratoPaiRepo.atualizar(contratoPai);
                }
                else {
                    if(updateCommand != null ){

                        PeriodoVindiCallout.Period subResponse = periodoVindiCallout.atualizarPeriodo(last.id, updateCommand);
                        System.debug('SUB->' + subResponse);

                        if(subResponse != null){
                            contratoPai.Ultima_Atualizacao_Dia_Vencimento__c = CustomDate.today();
                            contratoPaiRepo.atualizar(contratoPai);
                        }
                    }
                }

            }
            catch(Exception ex){
                this.log.excecaoSemSalvar(ex);
            }
            finally {
                Id accountId = contratoPai.Conta__c;
                this.log.setcontaId(accountid);
                this.log.salvar();
            }
        }

        private Boolean checarAgendamentoAlteracao(PeriodoVindiCallout.Period period, PeriodoVindiCallout.UpdatePeriodCommand command, Contrato_Pai__c contratoPai) {
            
            /**
             * Acrescenta mês caso a data provável para verificação. Tem que ser no próximo mês
             */
            Date diaProvavelVencimento = contratoPai.DataDoProvavelVencimento__c.month() == CustomDate.today().month() 
                                        ? contratoPai.DataDoProvavelVencimento__c.addMonths(1)
                                        : contratoPai.DataDoProvavelVencimento__c;
            Datetime novaDataFimPeriodo = (Datetime)JSON.deserialize(command.end_at, Datetime.class);

            Integer diaVencimento = Integer.valueOf(contratoPai.Dia_Vencimento__c);
            
            Date today = CustomDate.today();

            /**
             * Se no mês atual não foi faturado, mas a mudança permite antecipar a criação do novo período para a próxima cobrança
             * já no mês atual.
             **/            
            if(!period.wasBilledInTheCurrentMonth() && period.isCurrent()
                && novaDataFimPeriodo > today
                && novaDataFimPeriodo.addDays(1).date() < contratoPai.DataDoProvavelVencimento__c 
                && contratoPai.DataDoProvavelVencimento__c.month() == today.month()) {
                    return false;
                }

            if(novaDataFimPeriodo <= today) return true;
            
            Boolean vaiAgendar =  period.isCurrent() 
            && period.billing_at.month() != today.month() 
            && (diaVencimento < period.billing_at.day() || diaProvavelVencimento.month() > today.month());

            return vaiAgendar;
        }


        private PeriodoVindiCallout.UpdatePeriodCommand calcularDataPeriodo(Contrato_Pai__c contratoPai, PeriodoVindiCallout.Period period){
            
            PeriodoVindiCallout.UpdatePeriodCommand command = period.createUpdateCommand();
            Integer diaVencimento = Integer.valueOf(contratoPai.Dia_Vencimento__c);

            Datetime endAt = Datetime.newInstance(period.end_at.year(), period.end_at.month(), diaVencimento);
        
            if(endAt < period.end_at && CustomDate.today().month() == endAt.month() && period.wasBilledInTheCurrentMonth()) {

                endAt = endAt.addMonths(1);
            }

            /**
             * Acrescenta mês caso a data provável para verificação. Tem que ser no próximo mês
             */
            Date diaProvavelVencimento = contratoPai.DataDoProvavelVencimento__c.month() == CustomDate.today().month() 
                                        ? contratoPai.DataDoProvavelVencimento__c.addMonths(1)
                                        : contratoPai.DataDoProvavelVencimento__c;

            if(period.isCurrent() && diaProvavelVencimento < endAt.date()) {

                endAt = endAt.addMonths(-1);

            }

            endAt = endAt.addDays(-1);

            command.changeEndAt(endAt);

            return command;

        }

    }

    public Boolean alterouDiaVencimento(Contrato_Pai__c oldConPai, Contrato_Pai__c newConPai){
        return oldConPai.Dia_Vencimento__c != newConPai.Dia_Vencimento__c;
    }
}
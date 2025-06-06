public class DefinirMensagensDePoliticaDeCancelamento {
    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaQuartosFiltrada;
    private Datetime dataDeCheckIn;
    
    public DefinirMensagensDePoliticaDeCancelamento(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaQuartosFiltrada, Datetime dataDeCheckIn) {
        this.estadiaQuartosFiltrada = estadiaQuartosFiltrada;
        this.dataDeCheckIn = dataDeCheckIn;
    }
    
    public void iniciar() {
       for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto estadiaEmQuarto : this.estadiaQuartosFiltrada) {
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan plan : estadiaEmQuarto.obterRatePlans()) {
                
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties penalty : plan.obterPoliticasDeCancelamento()) {
                    if(penalty.isNonRefundable()) {
                        
                        String nonRefundableLabel = System.Label.LABS_SF_CancelPenalties_NonRefundable;
                        penalty.obterPenaltyDescription().setDescription(nonRefundableLabel);
                        
                        continue;
                    }
                    if(!penalty.isNonRefundable() &&  penalty.obterDeadline().obterAbsoluteDeadline() != null) {
                        
                        Date refundableDate = penalty.obterDeadline().obterAbsoluteDeadline();                    
                        String refundableDateFormated = refundableDate.addDays(-1).format();
                        List<Object> parameter = new List<Object>{refundableDateFormated};

                        String refundableAbsoluteDeadlineLabel = System.Label.LABS_SF_Cancel_Penalties_Refundable_Absolute_Deadline;
                        String refundableLabelFormatted = String.format(refundableAbsoluteDeadlineLabel,parameter);
                        
                        penalty.obterPenaltyDescription().setDescription(refundableLabelFormatted);                             
                        
                        continue;
                    }
                    if(!penalty.isNonRefundable() && penalty.obterDeadline().obterAbsoluteDeadline() == null && penalty.obterDeadline().obterOffsetUnitMultiplier() != 0 ) {
                        
                        Date refundableDate = Date.valueOf(dataDeCheckIn);
                        refundableDate = refundableDate.addDays(-penalty.obterDeadline().obterOffsetUnitMultiplier());

                        if(refundableDate <= Date.today()){
                            String nonRefundableLabel = System.Label.LABS_SF_CancelPenalties_NonRefundable;
                            penalty.obterPenaltyDescription().setDescription(nonRefundableLabel);
                            
                            penalty.setNonRefundable(true);

                            continue;
                        }

                        String refundableDateFormated = refundableDate.addDays(-1).format();
                        List<Object> parameter = new List<Object>{refundableDateFormated};

                        String refundableOffseUnitMultiplierLabel = System.Label.LABS_SF_Cancel_Penalties_Refundable_Offset_Unit_Multiplier; 
                        String refundableLabelFormatted = String.format(refundableOffseUnitMultiplierLabel,parameter);
                        
                        
                        penalty.obterPenaltyDescription().setDescription(refundableLabelFormatted);
                        continue;
                    }
                    if(!penalty.isNonRefundable() && penalty.obterDeadline().obterAbsoluteDeadline() == null && penalty.obterDeadline().obterOffsetUnitMultiplier() == 0 ) {
                        
                        Date refundableDate = Date.valueOf(dataDeCheckIn);
                        refundableDate = refundableDate.addDays(-1);

                        if(refundableDate <= Date.today()){
                            String nonRefundableLabel = System.Label.LABS_SF_CancelPenalties_NonRefundable;
                            penalty.obterPenaltyDescription().setDescription(nonRefundableLabel);
                            
                            penalty.setNonRefundable(true);

                            continue;
                        }

                        String refundableDateFormated = refundableDate.addDays(-1).format();
                        List<Object> parameter = new List<Object>{refundableDateFormated};
                        

                        String refundableLabel = System.Label.LABS_SF_Cancel_Penalties_Refundable;
                        String refundableLabelFormatted = String.format(refundableLabel,parameter);
                        
                        penalty.obterPenaltyDescription().setDescription(refundableLabelFormatted);
                        
                        continue;
                    }
                }
            }
        } 
    }     
}
@isTest
public class DefinirMensagemDeCancelamentoTest {

    @isTest
    public static void validarDefinicaoMensagemNaoReembolsavel(){
        
        Datetime dataDeCheckIn;
        dataDeCheckIn = Datetime.newInstance(2022,10,10,10,10,10); 
        OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
        }
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto =new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
        new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();
        
        test.startTest();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
                if(cancelPenalty.isNonRefundable())
                {
                    System.assertEquals(cancelPenalty.obterDescription(), System.Label.LABS_SF_CancelPenalties_NonRefundable,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_CancelPenalties_NonRefundable);
                }
            }           
        }
        test.stopTest();
    }

    @isTest
    public static void deveDefinirMensagemReembolsavelComBaseNoAbsoluteDeadline(){
        Datetime dataDeCheckIn;
        List<Object> params = new List<Object>();
        OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
            for (OmnibeesData.CancelPenalty  cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
                cancelPenalty.setNonRefundable(false);
                cancelPenalty.obterDeadline().setAbsoluteDeadline(Date.newInstance(2022,12,12));
                params.add(cancelPenalty.obterDeadline().obterAbsoluteDeadline().addDays(-1).format());      
            }   
        }
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto =new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
        new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();

        String label = System.Label.LABS_SF_Cancel_Penalties_Refundable_Absolute_Deadline;
        label = String.format(label,params);

        test.startTest();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
                if(!cancelPenalty.isNonRefundable() && cancelPenalty.obterDeadline().obterAbsoluteDeadline() != null) {
                    System.assertEquals(cancelPenalty.obterDescription(), label,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_Cancel_Penalties_Refundable_Absolute_Deadline);
                }
            }           
        }
        test.stopTest();
    }

    @isTest
    public static void deveDefinirMensagemNaoReembolsavelComBaseNoOffsetUnitMultiplier(){
        Datetime dataDeCheckIn;
        dataDeCheckIn = Datetime.newInstance(2022,10,10,10,10,10);
        String refundableDate;
        List<Object> params = new List<Object>();
        OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
            for (OmnibeesData.CancelPenalty  cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
                cancelPenalty.setNonRefundable(false);
                cancelPenalty.obterDeadline().setOffsetUnitMultiplier(1);
                cancelPenalty.obterDeadline().setAbsoluteDeadline(null);
                refundableDate = Date.valueOf(dataDeCheckIn.addDays(-cancelPenalty.obterDeadline().obterOffsetUnitMultiplier())).format();
                params.add(refundableDate);
            }   
        }

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto =new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
        new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();

        String label = System.Label.LABS_SF_CancelPenalties_NonRefundable;
        label = String.format(label,params);

        test.startTest();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
                if(!cancelPenalty.isNonRefundable() && cancelPenalty.obterDeadline().obterAbsoluteDeadline() == null && cancelPenalty.obterDeadline().obterOffsetUnitMultiplier() != 0 ) 
                {
                    System.assertEquals(cancelPenalty.obterDescription(), label,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_CancelPenalties_NonRefundable);
                }
            }
        }
        test.stopTest();
    }

    @isTest
    public static void deveDefinirMensagemReembolsavel()
    {
            Datetime dataDeCheckIn;
            dataDeCheckIn = Datetime.newInstance(2022,10,10,10,10,10); 
            String refundableDate;
            List<Object> params = new List<Object>();
            OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
            for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
                ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
                for (OmnibeesData.CancelPenalty  cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
                    cancelPenalty.setNonRefundable(false);
                    cancelPenalty.obterDeadline().setAbsoluteDeadLine(null);
                    cancelPenalty.obterDeadline().setOffsetUnitMultiplier(0);
                    refundableDate = Date.valueOf(dataDeCheckIn.addDays(-1)).format();
                    params.add(refundableDate);
                }   
            }
    
            List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
            new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();
    
            String label = System.Label.LABS_SF_Cancel_Penalties_Refundable;
            label = String.format(label,params);
    
            test.startTest();
            for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
                for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
                    if(!cancelPenalty.isNonRefundable() && cancelPenalty.obterDeadline().obterAbsoluteDeadline() == null && cancelPenalty.obterDeadline().obterOffsetUnitMultiplier() == 0 ) 
                    {
                        System.assertEquals(cancelPenalty.obterDescription(), label,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_Cancel_Penalties_Refundable);
                    }
                }           
            }
            test.stopTest();
}

@isTest
public static void deveDefinirMensagemReembolsavelComBaseNoOffsetUnitMultiplier(){
    Datetime dataDeCheckIn;
    dataDeCheckIn = Datetime.now().addDays(5);
    String refundableDate;
    List<Object> params = new List<Object>();
    OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
    for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
        ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
        for (OmnibeesData.CancelPenalty  cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
            cancelPenalty.setNonRefundable(false);
            cancelPenalty.obterDeadline().setOffsetUnitMultiplier(1);
            cancelPenalty.obterDeadline().setAbsoluteDeadline(null);
            refundableDate = Date.valueOf(dataDeCheckIn.addDays(-cancelPenalty.obterDeadline().obterOffsetUnitMultiplier())).addDays(-1).format();
            params.add(refundableDate);
        }   
    }

    List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto =new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
    new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();

    String label = System.Label.LABS_SF_Cancel_Penalties_Refundable_Offset_Unit_Multiplier;
    label = String.format(label,params);

    test.startTest();
    for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
        for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
            if(!cancelPenalty.isNonRefundable() && cancelPenalty.obterDeadline().obterAbsoluteDeadline() == null && cancelPenalty.obterDeadline().obterOffsetUnitMultiplier() != 0 ) 
            {
                System.assertEquals(cancelPenalty.obterDescription(), label,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_Cancel_Penalties_Refundable_Offset_Unit_Multiplier);
            }
        }
    }
    test.stopTest();
}

@isTest
public static void deveDefinirMensagemReembolsavelComOffSetUnitMultiplier()
{
        Datetime dataDeCheckIn;
        dataDeCheckIn = Datetime.now().addDays(5); 
        String refundableDate;
        List<Object> params = new List<Object>();
        OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
            for (OmnibeesData.CancelPenalty  cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
                cancelPenalty.setNonRefundable(false);
                cancelPenalty.obterDeadline().setAbsoluteDeadLine(null);
                cancelPenalty.obterDeadline().setOffsetUnitMultiplier(0);
                refundableDate = Date.valueOf(dataDeCheckIn.addDays(-1)).addDays(-1).format();
                params.add(refundableDate);            
            }   
        }

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> listaDeEstadiaEmQuarto = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{roomStay};
        new DefinirMensagensDePoliticaDeCancelamento(listaDeEstadiaEmQuarto,dataDeCheckIn).iniciar();

        String label = System.Label.LABS_SF_Cancel_Penalties_Refundable;
        label = String.format(label,params);

        test.startTest();
        for (OmnibeesData.RatePlan ratePlan : roomStay.obterRatePlans()) {
            for(OmnibeesData.CancelPenalty cancelPenalty: ratePlan.obterPoliticasDeCancelamento()){
                if(!cancelPenalty.isNonRefundable() && cancelPenalty.obterDeadline().obterAbsoluteDeadline() == null && cancelPenalty.obterDeadline().obterOffsetUnitMultiplier() == 0 ) 
                {
                    System.assertEquals(cancelPenalty.obterDescription(), label,'A descrição devia ter sido alterada para '+System.Label.LABS_SF_Cancel_Penalties_Refundable);
                }
            }           
        }
        test.stopTest();
}

}
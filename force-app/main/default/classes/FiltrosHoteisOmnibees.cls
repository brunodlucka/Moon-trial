/*
Author: Bruno Pereira
Date: 12/08/2022
Description: Classe de filtros Fixos no retorno da GetHotelAvail
*/

public class FiltrosHoteisOmnibees {
    public final Integer CODIGO_SEM_REFEICOES = 0;
    Map<String,Administracao_Hotelaria__c> paisesEmMapa;

    public FiltrosHoteisOmnibees(){   }

    public FiltrosHoteisOmnibees(Map<String,Administracao_Hotelaria__c> paisesEmMapa) {
        this.paisesEmMapa = paisesEmMapa;
    }

    public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> aplicar(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        if(!(estadiaEmQuartos instanceof List<OmnibeesData.RoomStay>))//impede execução desse fluxo em cenários de testes que criem stubs
            return estadiaEmQuartos;

        System.debug('Entrada Inicial: ' + JSON.serialize(estadiaEmQuartos));
        System.debug('Entrada Inicial tamanho: ' + estadiaEmQuartos.size());
    
        // validar com os funcionais
        // estadiaEmQuartos = filtrarHoteisPorFormaPagamentoVoucher(estadiaEmQuartos);
        // estadiaEmQuartos = filtrarTarifasPorMoedas(estadiaEmQuartos);
        // estadiaEmQuartos = filtrarQuartosPorMoedas(estadiaEmQuartos);
        // estadiaEmQuartos = filtrarTarifasQuePossuemRegimeAlimenticio(estadiaEmQuartos);
        // estadiaEmQuartos = filtrarTarifasPorMoedaLocal(estadiaEmQuartos);
        estadiaEmQuartos= filtrarQuartosPorMoedaLocal(estadiaEmQuartos);
        estadiaEmQuartos = filtrarTarifasQueAceitamVoucher(estadiaEmQuartos);
        estadiaEmQuartos = filtrarQuartosSemTarifas(estadiaEmQuartos);
        System.debug('Saida Final: ' + JSON.serialize(estadiaEmQuartos));
        System.debug('Saida Final tamanho: ' + estadiaEmQuartos.size());
        return estadiaEmQuartos;
    }

    private void filtrarQuartosDuplicados(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto hotel : estadiaEmQuartos) {
            OmnibeesData.RoomStay hotelInstance = ((OmnibeesData.RoomStay)hotel);
            List<OmnibeesData.RoomRate> quartos = hotelInstance.obterRoomRatesComMenorTarifa(); 
            hotelInstance.setRoomRates(quartos);
        }
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarHoteisPorFormaPagamentoVoucher(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos){
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto estadiaEmQuarto : estadiaEmQuartos){
            if(estadiaEmQuarto.aceitaVoucher()){
                estadiaDeQuartosFiltradas.add(estadiaEmQuarto);
            }
        }
        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarQuartosPorMoedas(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto hotel : estadiaEmQuartos) {
            List<OmnibeesData.RoomRate> quartos = new List<OmnibeesData.RoomRate>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate quarto : hotel.obterRoomRates()) {
                if(quarto.aceitaPagamentoEmDolar() || quarto.aceitaPagamentoEmEuro() || quarto.aceitaPagamentoEmReal()) {
                    quartos.add((OmnibeesData.RoomRate)quarto);
                }
            }

            if(!quartos.isEmpty()) {
                ((OmnibeesData.RoomStay)hotel).setRoomRates(quartos);
                estadiaDeQuartosFiltradas.add(hotel);
            }
        }
        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarTarifasPorMoedas(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto hotel : estadiaEmQuartos) {
            List<OmnibeesData.RatePlan> tarifas = new List<OmnibeesData.RatePlan>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan tarifa : hotel.obterRatePlans()) {
                if(tarifa.aceitaPagamentoEmDolar() || tarifa.aceitaPagamentoEmEuro() || tarifa.aceitaPagamentoEmReal()) {
                    tarifas.add((OmnibeesData.RatePlan)tarifa);
                }
            }

            if(!tarifas.isEmpty() && tarifas[0] != null) {
                ((OmnibeesData.RoomStay)hotel).setRatePlans(tarifas);
                estadiaDeQuartosFiltradas.add(hotel);
            }

        }
        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarTarifasQuePossuemRegimeAlimenticio(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto hotel : estadiaEmQuartos) {
            List<OmnibeesData.RatePlan> tarifas = new List<OmnibeesData.RatePlan>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan tarifa : hotel.obterRatePlans()) {
                if(((OmnibeesData.RatePlan)tarifa).obterMealsIncluded() != null)
                    tarifas.add((OmnibeesData.RatePlan)tarifa);
            }

            if(!tarifas.isEmpty()) {
                ((OmnibeesData.RoomStay)hotel).setRatePlans(tarifas);
                estadiaDeQuartosFiltradas.add(hotel);
            }
        }
        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarTarifasPorMoedaLocal(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto iHotel : estadiaEmQuartos) {
            List<OmnibeesData.RatePlan> tarifas = new List<OmnibeesData.RatePlan>();
            Administracao_Hotelaria__c pais = paisesEmMapa.get(iHotel.obterCodigoPais().format());

            if(pais != null) {
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan tarifa : iHotel.obterRatePlans()) {
                    if(((OmnibeesData.RatePlan)tarifa).obterCurrencyCode().format() == pais.Codigo_da_moeda_corrente__c){
                        tarifas.add((OmnibeesData.RatePlan)tarifa);
                    }
            }

                if(!tarifas.isEmpty()){
                    ((OmnibeesData.RoomStay)iHotel).setRatePlans(tarifas);
                    estadiaDeQuartosFiltradas.add(iHotel);
                }
            }
        }

        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarQuartosSemTarifas(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto hotel : estadiaEmQuartos) {
            Map<Integer,ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> mapaTarifas = new Map<Integer,ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>();
            List<OmnibeesData.RoomRate> quartos = new List<OmnibeesData.RoomRate>();

            Integer i=1;
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan tarifa : hotel.obterRatePlans()) {
                mapaTarifas.put(tarifa.obterRatePlanId(), tarifa);
                i++;
            }

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate quarto : hotel.obterRoomRates()) {
                if(mapaTarifas.get(quarto.obterRatePlanId()) != null) {
                    quartos.add((OmnibeesData.RoomRate)quarto);
                }
            }

            if(!quartos.isEmpty()) {
                ((OmnibeesData.RoomStay)hotel).setRoomRates(quartos);
                estadiaDeQuartosFiltradas.add(hotel);
            }
        }
        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarQuartosPorMoedaLocal(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        List<OmnibeesData.RoomRate> quartos = new List<OmnibeesData.RoomRate>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto iHotel : estadiaEmQuartos) {
            Administracao_Hotelaria__c pais = paisesEmMapa.get(iHotel.obterCodigoPais().format());

            if(pais != null) {
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate quarto : iHotel.obterRoomRates()){
                    if(quarto.obterCurrencyCode().format() == pais.Codigo_da_moeda_corrente__c){
                        quartos.add((OmnibeesData.RoomRate)quarto);
                    }
                }
            }

            if(!quartos.isEmpty()) {
                ((OmnibeesData.RoomStay)iHotel).setRoomRates(quartos);
                estadiaDeQuartosFiltradas.add(iHotel);
            }
        }

        return estadiaDeQuartosFiltradas;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarTarifasQueAceitamVoucher(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto iHotel : estadiaEmQuartos) {
            List<OmnibeesData.RatePlan> tarifas = new List<OmnibeesData.RatePlan>();

                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan tarifa : iHotel.obterRatePlans()) {
                    if(((OmnibeesData.RatePlan)tarifa).aceitaPagamentoEmVoucher()){
                        tarifas.add((OmnibeesData.RatePlan)tarifa);
                    }
                }

                if(!tarifas.isEmpty()){
                    ((OmnibeesData.RoomStay)iHotel).setRatePlans(tarifas);
                    estadiaDeQuartosFiltradas.add(iHotel);
                }
        }

        return estadiaDeQuartosFiltradas;
    }

}
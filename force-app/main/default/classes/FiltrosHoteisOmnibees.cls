/*
Author: Bruno Pereira
Date: 12/08/2022
Description: Classe de filtros Fixos no retorno da GetHotelAvail
*/

public class FiltrosHoteisOmnibees {
    public final Integer CODIGO_SEM_REFEICOES = 0;
    Map<String,Administracao_Hotelaria__c> paisesEmMapa;

    public FiltrosHoteisOmnibees(Map<String,Administracao_Hotelaria__c> paisesEmMapa) {
        this.paisesEmMapa = paisesEmMapa;
    }

    public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> aplicar(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        if(!(estadiaEmQuartos instanceof List<OmnibeesData.RoomStay>))//impede execução desse fluxo em cenários de testes que criem stubs
            return estadiaEmQuartos;

        estadiaEmQuartos = filtrarTarifasPorMoedaLocal(estadiaEmQuartos);
        estadiaEmQuartos= filtrarQuartosPorMoedaLocal(estadiaEmQuartos);
        estadiaEmQuartos = filtrarQuartosSemTarifas(estadiaEmQuartos);
        System.debug('estadiaEmQuartos Antes ' + JSON.serialize(estadiaEmQuartos));
        estadiaEmQuartos = filtrarTarifasPorQuarto(estadiaEmQuartos);
        System.debug('estadiaEmQuartos Depois ' + JSON.serialize(estadiaEmQuartos));

        return estadiaEmQuartos;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarTarifasPorQuarto(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();

        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto iHotel : estadiaEmQuartos) {
            List<OmnibeesData.RoomRate> tarifas = new List<OmnibeesData.RoomRate>();
            Map<Integer,List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>> mapaRoomRate =  new Map<Integer,List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>>();
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRate : iHotel.obterRoomRates()) {
                if(mapaRoomRate.containsKey(roomRate.obterRoomId())) {
                    mapaRoomRate.get(roomRate.obterRoomId()).add(roomRate);
                } else {
                    mapaRoomRate.put(roomRate.obterRoomId(), new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> {roomRate});
                }
            }
            System.debug('mapaRoomRate ' + JSON.serialize(mapaRoomRate));
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType quarto : iHotel.obterRoomTypes()) {
                if(mapaRoomRate.get(quarto.obterRoomID()) == null) {
                    continue;
                }
                List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> roomRateAux = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>();
                roomRateAux.addAll(mapaRoomRate.get(quarto.obterRoomID()));
                if (roomRateAux == null) {
                    continue;
                }
                if (roomRateAux.size()>1) {
                    tarifas.addAll(filtroTarifaRepetida(roomRateAux));
                }

                if(roomRateAux.size()==1) {
                    tarifas.add((OmnibeesData.RoomRate)roomRateAux[0]);
                }
            }
            if(!tarifas.isEmpty()) {
                ((OmnibeesData.RoomStay)iHotel).setRoomRates(tarifas);
                estadiaDeQuartosFiltradas.add(iHotel);
            }

        }
        return estadiaDeQuartosFiltradas;
    }

    private Set<OmnibeesData.RoomRate> filtroTarifaRepetida(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> roomRateAux) {
        Set<OmnibeesData.RoomRate> tarifas = new Set<OmnibeesData.RoomRate>();

        for (Integer i=0; i<roomRateAux.size(); i++) {
            Integer index = i;
            if(i+1 == roomRateAux.size()){
                break;
            }

            if(tarifasComMesmasCaracteristicas(roomRateAux, index)) {
                if(tarifasComTaxasDiferentes(roomRateAux, index)){
                    ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate tarifa;
                    tarifa = obterMenorTarifa(roomRateAux, index);
                    tarifas.add((OmnibeesData.RoomRate)tarifa);
                    continue;
                }
                tarifas.add((OmnibeesData.RoomRate)roomRateAux[i]);
                tarifas.add((OmnibeesData.RoomRate)roomRateAux[i+1]);
                continue;
            }
            if(tarifasComRatePlanDiferente(roomRateAux, index)) {
                tarifas.add((OmnibeesData.RoomRate)roomRateAux[i]);
                tarifas.add((OmnibeesData.RoomRate)roomRateAux[i+1]);
                continue;
            }
            tarifas.add((OmnibeesData.RoomRate)roomRateAux[i]);
            tarifas.add((OmnibeesData.RoomRate)roomRateAux[i+1]);
        }
        return tarifas;
    }

    private boolean tarifasComMesmasCaracteristicas (List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> roomRateAux, integer i) {
        return (roomRateAux[i].obterRoomId()==roomRateAux[i+1].obterRoomId() && roomRateAux[i].obterNumeroAdultos()==roomRateAux[i+1].obterNumeroAdultos() && roomRateAux[i].obterNumeroCriancas()==roomRateAux[i+1].obterNumeroCriancas() && roomRateAux[i].obterRoomStayCandidateRPH() == roomRateAux[i+1].obterRoomStayCandidateRPH() && roomRateAux[i].obterRatePlanId()==roomRateAux[i+1].obterRatePlanId());
    }
    
    private boolean tarifasComRatePlanDiferente (List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> roomRateAux, integer i) {
        return (roomRateAux[i].obterRoomId()==roomRateAux[i+1].obterRoomId() && roomRateAux[i].obterNumeroAdultos()==roomRateAux[i+1].obterNumeroAdultos() && roomRateAux[i].obterNumeroCriancas()==roomRateAux[i+1].obterNumeroCriancas() && roomRateAux[i].obterRoomStayCandidateRPH() == roomRateAux[i+1].obterRoomStayCandidateRPH() && roomRateAux[i].obterRatePlanId()!=roomRateAux[i+1].obterRatePlanId());
    }

    private boolean tarifasComTaxasDiferentes (List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> roomRateAux, integer i) {
        return (roomRateAux[i].getTotalAfterTax()!=roomRateAux[i+1].getTotalAfterTax());
    }

    private ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate obterMenorTarifa(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> tarifas, integer i) {
        ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate tarifa;
        if(tarifas[i].getTotalAfterTax() < tarifas[i+1].getTotalAfterTax()){
            tarifa = tarifas[i];
        }
        if(tarifas[i].getTotalAfterTax() > tarifas[i+1].getTotalAfterTax()){
            tarifa = tarifas[i+1];
        }
        return tarifa;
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
}
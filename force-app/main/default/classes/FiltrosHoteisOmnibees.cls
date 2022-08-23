/*
Author: Bruno Pereira
Date: 12/08/2022
Description: Classe de filtros Fixos no retorno da GetHotelAvail
*/

public class FiltrosHoteisOmnibees {
    
    public final Integer CODIGO_SEM_REFEICOES = 0;
    
    public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> aplicar(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos) {
        estadiaEmQuartos = filtrarPorFormaPagamentoVoucher(estadiaEmQuartos);
        return estadiaEmQuartos;
    }

    private List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> filtrarPorFormaPagamentoVoucher(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaEmQuartos){
        if(estadiaEmQuartos.isEmpty())
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        System.debug('bruno>> Filtro 1: isAceitaVoucher');
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        System.debug('bruno>> quantidade de estadiasEmQuarto nesse processo: ' + estadiaEmQuartos.size());
        for(ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto estadiaEmQuarto : estadiaEmQuartos){
            integer i =0;
            System.debug('bruno>> verifiquei a estadia nº:' + i);
            if(estadiaEmQuarto.aceitaVoucher()){
                system.debug('a estadia nº' +i + ' aceita voucher');
                estadiaDeQuartosFiltradas.add(estadiaEmQuarto);
            }
            i++;
        }
        System.debug('bruno>> Saiu do isAceitaVoucher com : ' + estadiaEmQuartos.size() + ' estadiasEmQuarto');
        return estadiaDeQuartosFiltradas;
    }
}
/* -------------------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 01/09/2022
* Objetivo.: Busca Internacional dos Hotéis de cada Estado
* OS 2397844 - Omnibees - Busca a lista de Hotéis relacionados a cada Estado na Omnibees
*  -------------------------------------------------------------------------------------
*/ 
public class BatchInternationalHotelsGetHotels {    
    public PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees send(Integer stateId) {
        system.debug('parametro entrada>>stateId:'+stateId);
		PesquisarHoteisCalloutOmnibees pesqHoteisCallout;        
    	pesqHoteisCallout = new PesquisarHoteisCalloutOmnibees();
        
        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees resposta = pesqHoteisCallout.pesquisarPorCodigoDoEstado(stateId);
        
        System.debug('resposta: ' + JSON.serialize(resposta));
        return resposta;
    }
}
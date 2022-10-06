/* -------------------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 24/08/2022
* Objetivo.: Busca Internacional dos Estados de cada Pais
* OS 2397844 - Omnibees - Busca a lista de estados relacionados a cada País na Omnibees
*  -------------------------------------------------------------------------------------
*/ 
public class BatchInternationalHotelsGetStates {
    
    public class BatchInternationalHotelsGetStatesException extends Exception {}
    
    private static final String OBTERESTADOSOMNIBEES = 'ObterEstadosOmnibees';
      
    public Static String sendGetStatesList(String countryId) {
        return send(countryId);
    }
    
    public static String send(String countryId) {
    	Log log = new Log();
        
        HttpRestBuilder montador = new HttpRestBuilder();

        RequisicaoObterEstadosOmnibees requisicao = new RequisicaoObterEstadosOmnibees();

        requisicao.definirCountryUID(Integer.valueOf(countryId));

        montador
            .setCustomSettings(OBTERESTADOSOMNIBEES)
            .setHeader(requisicao.obterCabecalhos())
            .setBody(requisicao.converterParaJSON());
        
        HttpResponse resposta = montador.send();

        log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_OMNIBEES);

        if (resposta.getStatusCode() != StatusCode.OK) {
            System.debug('response.StatusCode: '+resposta.getStatusCode());
            return null;
        }
        return resposta.getBody();
    }

    private class RequisicaoObterEstadosOmnibees extends RequisicaoOmnibees {
        private Integer Country_UID;

        private void definirCountryUID (Integer countryUID) {
            this.Country_UID = countryUID;
        }
    }    
 
/*    @TestVisible
    private class ObterEstadosRespostaOmnibees implements ObterEstadosOmnibeesUseCase.ObterEstadosRespostaOmnibees {
        private PositionsType PositionsType;

        public List<Integer> obterCodigosDosEstados () {
            if (PositionsType == null) {
                return new List<Integer>();
            }

            return PositionsType.obterCodigosDosEstados();
        }
    }
    @TestVisible
    private class PositionsType {
        private List<Position> Positions;

        private List<Integer> obterCodigosDosEstados () {
            List<Integer> codigos = new List<Integer>();

            for (Position estado : Positions) {
                codigos.add(estado.obterCodigo());
            }

            return codigos;
        }
    }    
    @TestVisible
    private class Position {
        private Integer CountryUID;
        private Integer Code;
        private String SearchCode;
        private String SearchZoneCode;
        private String Name;
        private String Latitude;
        private String Longitude;

        private Integer obterCodigo () {
            return Code;
        }
    }
    */
}
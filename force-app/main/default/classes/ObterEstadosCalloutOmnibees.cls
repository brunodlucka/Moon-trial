public class ObterEstadosCalloutOmnibees implements ObterEstadosOmnibeesUseCase.ObterEstadosCalloutOmnibees {
    private Log log;

    public ObterEstadosCalloutOmnibees () {
        this.log = new Log();
    }

    public ObterEstadosRespostaOmnibees obterPorCodigoDoPais (Integer codigoDoPais) {
        HttpRestBuilder montador = new HttpRestBuilder();

        RequisicaoObterEstadosOmnibees requisicao = new RequisicaoObterEstadosOmnibees();

        requisicao.definirCountryUID(codigoDoPais);

        montador
            .setCustomSettings('ObterEstadosOmnibees')
            .setHeader(requisicao.obterCabecalhos())
            .setBody(requisicao.converterParaJSON());

        HttpResponse resposta = montador.send();

        log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_OMNIBEES);

        if (resposta.getStatusCode() != StatusCode.OK) {
            return null;
        }

        return (ObterEstadosRespostaOmnibees) JSON.deserialize(
            resposta.getBody(),
            ObterEstadosRespostaOmnibees.class
        );
    }

    public void salvarLog () {
        this.log.salvar();
    }

    private class RequisicaoObterEstadosOmnibees extends RequisicaoOmnibees {
        private Integer Country_UID;

        private void definirCountryUID (Integer countryUID) {
            this.Country_UID = countryUID;
        }
    }

    @TestVisible
    private class ObterEstadosRespostaOmnibees implements ObterEstadosOmnibeesUseCase.ObterEstadosRespostaOmnibees {
        private PositionsType PositionsType;

        public List<Integer> obterCodigosDosEstados () {
            if (PositionsType == null) {
                return new List<Integer>();
            }

            return PositionsType.obterCodigosDosEstados();
        }
    }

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
}
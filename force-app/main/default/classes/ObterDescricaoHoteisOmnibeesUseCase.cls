public class ObterDescricaoHoteisOmnibeesUseCase {
    private IDescricaoDeHoteisOmnibeesCallout obterDescricaoDeHoteisOmnibees;
    private HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisOmnibeesCallOut;
    private Integer codigoDoHotel;

    public ObterDescricaoHoteisOmnibeesUseCase (
        IDescricaoDeHoteisOmnibeesCallout obterDescricaoDeHoteisOmnibees, 
        HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisOmnibeesCallOut
    ) {
        this.obterDescricaoDeHoteisOmnibees = obterDescricaoDeHoteisOmnibees;
        this.horariosDeHoteisOmnibeesCallOut = horariosDeHoteisOmnibeesCallOut;
    }

    public DetalhesDoHotel executar(IRequisicao requisicao) {
        System.debug('requisicao EDU ' + requisicao);
        this.codigoDoHotel = requisicao.getCodigoDoHotel();
        IDescricaoDeHoteisOmnibeesResponse response = this.obterDescricaoDeHoteisOmnibees.obter(requisicao);

        if(response == null) {
            this.obterDescricaoDeHoteisOmnibees.salvarLog();
            throw new ObterDescricaoHoteisOmnibeesUseCaseException('Ocorreu um erro ao obter informações do hotel');
        }

        HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesResponse horariosOmnibeesResponse = this.horariosDeHoteisOmnibeesCallOut.pesquisarPorCodigoDoHotel(this.codigoDoHotel);
        this.horariosDeHoteisOmnibeesCallOut.salvarLog();

        if(horariosOmnibeesResponse == null) {
            throw new ObterDescricaoHoteisOmnibeesUseCaseException('Ocorreu um erro ao buscar os horários de check-in e check-out');
        }

        return new DetalhesDoHotel(response, horariosOmnibeesResponse.obterHorariosOmnibees(),this.codigoDoHotel);
    }

    public class DetalhesDoHotel {
        private List<IQuartoOmnibees> descricaoQuartos;
        private HorariosDeHoteisOmnibees.IHorariosOmnibees horariosOmnibees;
        private IDescricaoDeHoteisOmnibeesResponse descricaoDeHoteisOmnibeesResponse;
        private Integer codigoDoHotel;

        public DetalhesDoHotel(IDescricaoDeHoteisOmnibeesResponse descricaoDeHoteisOmnibeesResponse, HorariosDeHoteisOmnibees.IHorariosOmnibees horariosOmnibees, Integer codigoDoHotel) {
            this.descricaoDeHoteisOmnibeesResponse = descricaoDeHoteisOmnibeesResponse;
            this.descricaoQuartos = this.descricaoDeHoteisOmnibeesResponse.obterDescricaoQuartos();
            this.horariosOmnibees = horariosOmnibees;
            this.codigoDoHotel = codigoDoHotel;
        }

        public List<IQuartoOmnibees> obterDescricaoQuartos() {
            return this.descricaoQuartos;
        }

        public List<String> obterUrlsDeImagensDoHotel() {

            List<String> URLsImagens = this.descricaoDeHoteisOmnibeesResponse.obterUrlsDeImagensDoHotel();

            String imagemParaIgnorar = ParametrosHotelaria__mdt.getInstance('Hotel'+ String.valueOf(this.codigoDoHotel))?.ImagemParaIgnorar__c;

            if(imagemParaIgnorar != null){
                
                Integer index = URLsImagens.indexOf(imagemParaIgnorar);
                if (index != -1) {
                    URLsImagens.remove(index);
                }
            }

            return URLsImagens;
        }

        public String obterHoraDeCheckIn() {
            return this.horariosOmnibees.obterHoraDeCheckIn();
        }

        public String obterHoraDeCheckOut() {
            return this.horariosOmnibees.obterHoraDeCheckOut();
        }
    }

    public interface IDescricaoDeHoteisOmnibeesCallout {
        IDescricaoDeHoteisOmnibeesResponse obter(IRequisicao requisicao);
        void salvarLog();
    }

    public interface IRequisicao {
        Integer getCodigoDoHotel();
    }

    public interface IDescricaoDeHoteisOmnibeesResponse {
        List<IQuartoOmnibees> obterDescricaoQuartos();
        List<String> obterUrlsDeImagensDoHotel();
    }

    public interface IQuartoOmnibees {
        String obterDescriptiveText();
        Integer obterMaxOccupancy();
        Integer obterIdQuarto();
        List<String> obterRoomAmenities();
        List<String> obterDescription();
        List<String> obterUrlImg();
    }

    public class ObterDescricaoHoteisOmnibeesUseCaseException extends Exception {}
}
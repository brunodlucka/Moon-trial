public class ObterDescricaoHoteisOmnibeesUseCase {
    private IDescricaoDeHoteisOmnibeesCallout obterDescricaoDeHoteisOmnibees;
    private IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisOmnibeesCallOut;

    public ObterDescricaoHoteisOmnibeesUseCase(IDescricaoDeHoteisOmnibeesCallout obterDescricaoDeHoteisOmnibees, IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisOmnibeesCallOut) {
        this.obterDescricaoDeHoteisOmnibees = obterDescricaoDeHoteisOmnibees;
        this.horariosDeHoteisOmnibeesCallOut = horariosDeHoteisOmnibeesCallOut;
    }

    public DetalhesDoHotel executar(IRequisicao requisicao) {
        System.debug('requisicao EDU ' + requisicao);
        IDescricaoDeHoteisOmnibeesResponse response = this.obterDescricaoDeHoteisOmnibees.obter(requisicao);

        if(response == null) {
            this.obterDescricaoDeHoteisOmnibees.salvarLog();
            throw new ObterDescricaoHoteisOmnibeesUseCaseException('Ocorreu um erro ao obter informações do hotel');
        }

        IHorariosDeHoteisOmnibeesResponse horariosOmnibeesResponse = this.horariosDeHoteisOmnibeesCallOut.pesquisarPorCodigoDoHotel(requisicao.getCodigoDoHotel());
        this.horariosDeHoteisOmnibeesCallOut.salvarLog();

        if(horariosOmnibeesResponse == null) {
            throw new ObterDescricaoHoteisOmnibeesUseCaseException('Ocorreu um erro ao buscar os horários de check-in e check-out');
        }

        return new DetalhesDoHotel(response, horariosOmnibeesResponse.obterHorariosOmnibees());
    }

    public class DetalhesDoHotel {
        private List<IQuartoOmnibees> descricaoQuartos;
        private IHorariosOmnibees horariosOmnibees;
        private IDescricaoDeHoteisOmnibeesResponse descricaoDeHoteisOmnibeesResponse;

        public DetalhesDoHotel(IDescricaoDeHoteisOmnibeesResponse descricaoDeHoteisOmnibeesResponse, IHorariosOmnibees horariosOmnibees) {
            this.descricaoDeHoteisOmnibeesResponse = descricaoDeHoteisOmnibeesResponse;
            this.descricaoQuartos = this.descricaoDeHoteisOmnibeesResponse.obterDescricaoQuartos();
            this.horariosOmnibees = horariosOmnibees;
        }

        public List<IQuartoOmnibees> obterDescricaoQuartos() {
            return this.descricaoQuartos;
        }

        public List<String> obterUrlsDeImagensDoHotel() {
            return this.descricaoDeHoteisOmnibeesResponse.obterUrlsDeImagensDoHotel();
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

    public interface IHorariosDeHoteisOmnibeesCallOut {
        IHorariosDeHoteisOmnibeesResponse pesquisarPorCodigoDoHotel(Integer codigoDoHotel);
        void salvarLog();
    }

    public interface IHorariosDeHoteisOmnibeesResponse {
        IHorariosOmnibees obterHorariosOmnibees();
    }

    public interface IHorariosOmnibees {
        String obterHoraDeCheckIn();
        String obterHoraDeCheckOut();
    }

    public class ObterDescricaoHoteisOmnibeesUseCaseException extends Exception {}
}
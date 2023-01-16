public  class  HorariosDeHoteisOmnibees {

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
}
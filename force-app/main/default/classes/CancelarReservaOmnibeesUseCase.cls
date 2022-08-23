public class CancelarReservaOmnibeesUseCase {

    private static final String MSG_RESERVA_NAO_ENCONTRADA = 'Não foi possível realizar o cancelamento pois não foi encontrada uma reserva com este código.';
    private static final String MSG_ERRO_NO_CANCELAMENTO = 'Ocorreu um erro ao efetuar o cancelamento. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    private IObterReservaOmnibeesCallout obterReservaOmnibeesCallout;
    private ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout;
    private ResgateRepository resgateRepo;
    private CaseRepository caseRepo;
    private AssetRepository assetRepo;
    private ParametrosEntrada parametrosEntrada;

    public CancelarReservaOmnibeesUseCase(IObterReservaOmnibeesCallout obterReservaOmnibeesCallout, ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout, ParametrosEntrada parametrosEntrada) {
        this.obterReservaOmnibeesCallout = obterReservaOmnibeesCallout;
        this.cancelarReservaOmnibeesCallout = cancelarReservaOmnibeesCallout;
        this.parametrosEntrada = parametrosEntrada;
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
    }

    public Resposta executar() {
        String numeroDaReserva = this.parametrosEntrada.numeroDaReserva;

        Resgate__c resgate = this.resgateRepo.obterPorNumeroDaReserva(numeroDaReserva);

        if(resgate == null) {
            return new ReservaNaoEncontrada();
        }

        IObterReservaOmnibeesResponse obterReservaResponse = this.obterReservaOmnibeesCallout.obter(numeroDaReserva);

        if(obterReservaResponse.obterDetalhesDaReserva() == null) {
            this.obterReservaOmnibeesCallout.salvarLog();
            return new ReservaNaoEncontrada();
        }

        ParametrosCancelamento parametrosCancelamento = new ParametrosCancelamento(obterReservaResponse.obterDetalhesDaReserva(), numeroDaReserva);

        ICancelarReservaOmnibeesResponse cancelarReservaResponse = this.cancelarReservaOmnibeesCallout.cancelar(parametrosCancelamento);

        this.cancelarReservaOmnibeesCallout.salvarLog(this.parametrosEntrada.casoCancelamentoId);

        if(!cancelarReservaResponse.cancelouReservaComSucesso()) {
            return new ErroNoCancelamento();
        }

        atualizarRegistros(resgate);

        return new Sucesso(cancelarReservaResponse.obterCustoDoCancelamento());
    }

    private void atualizarRegistros(Resgate__c resgate) {
        atualizarAtivos(resgate);
        atualizarResgate(resgate);
        atualizarCaso();
    }

    private void atualizarResgate(Resgate__c resgate) {
        resgate.Status__c = ResgatePickListsValues.CANCELADO;
        this.resgateRepo.atualizar(resgate);
    }

    private void atualizarCaso() {
        Case caso = this.caseRepo.obterPorId(this.parametrosEntrada.casoCancelamentoId);
        caso.Status = CasePickListsValues.FINALIZADO;
        this.caseRepo.atualizar(caso);
    }

    private void atualizarAtivos(Resgate__c resgate) {
        List<Asset> ativos = this.assetRepo.obterPor(resgate, new List<String>{AssetPickListsValues.UTILIZADO});

        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
            asset.Data_de_Utilizacao__c = null;
            asset.Resgate__c = null;
        }

        this.assetRepo.atualizar(ativos);
    }

    public interface IObterReservaOmnibeesCallout {
        IObterReservaOmnibeesResponse obter(String numeroDaReserva);
        void salvarLog();
    }

    public interface IObterReservaOmnibeesResponse {
        IDetalhesDaReserva obterDetalhesDaReserva(); 
    }

    public interface IDetalhesDaReserva {
        Integer obterCodigoDoHotel();
        Datetime obterDataDeCheckIn();
        Datetime obterDataDeCheckOut();
    }

    public interface ICancelarReservaOmnibeesCallout {
        ICancelarReservaOmnibeesResponse cancelar(ParametrosCancelamento parametrosCancelamento);
        void salvarLog(Id casoId);
    }

    public interface ICancelarReservaOmnibeesResponse {
        Integer obterStatus();
        Decimal obterCustoDoCancelamento();
        String obterDescricaoDoErro();
        Boolean cancelouReservaComSucesso();
    }

    public class ParametrosCancelamento {
        IDetalhesDaReserva detalhesDaReserva;
        String numeroDaReserva;

        public ParametrosCancelamento(IDetalhesDaReserva detalhesDaReserva, String numeroDaReserva) {
            this.detalhesDaReserva = detalhesDaReserva;
            this.numeroDaReserva = numeroDaReserva;
        }

        public String obterNumeroDaReserva() {
            return this.numeroDaReserva;
        }

        public Integer obterCodigoDoHotel() {
            return this.detalhesDaReserva.obterCodigoDoHotel();
        }

        public Datetime obterDataDeCheckIn() {
            return this.detalhesDaReserva.obterDataDeCheckIn();
        }

        public Datetime obterDataDeCheckOut() {
            return this.detalhesDaReserva.obterDataDeCheckOut();
        }
    }

    public class ParametrosEntrada {
        public String numeroDaReserva;
        public Id casoCancelamentoId;
    }

    public abstract class Resposta {
        public Boolean cancelouComSucesso;
        public Decimal custoDoCancelamento;
        public String descricaoDoErro;
    }

    public class Sucesso extends Resposta {

        public Sucesso(Decimal custoDoCancelamento) {
            this.cancelouComSucesso = true;
            this.custoDoCancelamento = custoDoCancelamento;
        }
    }

    public class ReservaNaoEncontrada extends Resposta {

        public ReservaNaoEncontrada() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_RESERVA_NAO_ENCONTRADA;
        }
    }

    public class ErroNoCancelamento extends Resposta {

        public ErroNoCancelamento() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_ERRO_NO_CANCELAMENTO;
        }
    }
}
public class CancelarReservaOmnibeesUseCase {

    private static final String MSG_RESERVA_NAO_ENCONTRADA = 'Não foi possível realizar o cancelamento pois não foi encontrada uma reserva com este código.';
    private static final String MSG_ERRO_NO_CANCELAMENTO = 'Ocorreu um erro ao efetuar o cancelamento. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    private IObterReservaOmnibeesCallout obterReservaOmnibeesCallout;
    private ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout;
    private ResgateRepository resgateRepo;
    private CaseRepository caseRepo;
    private AssetRepository assetRepo;
    private Resgate__c resgate;
    ProtocoloRepository protoRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    AccountRepository accountRepo;
    ContactRepository contactRepo;
    private Boolean semMulta;

    public CancelarReservaOmnibeesUseCase (
        IObterReservaOmnibeesCallout obterReservaOmnibeesCallout, 
        ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout, 
        Resgate__c resgate,
        Boolean semMulta
    ) {
        this.obterReservaOmnibeesCallout = obterReservaOmnibeesCallout;
        this.cancelarReservaOmnibeesCallout = cancelarReservaOmnibeesCallout;
        this.resgate = resgate;
        this.semMulta = semMulta;
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
        this.protoRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
    }

    public Resposta executar() {

        if(this.resgate == null) {
            return new ReservaNaoEncontrada();
        }

        ResgateWrapper resgateEncapsulado = new ResgateWrapper(this.resgate);
        Resgate__c reserva = resgateRepo.obterPorNumeroDaReserva(resgateEncapsulado.obterNumeroDaReserva());

        if(isLegado(reserva)) {
            System.debug('Cancelamento Salesforce');
            executarProcessosSalesforce();
            return new Sucesso();
        }
        else {
            System.debug('Cancelamento Geral');
            IObterReservaOmnibeesResponse obterReservaResponse = this.obterReservaOmnibeesCallout.obter(resgateEncapsulado.obterNumeroDaReserva());

            if(obterReservaResponse.obterDetalhesDaReserva() == null) {
                this.obterReservaOmnibeesCallout.salvarLog();
                return new ReservaNaoEncontrada();
            }
    
            ParametrosCancelamento parametrosCancelamento = new ParametrosCancelamento(obterReservaResponse.obterDetalhesDaReserva(), resgateEncapsulado.obterNumeroDaReserva());
    
            ICancelarReservaOmnibeesResponse cancelarReservaResponse = this.cancelarReservaOmnibeesCallout.cancelar(parametrosCancelamento);
    
            this.cancelarReservaOmnibeesCallout.salvarLog(resgateEncapsulado.obterIdDoResgate());
    
            if(!cancelarReservaResponse.cancelouReservaComSucesso()) {
                return new ErroNoCancelamento();
            }

            executarProcessosSalesforce();
            return new Sucesso();
        }

    }

    // US 2392221 - Benedito Reis Junior - 01/09/2022 

    private void executarProcessosSalesforce() {
        Savepoint sp = Database.setSavepoint();
        try {
            criarRegistros();
            atualizarRegistros();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void atualizarRegistros() {
        atualizarAtivos();
        atualizarResgate();
    }

    private void criarRegistros() {
        Account conta = this.accountRepo.obterPorId(this.resgate.Conta__c);
        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);

        Protocolo__c protocolo = criarProtocolo(conta, contato);
        criarCaso(conta, contato, protocolo);
    }

    private void atualizarResgate() {
        this.resgate.Status__c = ResgatePickListsValues.CANCELADO;
        this.resgate.CancelamentoComMulta__c = !this.semMulta;
        this.resgateRepo.atualizar(this.resgate);
    }

    private void atualizarAtivos() {
        List<Asset> ativos = this.assetRepo.obterPorResgates(new List<String>{this.resgate.Id}, new List<String>{AssetPickListsValues.RESERVADO});

        for(Asset ativo : ativos) {
            if(this.semMulta) {
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                ativo.Data_de_Utilizacao__c = null;
                ativo.Resgate__c = null;
            }
            else {
                ativo.Status = AssetPickListsValues.UTILIZADO;
                ativo.Data_de_Utilizacao__c = Date.today();
            }
        }
        this.assetRepo.atualizar(ativos);
    }

    private Boolean isCommunity(){return Site.getSiteId() != null;}

    private Boolean isLegado(Resgate__c reserva){
        System.debug('LEGADO ' + reserva.Legado__c);
        return reserva.Legado__c;}

    private Protocolo__c criarProtocolo(Account conta, Contact contato) {

        if(isCommunity()) {
            Protocolo__c protocolo = new Protocolo__c();
            protocolo.Origem__c = 'Portal do Cliente';
            protocolo.Conta__c = conta.Id;
            protocolo.Contato__c = contato.Id;
            this.protoRepo.cadastrar(protocolo);
            return protocolo;
        }

        return this.protoRepo.obterUltimoProtocoloCriadoDa(conta);
    }

    private void criarCaso(Account conta, Contact contato, Protocolo__c protocolo) {
        Administracao_de_Assuntos__c assunto = this.assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA);

        Case casoCancelamentoReserva = new Case();
        casoCancelamentoReserva.Protocolo__c = protocolo.Id;
        casoCancelamentoReserva.Categoria__c = CasePickListsValues.AUTOMATICO;
        casoCancelamentoReserva.Status = CasePickListsValues.FINALIZADO;
        casoCancelamentoReserva.Assunto__c = assunto?.Id;
        casoCancelamentoReserva.AccountId = conta.Id;
        casoCancelamentoReserva.ContactId = contato.Id;
        casoCancelamentoReserva.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        casoCancelamentoReserva.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
        casoCancelamentoReserva.Resgate__c = this.resgate.Id;
        this.caseRepo.cadastrar(casoCancelamentoReserva);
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
        void salvarLog(Id resgateId);
    }

    public interface ICancelarReservaOmnibeesResponse {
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

    public abstract class Resposta {
        public Boolean cancelouComSucesso;
        public String descricaoDoErro;
    }

    public class Sucesso extends Resposta {

        public Sucesso() {
            this.cancelouComSucesso = true;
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
@isTest
public class CancelarReservaOmnibeesUseCaseTest {

    private static final String MSG_RESERVA_NAO_ENCONTRADA = 'Não foi possível realizar o cancelamento pois não foi encontrada uma reserva com este código.';
    private static final String MSG_ERRO_NO_CANCELAMENTO = 'Ocorreu um erro ao efetuar o cancelamento. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    private static final Integer RESERVA_CANCELADA_COM_SUCESSO = 0;
    private static final Integer ERRO_AO_CANCELAR_RESERVA = 1;

    @TestSetup
    public static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Administracao_de_Assuntos__c assunto = criarAssunto();
        insert assunto;
        Case casoCancelamento = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void devePreencherCorretamenteOsParametrosDoCancelamentoTest() {
        Resgate__c resgate = criarReserva();
        insert resgate;

        String numeroDaReserva = resgate.Numero_da_reserva__c;

        CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametrosCancelamento = new CancelarReservaOmnibeesUseCase.ParametrosCancelamento (
            new ObterReservaOmnibeesResponseStub().obterDetalhesDaReserva(), numeroDaReserva);

        System.assertEquals(numeroDaReserva, parametrosCancelamento.obterNumeroDaReserva());
        System.assertEquals(1234, parametrosCancelamento.obterCodigoDoHotel());
        System.assertEquals(Datetime.now().addDays(5), parametrosCancelamento.obterDataDeCheckIn());
        System.assertEquals(Datetime.now().addDays(10), parametrosCancelamento.obterDataDeCheckOut());
    }

    @isTest
    public static void deveCancelarAReservaComSucessoTest() {
        Resgate__c resgate = criarReserva();
        insert resgate;

        CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
        parametrosEntrada.casoCancelamentoId = TestUtils.obterPrimeiroCasoEncontrado().Id;
        parametrosEntrada.numeroDaReserva = resgate.Numero_da_reserva__c;

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new ObterReservaOmnibeesCalloutStub(), new CancelarReservaOmnibeesCalloutStub(), parametrosEntrada).executar();

        System.assertEquals(true, resposta.cancelouComSucesso, 'Deveria ter cancelado a reserva com sucesso');
        System.assertEquals(0.0, resposta.custoDoCancelamento, 'O cancelamento deveria ser gratuito');
        System.assertEquals(null, resposta.descricaoDoErro, 'A descrição do erro deveria ser nula');
    }

    @isTest
    public static void erroAoCancelarReservaTest() {
        Resgate__c resgate = criarReserva();
        insert resgate;

        CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
        parametrosEntrada.casoCancelamentoId = TestUtils.obterPrimeiroCasoEncontrado().Id;
        parametrosEntrada.numeroDaReserva = resgate.Numero_da_reserva__c;

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new ObterReservaOmnibeesCalloutStub(), new ErroAoCancelarReservaOmnibeesCalloutStub(), parametrosEntrada).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(null, resposta.custoDoCancelamento, 'O custo do cancelamento deveria ser nulo');
        System.assertEquals(MSG_ERRO_NO_CANCELAMENTO, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    @isTest
    public static void reservaNaoEncontradaNoSalesforceTest() {
        CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
        parametrosEntrada.casoCancelamentoId = TestUtils.obterPrimeiroCasoEncontrado().Id;
        parametrosEntrada.numeroDaReserva = 'RES039923-1054';

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new ObterReservaOmnibeesCalloutStub(), new CancelarReservaOmnibeesCalloutStub(), parametrosEntrada).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(null, resposta.custoDoCancelamento, 'O custo do cancelamento deveria ser nulo');
        System.assertEquals(MSG_RESERVA_NAO_ENCONTRADA, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    @isTest
    public static void reservaNaoEncontradaNaOmnibeesTest() {
        Resgate__c resgate = criarReserva();
        insert resgate;

        CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
        parametrosEntrada.casoCancelamentoId = TestUtils.obterPrimeiroCasoEncontrado().Id;
        parametrosEntrada.numeroDaReserva = resgate.Numero_da_reserva__c;

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new ReservaNaoEncontradaOmnibeesCalloutStub(), new ErroAoCancelarReservaOmnibeesCalloutStub(), parametrosEntrada).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(null, resposta.custoDoCancelamento, 'O custo do cancelamento deveria ser nulo');
        System.assertEquals(MSG_RESERVA_NAO_ENCONTRADA, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    @isTest
    public static void reservaCanceladaComSucessoDeveAtualizarRegistrosTest() {
        Resgate__c resgate = criarReserva();
        insert resgate;

        List<Asset> ativos = criarAtivos(resgate, TestUtils.obterPrimeiraContaEncontrada());
        insert ativos;

        Case casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();

        CancelarReservaOmnibeesUseCase.ParametrosEntrada parametrosEntrada = new CancelarReservaOmnibeesUseCase.ParametrosEntrada();
        parametrosEntrada.casoCancelamentoId = casoCancelamento.Id;
        parametrosEntrada.numeroDaReserva = resgate.Numero_da_reserva__c;

        new CancelarReservaOmnibeesUseCase (new ObterReservaOmnibeesCalloutStub(), new CancelarReservaOmnibeesCalloutStub(), parametrosEntrada).executar();

        casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        ativos = obterAtivos();

        System.assertEquals(ResgatePickListsValues.CANCELADO, resgate.Status__c, 'O status do resgate deveria ser cancelado');

        System.assertEquals(CasePickListsValues.FINALIZADO, casoCancelamento.Status, 'O status do caso deveria ser finalizado');

        for(Asset ativo : ativos) {
            System.assertEquals(AssetPickListsValues.DISPONIVEL, ativo.Status, 'O status dos ativos deveria ser cancelado');
            System.assertEquals(null, ativo.Data_de_Utilizacao__c, 'A data de utilização dos ativos deveria ser nula');
            System.assertEquals(null, ativo.Resgate__c, 'O ativo deveria perder o vínculo com o resgate');
        }
    }


    //--------------------- métodos e classes auxiliares ------------------------//

    public static Administracao_de_Assuntos__c criarAssunto() {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Tipo_de_registro__c = 'Geral';
        assunto.Categoria__c = 'Solicitação';
        assunto.Tema__c = 'Reserva';
        assunto.Status_inicial__c = CasePickListsValues.NOVO;
        assunto.Nivel_de_atendimento__c = CasePickListsValues.PRIMEIRO_NIVEL;
        assunto.Id_externo__c = 'AS-0017';
        assunto.Segmentacao_URA__c = 'Ouvidoria';

        return assunto;
    }

    public static Resgate__c criarReserva() {
        Resgate__c resgate = new Resgate__c();
        resgate.Numero_da_reserva__c = 'RES039923-1054';
        resgate.RecordTypeId = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;

        return resgate;
    }

    public static List<Asset> criarAtivos(Resgate__c resgate, Account conta) {
        List<Asset> ativos = new List<Asset>();
        for(Integer i=0; i<10; i++) {
            Asset ativo = criarAtivo(resgate, conta);
            ativos.add(ativo);
        }

        return ativos;
    }

    public static Asset criarAtivo(Resgate__c resgate, Account conta) {
        Asset ativo = new Asset();
        ativo.Name = 'Diária Qualquer';
        ativo.AccountId = conta.Id;
        ativo.Status = AssetPickListsValues.UTILIZADO;
        ativo.Resgate__c = resgate.Id;
        ativo.Data_de_Utilizacao__c = Date.today().addDays(-10);

        return ativo;
    }

    public static List<Asset> obterAtivos() {
        return [SELECT Id, Status, Resgate__c, Data_de_Utilizacao__c FROM Asset];
    }

    public class ObterReservaOmnibeesCalloutStub implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout {

        public CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obter(String numeroDaReserva) {
            return new ObterReservaOmnibeesResponseStub();
        }

        public void salvarLog() {return;}
    }

    public class ObterReservaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse {

        public CancelarReservaOmnibeesUseCase.IDetalhesDaReserva obterDetalhesDaReserva() {
            return new DetalhesDaReservaStub();
        }
    }

    public class DetalhesDaReservaStub implements CancelarReservaOmnibeesUseCase.IDetalhesDaReserva {

        public Integer obterCodigoDoHotel() {return 1234;}
        public Datetime obterDataDeCheckIn() {return Datetime.now().addDays(5);}
        public Datetime obterDataDeCheckOut() {return Datetime.now().addDays(10);}
    }

    public class CancelarReservaOmnibeesCalloutStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesCallout {

        public CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse cancelar(CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametrosCancelamento) {
            return new CancelarReservaOmnibeesResponseStub();
        }

        public void salvarLog(Id casoId) {return;}
    }

    public class CancelarReservaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse {

        public Integer obterStatus() {return RESERVA_CANCELADA_COM_SUCESSO;}
        public Decimal obterCustoDoCancelamento() {return 0.0;}
        public String obterDescricaoDoErro() {return null;}
        public Boolean cancelouReservaComSucesso() {return obterStatus() == RESERVA_CANCELADA_COM_SUCESSO && String.isBlank(obterDescricaoDoErro());}
    }

    public class ErroAoCancelarReservaOmnibeesCalloutStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesCallout {

        public CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse cancelar(CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametrosCancelamento) {
            return new ErroAoCancelarReservaOmnibeesResponseStub();
        }

        public void salvarLog(Id casoId) {return;}
    }

    public class ErroAoCancelarReservaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse {

        public Integer obterStatus() {return ERRO_AO_CANCELAR_RESERVA;}
        public Decimal obterCustoDoCancelamento() {return null;}
        public String obterDescricaoDoErro() {return 'Falha no processo de cancelamento: esta reserva não pode ser cancelada.';}
        public Boolean cancelouReservaComSucesso() {return obterStatus() == RESERVA_CANCELADA_COM_SUCESSO && String.isBlank(obterDescricaoDoErro());}
    }

    public class ReservaNaoEncontradaOmnibeesCalloutStub implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout {

        public CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obter(String numeroDaReserva) {
            return new ReservaNaoEncontradaOmnibeesResponseStub();
        }

        public void salvarLog() {return;}
    }

    public class ReservaNaoEncontradaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse {

        public CancelarReservaOmnibeesUseCase.IDetalhesDaReserva obterDetalhesDaReserva() {return null;}
    }
}
@isTest
public class CancelarReservaOmnibeesUseCaseTest {

    private static final String MSG_RESERVA_NAO_ENCONTRADA = 'Não foi possível realizar o cancelamento pois não foi encontrada uma reserva com este código.';
    private static final String MSG_ERRO_NO_CANCELAMENTO = 'Ocorreu um erro ao efetuar o cancelamento. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    @TestSetup
    public static void criarDados() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Resgate_Trigger__c = true;   
        insert tf;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Administracao_de_Assuntos__c assuntoMarcacao = criarAssunto(IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA);
        Administracao_de_Assuntos__c assuntoCancelamento = criarAssunto(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA);
        insert new List<Administracao_de_Assuntos__c> {assuntoMarcacao, assuntoCancelamento};

        Case casoMarcacao = TestUtils.criarCaso(true, conta, contato, assuntoMarcacao);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);
        Resgate__c reserva = TestUtils.criarReserva(false, conta, casoMarcacao, admHotelariaHotel);
        reserva.Status__c = ResgatePickListsValues.CONFIRMADO;
        reserva.IdVindiComplemento__c = '844033';
        insert reserva;

        SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
        sub.SBQQ__Quantity__c = 7;
        insert sub;

        List<Asset> ativos = criarAtivos(reserva, conta, sub);
        insert ativos;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'InativarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }
    
    @isTest
    public static void deveCancelarAReservaSomenteNoSalesforceTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        resgate.Legado__c = true;
        update resgate;

        Test.startTest();

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new CancelarReservaOmnibeesCalloutStub(), 
            resgate.Id, 
            true,
            0
        ).executar();

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.assertEquals(true, resposta.cancelouComSucesso, 'Deveria ter cancelado a reserva com sucesso');
        System.assertEquals(null, resposta.descricaoDoErro, 'A descrição do erro deveria ser nula');
        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado um email');
    }

    @isTest
    public static void deveCancelarAReservaComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockInativarProdutoAssinatura = new StaticResourceCalloutMock();
        mockInativarProdutoAssinatura.setStaticResource('PutProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/844033', mockInativarProdutoAssinatura);

        StaticResourceCalloutMock mockFaturasPagas = new StaticResourceCalloutMock();
        mockFaturasPagas.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockFaturasPagas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();

        Test.startTest();

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new CancelarReservaOmnibeesCalloutStub(), 
            resgate.Id, 
            true,
            0
        ).executar();

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.debug('Log exception gerado... ' + JSON.serialize([SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]));

        System.assertEquals(true, resposta.cancelouComSucesso, 'Deveria ter cancelado a reserva com sucesso');
        System.assertEquals(null, resposta.descricaoDoErro, 'A descrição do erro deveria ser nula');
        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado um email');
    }

    @isTest
    public static void deveCancelarAReservaComSucessoAplicandoMultaECriandoEAtualizandoRegistrosCorretamenteTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockInativarProdutoAssinatura = new StaticResourceCalloutMock();
        mockInativarProdutoAssinatura.setStaticResource('PutProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/844033', mockInativarProdutoAssinatura);

        StaticResourceCalloutMock mockFaturasPagas = new StaticResourceCalloutMock();
        mockFaturasPagas.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockFaturasPagas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new CancelarReservaOmnibeesCalloutStub(), 
            resgate.Id,
            false,
            0).executar();

        Case casoCancelamento = obterCasoDeCancelamento();
        resgate = TestUtils.obterPrimeiraReservaEncontrada();
        List<Asset> ativos = obterAtivos();
        Protocolo__c protocolo = obterProtocolo(casoCancelamento.Protocolo__c);

        for(Asset ativo : ativos){
            System.assertEquals(AssetPicklistsValues.UTILIZADO, ativo.Status, 'O Status do Asset deveria estar como Utilizado');
            System.assertEquals(Date.today(), ativo.Data_de_Utilizacao__c, 'A data de utilização deveria ser hoje');
            System.assertEquals(resgate.Id, ativo.Resgate__c, 'Deveria ter mantido o vinculo do ativo com o resgate');
        }

        System.assert(casoCancelamento != null, 'Deveria ter criado um caso com assunto "Cancelamento de reserva"');
        System.assertEquals(casoCancelamento.Resgate__c, resgate.Id, 'Deveria ter vinculado o resgate ao caso de cancelamento');
        System.assertEquals(protocolo.Id, casoCancelamento.Protocolo__c, 'Deveria ter vinculado o caso ao protocolo');
        System.assertEquals(CasePickListsValues.AUTOMATICO, casoCancelamento.Categoria__c, 'Deveria ter criado o caso com categoria automatico');
        System.assertEquals(CasePickListsValues.FINALIZADO, casoCancelamento.Status, 'Deveria ter criado o caso com status automatico');
        System.assertEquals(obterAssuntoDeCancelamento().Id, casoCancelamento.Assunto__c, 'Deveria ter criado um caso com assunto "Cancelamento de reserva"');
        System.assertEquals(conta.Id, casoCancelamento.AccountId,  'Deveria ter vinculado o caso à conta');
        System.assertEquals(contato.Id, casoCancelamento.ContactId, 'Deveria ter associado o contato à conta vinculada ao caso');
        System.assertEquals(CasePickListsValues.RECEPTIVO, casoCancelamento.Tipo_de_atendimento__c, 'Deveria ter criado o caso com tipo de atendimento receptivo');
        System.assertEquals(CasePickListsValues.PRIORIDADE_MEDIA, casoCancelamento.Priority, 'Deveria ter criado o caso com prioridade média');

        System.assertEquals(ResgatePickListsValues.CANCELADO, resgate.Status__c, 'Deveria ter cancelado a reserva');
        System.assertEquals(true, resgate.CancelamentoComMulta__c, 'Deveria ter consumido a reserva');

        System.assertEquals(conta.Id, protocolo.Conta__c, 'Deveria ter vinculado o protocolo à conta');
    }

    @isTest
    public static void deveMontarParametrosDeEntradaParaOCancelamentoComSucessoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        String numeroDaReserva = resgate.Numero_da_reserva__c;

        CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = new ObterReservaOmnibeesCalloutStub().obter(numeroDaReserva);

        CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametros = new CancelarReservaOmnibeesUseCase.ParametrosCancelamento (
            obterReservaResponse.obterDetalhesDaReserva(), 
            numeroDaReserva
        );

        System.assertEquals(numeroDaReserva, parametros.obterNumeroDaReserva());
        System.assertEquals(1234, parametros.obterCodigoDoHotel());
        System.assertEquals(Datetime.now().addDays(5), parametros.obterDataDeCheckIn());
        System.assertEquals(Datetime.now().addDays(10), parametros.obterDataDeCheckOut());
    }

    @isTest
    public static void deveCancelarAReservaComSucessoSemAplicarMultaECriandoEAtualizandoRegistrosCorretamenteTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        List<Asset> ativosAntes = obterAtivos();

        new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new CancelarReservaOmnibeesCalloutStub(), 
            resgate.Id,
            true,
            0).executar();

        Case casoCancelamento = obterCasoDeCancelamento();
        resgate = TestUtils.obterPrimeiraReservaEncontrada();
        List<Asset> ativos = obterAtivos();
        Protocolo__c protocolo = obterProtocolo(casoCancelamento.Protocolo__c);
        Administracao_de_Assuntos__c assunto = obterAssuntoDeCancelamento();

        for(Asset ativo : ativos){
            System.assertEquals(AssetPicklistsValues.DISPONIVEL, ativo.Status, 'O Status do Asset deveria estar como Disponível');
            System.assertEquals(null, ativo.Data_de_Utilizacao__c, 'A data de utilização não deveria ser nula');
            System.assertEquals(null, ativo.Resgate__c, 'Não deveria ter mantido o vínculo do ativo com o resgate');
        }

        System.assert(casoCancelamento != null, 'Deveria ter criado um caso com assunto "Cancelamento de reserva"');
        System.assertEquals(casoCancelamento.Resgate__c, resgate.Id, 'Deveria ter vinculado o resgate ao caso de cancelamento');
        System.assertEquals(protocolo.Id, casoCancelamento.Protocolo__c, 'Deveria ter vinculado o caso ao protocolo');
        System.assertEquals(CasePickListsValues.AUTOMATICO, casoCancelamento.Categoria__c, 'Deveria ter criado o caso com categoria automatico');
        System.assertEquals(CasePickListsValues.FINALIZADO, casoCancelamento.Status, 'Deveria ter criado o caso com status automatico');
        System.assertEquals(obterAssuntoDeCancelamento().Id, casoCancelamento.Assunto__c, 'Deveria ter criado um caso com assunto "Cancelamento de reserva"');
        System.assertEquals(conta.Id, casoCancelamento.AccountId,  'Deveria ter vinculado o caso à conta');
        System.assertEquals(contato.Id, casoCancelamento.ContactId, 'Deveria ter associado o contato à conta vinculada ao caso');
        System.assertEquals(CasePickListsValues.RECEPTIVO, casoCancelamento.Tipo_de_atendimento__c, 'Deveria ter criado o caso com tipo de atendimento receptivo');
        System.assertEquals(CasePickListsValues.PRIORIDADE_MEDIA, casoCancelamento.Priority, 'Deveria ter criado o caso com prioridade média');

        System.assertEquals(ResgatePickListsValues.CANCELADO, resgate.Status__c, 'Deveria ter cancelado a reserva');
        System.assertEquals(false, resgate.CancelamentoComMulta__c, 'Não deveria ter consumido a reserva');

        System.assertEquals(conta.Id, protocolo.Conta__c, 'Deveria ter vinculado o protocolo à conta');
    }

    @isTest
    public static void erroAoCancelarReservaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new ErroAoCancelarReservaOmnibeesCalloutStub(), 
            resgate.Id, 
            true,
            0).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(MSG_ERRO_NO_CANCELAMENTO, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    @isTest
    public static void reservaNaoEncontradaNoSalesforceTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        String idErrado = conta.Id;

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ObterReservaOmnibeesCalloutStub(), 
            new CancelarReservaOmnibeesCalloutStub(), 
            idErrado, 
            true,
            0).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(MSG_RESERVA_NAO_ENCONTRADA, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    @isTest
    public static void reservaNaoEncontradaNaOmnibeesTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();

        CancelarReservaOmnibeesUseCase.Resposta resposta = new CancelarReservaOmnibeesUseCase (
            new Log(),
            new ReservaNaoEncontradaOmnibeesCalloutStub(), 
            new ErroAoCancelarReservaOmnibeesCalloutStub(), 
            resgate.Id, 
            true,
            0).executar();

        System.assertEquals(false, resposta.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(MSG_RESERVA_NAO_ENCONTRADA, resposta.descricaoDoErro, 'A descrição do erro deveria ser essa');
    }

    //--------------------- métodos e classes auxiliares ------------------------//

    public static Administracao_de_Assuntos__c criarAssunto(String idExterno) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Tipo_de_registro__c = 'Geral';
        assunto.Categoria__c = 'Solicitação';
        assunto.Tema__c = 'Reserva';
        assunto.Status_inicial__c = CasePickListsValues.NOVO;
        assunto.Nivel_de_atendimento__c = CasePickListsValues.PRIMEIRO_NIVEL;
        assunto.Id_externo__c = idExterno;
        assunto.Segmentacao_URA__c = 'Ouvidoria';

        return assunto;
    }

    public static List<Asset> criarAtivos(Resgate__c resgate, Account conta, SBQQ__Subscription__c assinatura) {
        List<Asset> ativos = new List<Asset>();
        for(Integer i=0; i<10; i++) {
            Asset ativo = criarAtivo(resgate, conta);
            ativo.SBQQ__CurrentSubscription__c = assinatura.Id;
            ativos.add(ativo);
        }

        return ativos;
    }

    public static Asset criarAtivo(Resgate__c resgate, Account conta) {
        Asset ativo = new Asset();
        ativo.Name = 'Diária Qualquer';
        ativo.AccountId = conta.Id;
        ativo.Status = AssetPickListsValues.RESERVADO;
        ativo.Resgate__c = resgate.Id;
        ativo.Data_de_Utilizacao__c = Date.today().addDays(-10);

        return ativo;
    }

    public static List<Asset> obterAtivos() {
        return [SELECT Id, Status, Resgate__c, Data_de_Utilizacao__c FROM Asset];
    }

    public static Administracao_de_Assuntos__c obterAssuntoDeCancelamento() {
        return [SELECT Id, Id_externo__c FROM Administracao_de_Assuntos__c WHERE Id_externo__c =: IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA];
    }

    public static Case obterCasoDeCancelamento() {
        return [SELECT Id, Status, Assunto__c, Protocolo__c, Categoria__c, AccountId, ContactId, Tipo_de_atendimento__c, Priority, Resgate__c 
                FROM Case
                WHERE Assunto__r.Id_externo__c =: IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA];
    }

    public static Protocolo__c obterProtocolo(Id protocoloId) {
        return [SELECT Id, Origem__c, Conta__c, Contato__c FROM Protocolo__c WHERE Id=: protocoloId];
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

        public CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse cancelar(CancelarReservaOmnibeesCallout.ICancelarReservaOmnibeesParametros parametrosCancelamento) {
            return new CancelarReservaOmnibeesResponseStub();
        }

        public void salvarLog(Id casoId) {return;}
    }

    public class CancelarReservaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse {

        public Boolean cancelouReservaComSucesso() {return true;}
        public Decimal obterCustoDoCancelamento() {return 10.0;}
    }

    public class ErroAoCancelarReservaOmnibeesCalloutStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesCallout {

        public CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse cancelar(CancelarReservaOmnibeesCallout.ICancelarReservaOmnibeesParametros parametrosCancelamento) {
            return new ErroAoCancelarReservaOmnibeesResponseStub();
        }

        public void salvarLog(Id casoId) {return;}
    }

    public class ErroAoCancelarReservaOmnibeesResponseStub implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse {

        public Boolean cancelouReservaComSucesso() {return false;}
        public Decimal obterCustoDoCancelamento() {return 10.0;}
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
@isTest
public class EmailDeVoucherDeReservaUraControllerTest {

    @isTest
    public static void deveEnviarUmEmailPraCadaReservaConfirmadaTest() {
        criarRegistros();
        configurarCenarioDeIntegracao(TestUtils.obterPrimeiraContaEncontrada().Id, obterProtocolo().Id);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'Vouchers enviados com sucesso!';

        System.assertEquals(2, quantidadeDeEmailsEnviados, 'Deveria ter enviado dois emails');
        System.assertEquals(true, resposta.sucesso, 'Deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');
    }

    @isTest
    public static void deveRetornarFalhaSeOIdDaContaForNuloTest() {
        criarRegistros();
        configurarCenarioDeIntegracao(null, null);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'O parâmetro `conta` está nulo ou vazio.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 400');
    }

    @isTest
    public static void deveRetornarFalhaSeOIdDoProtocoloForNuloTest() {
        criarRegistros();
        configurarCenarioDeIntegracao(TestUtils.obterPrimeiraContaEncontrada().Id, null);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'O parâmetro `protocolo` está nulo ou vazio.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 400');
    }

    @isTest
    public static void deveRetornarFalhaEStatusCode404SeNaoEncontrarNenhumResgateTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);

        configurarCenarioDeIntegracao(TestUtils.obterPrimeiraContaEncontrada().Id, obterProtocolo().Id);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'Nenhum resgate foi encontrado para a conta informada.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    @isTest
    public static void deveRetornarFalhaEStatusCode404SeAContaNaoForEncontradaTest() {
        criarRegistros();
        String idDeContaFalso = 'a1a040000014QfnAAF';
        String idDeProtocoloFalso = 'a1a040000014QfnAAG';
        configurarCenarioDeIntegracao(idDeContaFalso, idDeProtocoloFalso);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'A conta `' + idDeContaFalso + '` não foi encontrada.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    @isTest
    public static void deveRetornarFalhaEStatusCode404SeOProtocoloNaoForEncontradoTest() {
        criarRegistros();
        String idDeProtocoloFalso = 'a1a040000014QfnAAG';
        configurarCenarioDeIntegracao(TestUtils.obterPrimeiraContaEncontrada().Id, idDeProtocoloFalso);

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String mensagem = 'O protocolo `' + idDeProtocoloFalso + '` não foi encontrado.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    @isTest
    public static void deveRetornarStatusCode500EMensagemDeExcecaoEGravarLogSeOEmailDaContaForNuloTest() {
        criarRegistros();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        configurarCenarioDeIntegracao(conta.Id, obterProtocolo().Id);

        conta.Email__c = null;
        update conta;

        Test.startTest();
        EmailDeVoucherDeReservaUraController.Resposta resposta = EmailDeVoucherDeReservaUraController.executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        Log__c log = obterLogDeExcecao();

        String mensagem = 'O e-mail da conta está nulo.';

        System.assert(resposta instanceOf EmailDeVoucherDeReservaUraController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(500, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 500');
        System.assert(log != null, 'Deveria ter gerado um log de excecao');
        System.assert(log.Excecao__c.contains(mensagem), 'Deveria conter esta mensagem');
    }


    // métodos auxiliares
    private static void criarRegistros() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        List<Resgate__c> reservas = new List<Resgate__c>();
        Resgate__c reserva;

        reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Status__c = ResgatePickListsValues.CONFIRMADO;
        reservas.add(reserva);

        reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Status__c = ResgatePickListsValues.CONFIRMADO;
        reservas.add(reserva);

        insert reservas;

        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(true, reserva);

        List<Hospede__c> hospedes = new List<Hospede__c>();
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'José da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Maria da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Joãozinho da Silva', HospedePickListsValues.CRIANCA, 5));
        insert hospedes;

        Administracao_de_Assuntos__c assuntoVoucher = criarAssuntoDeEmissaoDeVoucher();
        insert assuntoVoucher;
    }

    private static void configurarCenarioDeIntegracao(String idDaConta, String idDoProtocolo) {
        criarRequisicao(idDaConta, idDoProtocolo);
        criarResposta();
    }

    private static void criarRequisicao(String idDaConta, String idDoProtocolo) {
        RestRequest requisicao = new RestRequest(); 

        requisicao.params.put('conta', idDaConta);
        requisicao.params.put('protocolo', idDoProtocolo);
        requisicao.requestURI = '/services/apexrest/v1/email-voucher-reserva';
        requisicao.httpMethod = 'POST';
        RestContext.request = requisicao;
    }

    private static void criarResposta() {
        RestResponse resposta = new RestResponse();
        resposta.statusCode = 200;
        RestContext.response= resposta;
    }

    private static Integer obterCodigoDeStatusDaRespostaAtual () {
        return RestContext.response.statusCode;
    }

    private static Administracao_de_Assuntos__c criarAssuntoDeEmissaoDeVoucher() {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Categoria__c = 'Solicitação';
        assunto.Id_externo__c = 'AS-0080';
        assunto.Name = 'Emissão de voucher';
        assunto.Nivel_de_atendimento__c = '1º Nível';
        assunto.Status_inicial__c = 'Finalizado';
        assunto.Tipo_de_registro__c = 'Geral';
        assunto.Tema__c = 'Reserva';
        assunto.Segmentacao_URA__c = 'Central de atendimento';

        return assunto;
    }

    private static Protocolo__c obterProtocolo() {
        return [SELECT Id, Name FROM Protocolo__c LIMIT 1];
    }

    private static Log__c obterLogDeExcecao() {
        return [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
    }
}
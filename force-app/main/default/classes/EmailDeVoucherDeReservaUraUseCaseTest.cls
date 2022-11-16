@isTest
public class EmailDeVoucherDeReservaUraUseCaseTest {

    @TestSetup
    public static void criarDados() {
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
    }

    @isTest
    public static void deveEnviarUmEmailPraCadaReservaConfirmadaTest() {
        Administracao_de_Assuntos__c assunto = criarAssuntoDeEmissaoDeVoucher();
        insert assunto;

        Test.startTest();
        EmailDeVoucherDeReservaUraUseCase.Retorno retorno = new EmailDeVoucherDeReservaUraUseCase(TestUtils.obterPrimeiraContaEncontrada().Id, obterProtocolo().Id).executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String texto = 'Vouchers enviados com sucesso!';

        System.assertEquals(true, retorno.sucesso, 'Deveria ser verdadeiro');
        System.assertEquals(2, retorno.vouchersEnviados.size(), 'A lista de vouchers enviados deveria ter 2 ids');
        System.assert(retorno.falha.isEmpty(), 'A lista de falha deveria ser vazia');
        System.assertEquals(texto, retorno.mensagem, 'A mensagem deveria ser essa');

        System.assertEquals(2, quantidadeDeEmailsEnviados, 'Deveria ter enviado dois emails');
    }

    @isTest
    public static void naoDeveTentarEnviarEmailCasoAReservaNaoEstejaConfirmadaTest() {
        Administracao_de_Assuntos__c assunto = criarAssuntoDeEmissaoDeVoucher();
        insert assunto;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        List<Resgate__c> reservas = TestUtils.obterTodasReservasEncontradas();
        Resgate__c reservaUtilizada = reservas.get(1);
        reservaUtilizada.Status__c = ResgatePickListsValues.UTILIZADO;
        update reservaUtilizada;

        Test.startTest();
        EmailDeVoucherDeReservaUraUseCase.Retorno retorno = new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        String texto = 'Voucher enviado com sucesso!';

        System.assertEquals(true, retorno.sucesso, 'Deveria ser verdadeiro');
        System.assertEquals(1, retorno.vouchersEnviados.size(), 'A lista de vouchers enviados deveria ter 1 id');
        System.assert(retorno.falha.isEmpty(), 'A lista de falha com sucesso deveria ser vazia');
        System.assertEquals(texto, retorno.mensagem, 'A mensagem deveria ser essa');

        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado somente um email');
    }

    @isTest
    public static void deveCriarCasoDentroDoProtocoloRecebidoAoEnviarVoucherTest() {
        Administracao_de_Assuntos__c assunto = criarAssuntoDeEmissaoDeVoucher();
        insert assunto;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Test.startTest();
        new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        Test.stopTest();

        Case caso = obterCasoDeEmissaoDeVoucher();

        System.assert(caso != null, 'Deveria ter gerado um caso');
        System.assertEquals('Baixa', caso.Priority);
        System.assertEquals('Finalizado', caso.Status);
        System.assertEquals('Solicitação', caso.Categoria__c);
        System.assertEquals('Receptivo', caso.Tipo_de_atendimento__c);
        System.assertEquals(conta.Id, caso.AccountId);
        System.assertEquals(CasePickListsValues.URA, caso.Origin);
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarAContaTest() {
        String idDeContaFalso = 'a1a040000014QfnAAF';

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(idDeContaFalso, obterProtocolo().Id).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.ContaNaoEncontradaException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'A conta `' + idDeContaFalso + '` não foi encontrada.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarOProtocoloTest() {
        String idDeProtocoloFalso = 'a1a040000014QfnAAF';

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(TestUtils.obterPrimeiraContaEncontrada().Id, idDeProtocoloFalso).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.ProtocoloNaoEncontradoException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'O protocolo `' + idDeProtocoloFalso + '` não foi encontrado.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoOEmailDaContaForNuloTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Email__c = null;
        update conta;

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.ContaSemEmailException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'O e-mail da conta está nulo.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarOContatoPrincipalDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        List<Resgate__c> reservas = TestUtils.obterTodasReservasEncontradas();
        delete reservas;

        Case caso = [SELECT Id FROM Case LIMIT 1];
        delete caso;

        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        delete contato;

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.ContatoNaoEncontradoException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'Não foi possível encontrar o contato principal da conta: `' + conta.Id + '`.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoQuandoNaoEncontrarReservasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        List<Resgate__c> reservas = TestUtils.obterTodasReservasEncontradas();
        delete reservas;

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.ResgateNaoEncontradoException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'Nenhum resgate foi encontrado para a conta informada.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarOAssuntoDeEmissaoDeVoucherTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        }
        catch (EmailDeVoucherDeReservaUraUseCase.AssuntoNaoEncontradoException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'Não foi possível encontrar o assunto de emissão de voucher.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveRetornarSucessoComoFalsoEOsIdsDosResgatesCasoNaoEnvieOEmailComSucessoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        List<Resgate__c> reservas = TestUtils.obterTodasReservasEncontradas();

        for(Resgate__c reserva : reservas) {
            reserva.Check_in__c = null;
        }
        update reservas;

        Test.startTest();
        EmailDeVoucherDeReservaUraUseCase.Retorno retorno = new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        List<Log__c> logs = obterLogsDeEmailsNaoEnviados();

        String texto = 'Ocorreu um erro no envio de 2 vouchers, verifique na lista de falha.';

        System.assertEquals(false, retorno.sucesso, 'Deveria ser falso');
        System.assertEquals(2, retorno.falha.size(), 'A lista de falha deveria ter 2 ids');
        System.assert(retorno.vouchersEnviados.isEmpty(), 'A lista de vouchers enviados com sucesso deveria ser vazia');
        System.assertEquals(texto, retorno.mensagem, 'A mensagem deveria ser essa');

        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');
        System.assertEquals(2, logs.size(), 'Deveria ter gerado 2 logs de email não enviado');
    }

    @isTest
    public static void deveEnviarOsVouchersQueForemPossiveisEGravarLogParaOsQueNaoForemEnviadosComSucessoTest() {
        Administracao_de_Assuntos__c assunto = criarAssuntoDeEmissaoDeVoucher();
        insert assunto;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        List<Resgate__c> reservas = TestUtils.obterTodasReservasEncontradas();

        Resgate__c primeiraReserva = reservas.get(0);
        primeiraReserva.Check_in__c = null;
        update primeiraReserva;

        Test.startTest();
        Integer quantidadeDeEmailsEnviados = 0;
        EmailDeVoucherDeReservaUraUseCase.Retorno retorno = new EmailDeVoucherDeReservaUraUseCase(conta.Id, obterProtocolo().Id).executar();
        quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        List<Log__c> logs = obterLogsDeEmailsNaoEnviados();

        String texto = 'Ocorreu um erro no envio do voucher, verifique na lista de falha.';

        System.assertEquals(false, retorno.sucesso, 'Deveria ser falso');
        System.assertEquals(1, retorno.falha.size(), 'A lista de falha deveria ter 1 id');
        System.assertEquals(1, retorno.vouchersEnviados.size(), 'A lista de vouchers enviados com sucesso deveria ter 1 id');
        System.assertEquals(texto, retorno.mensagem, 'A mensagem deveria ser essa');

        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado um email');
        System.assertEquals(1, logs.size(), 'Deveria ter gerado 1 log de email não enviado');
    }


    // métodos auxiliares
    private static Case obterCasoDeEmissaoDeVoucher() {
        return [SELECT Id, Priority, Status, Categoria__c, Tipo_de_atendimento__c, AccountId, Assunto__c, Protocolo__c, Origin
                FROM Case
                WHERE Assunto__r.Id_externo__c =: IdExternoDeAdministracaodeAssuntos.EMISSAO_DE_VOUCHER];
    }

    private static Protocolo__c obterProtocolo() {
        return [SELECT Id, Name FROM Protocolo__c LIMIT 1];
    }

    private static List<Log__c> obterLogsDeEmailsNaoEnviados() {
        return [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.ERRO_AO_ENVIAR_EMAIL];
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
}
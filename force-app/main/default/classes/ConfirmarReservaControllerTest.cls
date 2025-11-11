/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe de teste referente a ConfirmarReservaController
 * @Data: 23/08/2022
 */
@isTest
public class ConfirmarReservaControllerTest 
{
    @TestSetup
    static void criarDados()
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(false, direito);
        admAssunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA;
        insert admAssunto;

        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);
        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(true);
        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(true, cidade);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Minimo__c = 0;
        produto.Valor_Maximo__c = 9999;
        insert produto;

        Id catalogoPadraoId = Test.getStandardPricebookId();

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId);

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
        List<Asset> lstAtivos = TestUtils.criarListaDeAtivos(false, 5, conta, produto, assinatura);
        for (Asset ativo:lstAtivos) {
            ativo.Data_Validade_Fim__c = Date.Today().addDays(1);
        }

        insert lstAtivos;

        insert MarcarReservaOmnibeesCalloutFixtures.criarConfiguracaoCriarReservaDeHotelOmnibees();
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Empresa__c empresa = new Empresa__c(Name = 'ConsultaAdimplenciaDias', Valor__c = '3');
        insert empresa;        
    }

    static ConfirmarReservaController.EntradaDTO configurarEntradaDTO()
    {
        Id casoId = [SELECT Id FROM Case].Id;
        Administracao_Hotelaria__c admHotel = [SELECT Id_do_hotel_Omnibees__c FROM Administracao_Hotelaria__c 
                                               WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS];
        SBQQ__Subscription__c assinatura = [SELECT Id, Name FROM SBQQ__Subscription__c];

        ConfirmarReservaController.HospedesDTO hospedesDto = new ConfirmarReservaController.HospedesDTO();

        ConfirmarReservaController.HospedeDTO hospedeAdultoDto = new ConfirmarReservaController.HospedeDTO();
        hospedeAdultoDto.Name = 'Kratos';
        ConfirmarReservaController.HospedeDTO hospedeCriancaDto = new ConfirmarReservaController.HospedeDTO();
        hospedeCriancaDto.Name = 'Atreus';
        hospedeCriancaDto.Idade = 3;

        hospedesDto.hospedes = new List<ConfirmarReservaController.HospedeDTO> { hospedeAdultoDto,hospedeCriancaDto };
        
        ConfirmarReservaController.QuartosEscolhidosDTO quarto = new ConfirmarReservaController.QuartosEscolhidosDTO();
        quarto.idDaTarifa = 1234;
        quarto.idDoQuarto = 1234;
        quarto.quantidade = 1;

        ConfirmarReservaController.AssinaturaDTO assinaturaDTO = new ConfirmarReservaController.AssinaturaDTO();
        assinaturaDTO.diariasDisponiveis = 5;
        assinaturaDTO.diariasSelecionadas = 2;
        assinaturaDTO.nomeAssinatura = assinatura.Name;
        assinaturaDTO.idDaAssinatura = assinatura.Id;

        ConfirmarReservaController.EntradaDTO entrada = new ConfirmarReservaController.EntradaDTO();
        entrada.idDoCaso = casoId;
        entrada.codigoDoHotel = Integer.valueOf(admHotel.Id_do_hotel_Omnibees__c);
        entrada.dataDeCheckIn = Datetime.now().addDays(10).format('yyyy-MM-dd') + 'T';
        entrada.dataDeCheckOut = Datetime.now().addDays(20).format('yyyy-MM-dd') + 'T';
        entrada.horarioDeCheckIn = '02:00 PM';
        entrada.horarioDeCheckOut = '10:00 AM';
        entrada.quantidadeDeDiarias = 2;
        entrada.hospedesDosQuartos = new List<ConfirmarReservaController.HospedesDTO>{hospedesDto};
        entrada.quartosEscolhidos = new List<ConfirmarReservaController.QuartosEscolhidosDTO>{quarto};
        entrada.assinaturasAtivas = new List<ConfirmarReservaController.AssinaturaDTO>{assinaturaDTO};

        return entrada;
    } 

    @isTest
    static void testReservaEmProcessamentoSuccess() 
    {
        Id casoId = [SELECT Id FROM Case].Id;
        String retornoReserva;

        Test.startTest();
        retornoReserva = ConfirmarReservaController.reservaEmProcessamento(casoId, false, true);
        Test.stopTest();

        System.assertEquals(retornoReserva, 'SUCESSO', 'Mensagem diferente de SUCESSO');
    }

    @isTest
    static void testReservaEmProcessamentoError() 
    {
        Id casoId = [SELECT Id FROM Case].Id;
        Account conta = [SELECT Id, Marcacao_De_Reserva_Em_Processamento__c FROM Account LIMIT 1];
        conta.Marcacao_De_Reserva_Em_Processamento__c = true;
        update conta;

        String retornoReserva;

        Test.startTest();
        retornoReserva = ConfirmarReservaController.reservaEmProcessamento(casoId, false, true);
        Test.stopTest();

        System.assertEquals(retornoReserva, 'RESERVAEMPROCESSAMENTO', 'Mensagem diferente de RESERVAEMPROCESSAMENTO');
    }

    @isTest
    static void testReservaEmProcessamentoError2() 
    {
        String retornoReserva;

        Test.startTest();
        retornoReserva = ConfirmarReservaController.reservaEmProcessamento(UserInfo.getUserId(), false, true);
        Test.stopTest();

        System.assertEquals(retornoReserva, 'OUTROSERROS', 'Mensagem diferente de OUTROSERROS');
    }

    @isTest
    static void testValidarReservaAdimplencia() 
    {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        String retornoReserva;

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        ConfirmarReservaController.EntradaDTO entrada = configurarEntradaDTO();

        Test.startTest();
        retornoReserva = ConfirmarReservaController.validacaoReserva(entrada, false, Date.today());
        Test.stopTest();

        System.assertEquals('CLIENTEINADIMPLENTE', retornoReserva, 'Mensagem diferente de CLIENTEINADIMPLENTE');
    }

    @isTest
    static void testValidarReservaQuartoIndisponivel() 
    {
        String retornoReserva;
        Account conta = [SELECT Id,Id_Vindi__c FROM Account LIMIT 1];

        Test.setMock(HttpCalloutMock.class, MarcarReservaOmnibeesFacadeFixtures.criarMockDeSucesso(conta.Id_Vindi__c));

        ConfirmarReservaController.EntradaDTO entrada = configurarEntradaDTO();

        Test.startTest();
        retornoReserva = ConfirmarReservaController.validacaoReserva(entrada, false, Date.today());
        Test.stopTest();

        System.assertEquals('QUARTOINDISPONIVEL', retornoReserva, 'Mensagem diferente de QUARTOINDISPONIVEL');
    }

    @isTest
    static void testValidarReservaPortalUser() 
    {
        Contact contato = [SELECT Id, AccountId FROM Contact LIMIT 1];
        Account conta = [SELECT Id,Id_Vindi__c FROM Account LIMIT 1];
        User usuarioPortal = TestUtils.criarUsuarioPortal(conta, contato, true);

        String retornoReserva;

        Test.setMock(HttpCalloutMock.class, MarcarReservaOmnibeesFacadeFixtures.criarMockDeSucesso(conta.Id_Vindi__c));

        ConfirmarReservaController.EntradaDTO entrada = configurarEntradaDTO();

        Test.startTest();
        System.runAs(usuarioPortal)
        {
            system.debug(usuarioPortal);
            Id idDoCaso = ConfirmarReservaController.criarProtocoloECaso();
            entrada.idDoCaso = idDoCaso;
            retornoReserva = ConfirmarReservaController.validacaoReserva(entrada, true, Date.today());
        }
        Test.stopTest();

        System.assertEquals(retornoReserva, 'OUTROSERROS', 'Mensagem diferente de OUTROSERROS');
    }
}
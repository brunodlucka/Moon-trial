/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe de teste referente a AlterarDataReservaController
 * @Data: 14/10/2022
 */
@isTest
public class AlterarDataReservaControllerTest 
{
    @TestSetup
    public static void criarDados()
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Administracao_de_Assuntos__c assunto = criarAssunto();
        insert assunto;
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

        Resgate__c reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Check_in__c = Datetime.now().addDays(5);
        reserva.Check_out__c = Datetime.now().addDays(8);
        reserva.Valor__c = 30000;
        insert reserva;

        List<Asset> ativos = TestUtils.criarListaDeAtivos(false, 10, conta, produto, assinatura);
        Integer qtdAtivoResgate = 0;
        for(Asset ativo: ativos)
        {
            if(qtdAtivoResgate < 4)
            {
                ativo.Resgate__c = reserva.Id;
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                ativo.Data_Validade_Fim__c = Date.today().addDays(1);
                ativo.Data_de_Utilizacao__c = Date.today().addDays(5);
                qtdAtivoResgate++;
                continue;
            }
            break;
        }
        insert ativos;
        //Asset ativoDisponivel = TestUtils.criarAtivo();        

        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto.RoomId__c = 2892;
        insert quarto;        
        
        List<Hospede__c> hospedes = new List<Hospede__c>();
        Hospede__c hospede = TestUtils.criarHospedeDaReserva(false, reserva, quarto, conta.Name, HospedePickListsValues.ADULTO, null);
        hospede.Quarto__c = 1;
        hospedes.add(hospede);
        Hospede__c hospede2 = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Crianca1', HospedePickListsValues.CRIANCA, null);
        hospede2.Idade__c = 1;
        hospede2.Quarto__c = 1;
        hospedes.add(hospede2);
        insert hospedes;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';

        Request_Parameters__c request2 = DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();
        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'AlterarReservaDeHotelOmnibees';
        request3.Endpoint__c = '/api/Pull/SendHotelResModify';
        request3.Content_Type__c = 'application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 120000;
        request3.Named_Credential__c = 'Omnibees';

        Request_Parameters__c request4 = PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();

        insert new List<Request_Parameters__c>{request, request2, request3, request4};
        
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();
    }

    @isTest
    public static void verificarDisponilidadeTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();

        AlterarDataReservaController.EntradaDTO entrada = configurarEntrada();
        Test.startTest();
        AlterarDataReservaController.SaidaDTO saida = AlterarDataReservaController.verificarDisponilidade(entrada);
        Test.stopTest();

        System.debug('DEBUG LB >>>>>>> ' + [SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]);

        System.assert(String.isBlank(saida.msgErro), saida.msgErro);
    }

    @isTest
    public static void obterAssinaturasAtivasTest()
    {
        Account conta = [SELECT Id FROM Account LIMIT 1]; 
        Test.startTest();
        
        AlterarDataReservaController.SaidaDTO saida = AlterarDataReservaController.obterAssinaturasAtivas(conta.Id, Date.today());

        Test.stopTest();

        System.assert(String.isBlank(saida.msgErro), saida.msgErro);
    }    


    @isTest
    public static void executarTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarDataReservaController.EntradaDTO entrada = configurarEntrada();
        entrada.diferencaValorReserva = 20000;
        entrada.ativosDevolvidos = null;

        Test.startTest();
        AlterarDataReservaController.SaidaDTO saida = AlterarDataReservaController.obterAssinaturasAtivas(entrada.resgate.Conta__c, DateTime.now());
        System.debug('debug teste: ' + saida);
        System.debug('Debug teste lista: '+ saida.listaAssinaturas);
        entrada.listaAssinaturas = saida.listaAssinaturas;
        entrada.listaAssinaturas[0].diariasSelecionadas = 2;

        saida = AlterarDataReservaController.executar(entrada);

        Test.stopTest();

        System.assert(String.isBlank(saida.msgErro), saida.msgErro);
    }

    @isTest
    public static void executarFalhaTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarDataReservaController.EntradaDTO entrada = configurarEntrada();

        Test.startTest();
        AlterarDataReservaController.SaidaDTO saida = AlterarDataReservaController.obterAssinaturasAtivas(entrada.resgate.Conta__c, DateTime.now());
        saida = AlterarDataReservaController.executar(entrada);

        Test.stopTest();

        System.assert(String.isNotBlank(saida.msgErro), saida.msgErro);
    }
    
    @isTest
    public static void executarAtivosDevolvidosTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarDataReservaController.EntradaDTO entrada = configurarEntrada();
        entrada.diferencaValorReserva = -20000;

        Test.startTest();
        AlterarDataReservaController.SaidaDTO saida = AlterarDataReservaController.obterAssinaturasAtivas(entrada.resgate.Conta__c, DateTime.now());
        entrada.listaAssinaturas = saida.listaAssinaturas;
        entrada.listaAssinaturas[0].diariasSelecionadas = 0;
        entrada.ativosDevolvidos = new AssetRepository().obterDisponiveisPorAssinatura(new Set<Id>{entrada.listaAssinaturas[0].Id});

        saida = AlterarDataReservaController.executar(entrada);

        Test.stopTest();

        System.assert(String.isBlank(saida.msgErro), saida.msgErro);
    }

    //--------------------- métodos auxiliares ------------------------//

    static AlterarDataReservaController.EntradaDTO configurarEntrada()
    {
        AlterarDataReservaController.EntradaDTO entrada = new AlterarDataReservaController.EntradaDTO();
        entrada.resgate = TestUtils.obterPrimeiraReservaEncontrada();
        entrada.codigoDoHotel = 1749;
        entrada.dataDeCheckIn = Date.today().addDays(10);
        entrada.dataDeCheckOut = Date.today().addDays(15);
        entrada.numeroDaReserva = 'RES033182-1749';
        entrada.numeroDoQuarto = '1';
        entrada.hospedes = new HospedeRepository().obterPor(entrada.resgate.Id);
        return entrada;
    }

    static MultiHttpCalloutMock multiStaticMockResource()
    {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings', mockObterReserva);

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        StaticResourceCalloutMock mockDispHotel = new StaticResourceCalloutMock();
        mockDispHotel.setStaticResource('GetHotelAvailResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', mockDispHotel);

        // multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        StaticResourceCalloutMock mockHorarios = new StaticResourceCalloutMock();
        mockHorarios.setStaticResource('PesquisarHoteisOmnibeesSucesso');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', mockHorarios);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        return multiStaticMock;
    }

    private static Administracao_de_Assuntos__c criarAssunto()
    {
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
}
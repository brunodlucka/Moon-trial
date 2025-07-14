@isTest
public class ResgateRepositoryTest {
    @IsTest
    public static void deveObterResgatePeloId () {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();

        Resgate__c resgateObtido = resgateRepository.obterPorId(resgate.Id);
        List<Resgate__c> resgates = resgateRepository.obterResgateDeReservasMontrealPorId(resgate.Id);

        Test.stopTest();

        System.assertNotEquals(null, resgate, 'Deveria existir um resgate');
        System.assertNotEquals(null, resgates, 'Deveria existir um resgate');
    }

    @isTest
    public static void naoDeveObterResgatePeloId () {
        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();

        Resgate__c resgate = resgateRepository.obterPorId('a1b04000000Brx5AAC');

        Test.stopTest();

        System.assertEquals(null, resgate, 'Não deveria existir nenhum resgate');
    }

    @isTest
    public static void obterResgatesPorIdsTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Resgate__c resgate1 = TestUtils.criarResgate(true, conta, caso);
        Resgate__c resgate2 = TestUtils.criarResgate(true, conta, caso);

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();

        List<Resgate__c> resgates = resgateRepository.obterPorIds(new List<Id> {
            resgate1.Id, 
            resgate2.Id
        });
        
        Test.stopTest();

        System.assertEquals(2, resgates.size(), 'Deveria existir dois resgates');
    }

    @isTest
    public static void obterPorAccountId_Test() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert resgate;

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
            List<Resgate__c> resgateAccountId = resgateRepository.obterPorAccountId(conta.Id,new List<String>{ResgatePickListsValues.CONFIRMADO}, ResgateTipoDeRegistro.RESERVA);
            List<Resgate__c> resgateAccountIdSet = resgateRepository.obterResgateClubeMontrealConfirmada(new Set<Id>{conta.Id});
        Test.stopTest();

        System.assertEquals(1, resgateAccountId.size());
        System.assertEquals(1, resgateAccountIdSet.size());
    }
    
    @isTest
    public static void obterPorNumeroDaReservaTest() {
        String numeroDaReserva = 'RES051103-1059';

        Resgate__c reserva = criarReservaFactory();
        
        System.debug('reserva '+ reserva);

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
        Resgate__c resgateResponse = resgateRepository.obterPorNumeroDaReserva(numeroDaReserva);
        System.debug('resgateResponse '+ resgateResponse);
        Test.stopTest();

        System.assertEquals('RES051103-1059', resgateResponse.Numero_da_reserva__c);
    }
    
    @isTest
    public static void obterResgateDeReservasParaCriarPedidoSAPTest() {
        Empresa__c config = new Empresa__c();
        config.Name = 'DiasParaConsultarCheckOutReserva';
        config.Valor__c = '2';
        insert config;

        Resgate__c reserva = criarReservaFactory();
        
        ResgateRepository resgateRepository = new ResgateRepository();
        
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);

        Test.startTest();
        List<Resgate__c> resgateResponse = resgateRepository.obterResgateDeReservasMontreal(dataDeValidacao);
        System.debug('resgateResponse '+ resgateResponse);
        Test.stopTest();

        //System.assertEquals('RES051103-1059', resgateResponse.Numero_da_reserva__c);
    }
    
    @isTest
    public static void obterPorQueryDinamicaTest() {
        String queryDinamica = 'Numero_da_reserva__c =\'RES051103-1059\'';
        String [] campos = new List<String>();
        campos.add('Numero_da_reserva__c');

        Resgate__c reserva = criarReservaFactory();
        
        ResgateRepository resgateRepository = new ResgateRepository();
        
        Test.startTest();
        List<Resgate__c> resgateResponse = resgateRepository.obterPorQueryDinamica(campos, queryDinamica);
        System.debug('resgateResponse '+ resgateResponse);
        Test.stopTest();
        
        System.assertEquals('RES051103-1059', resgateResponse[0].Numero_da_reserva__c);
    }

    @isTest
    public static void obterUltimasReservasDaContaTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert resgate;

        List<Resgate__c> resgates = new ResgateRepository().obterUltimasReservasDaConta (
            conta.Id, 
            new List<String>{ResgatePickListsValues.CONFIRMADO},
            1
        );

        System.assertEquals(1, resgates.size());
    }

    @isTest
    public static void obterResgateDeReservasMontrealPorNumeroDaReservaTest() {
        Set<String> numeroDaReserva = new Set<String> {
            'RES051103-1059'
        };

        Resgate__c reserva = criarReservaFactory();

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
        List<Resgate__c> listResgates = resgateRepository.obterResgateDeReservasMontrealPorNumeroDaReserva(numeroDaReserva);
        Test.stopTest();

        System.assert(listResgates.size() > 0);
    }

    @isTest
    public static void obterResgateDeReservasMontrealParaGerarPedidoDeVendaTest() {
        Resgate__c reserva = criarReservaFactory();

        ResgateRepository resgateRepository = new ResgateRepository();        

        Test.startTest();
        List<Resgate__c> listResgates = resgateRepository.obterResgateDeReservasMontrealParaGerarPedidoDeVenda(new Set<Id> { reserva.Id });
        Test.stopTest();

        System.assert(listResgates.size() > 0);
    }

    @isTest
    public static void obterPorIdCasoAndCheckinAndCheckoutTest() {
        Resgate__c reserva = criarReservaFactory();

        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
        Resgate__c resgateRetornado = resgateRepository.obterPorIdCasoAndCheckinAndCheckout(reserva.Caso__c, Date.today(), Date.today());
        Test.stopTest();

        System.assertNotEquals(null, resgateRetornado);
    }

    @isTest
    public static void obterResgatesDeConversaoParaIntegracaoDePedidosTest() {
        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
        List<Resgate__c> resgates = resgateRepository.obterResgatesDeConversaoParaIntegracaoDePedidos();
        Test.stopTest();

        System.assert(resgates.isEmpty());
    }

    @isTest
    public static void obterResgatesDeRessarcimentoParaIntegracaoDePedidosTest() {
        ResgateRepository resgateRepository = new ResgateRepository();

        Test.startTest();
        List<Resgate__c> resgates = resgateRepository.obterResgatesDeRessarcimentoParaIntegracaoDePedidos();
        Test.stopTest();

        System.assert(resgates.isEmpty());
    }

    @isTest
    public static void obterDadosParaIntegracaoDeCartaExpiradaTest() {
        Resgate__c reserva = criarReservaFactory();

        ResgateRepository resgateRepository = new ResgateRepository();

        List<Id> resgatesIds = new List<Id>{reserva.Id};

        Test.startTest();
            List<Resgate__c> resgateRetornado = resgateRepository.obterDadosParaIntegracaoDeCartaExpirada(resgatesIds);
        Test.stopTest();

        System.assertNotEquals(null, resgateRetornado);
    }

    @isTest
    public static void obterPorNomeDoResgateTest() {
        Resgate__c reserva = criarReservaFactory();

        ResgateRepository resgateRepository = new ResgateRepository();

        Set<String> nomes = new Set<String>{reserva.Name};

        Test.startTest();
            List<Resgate__c> resgateRetornado = resgateRepository.obterPorNomeDoResgate(nomes);
        Test.stopTest();

        System.assertNotEquals(null, resgateRetornado);
    }

    @isTest 
    public static void obterResgatesComComplementoParaIntegracaoComSAPTest(){

        ResgateRepository resgateRepository = new ResgateRepository();
        Test.startTest();
            List<Resgate__c> listaResgatesComplemento = resgateRepository.obterResgatesComComplementoParaIntegracaoComSAP();
        Test.stopTest();
    }

    public static Resgate__c criarReservaFactory() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);

        return reserva;
    }
}
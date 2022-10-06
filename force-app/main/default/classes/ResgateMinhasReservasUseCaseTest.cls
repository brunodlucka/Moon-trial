@isTest
public class ResgateMinhasReservasUseCaseTest {
    @testSetup
    static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        
        reserva.Status__c = 'Utilizado';
        
        insert reserva;
    }
    
	@isTest
    public static void obterReservasPorMeioDoAccountIdRetornaReserva() {
        AccountRepository accountRepository = new AccountRepository();
        Account contaTeste = accountRepository.obterPeloCPF('47275101033');
        
        ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = new ResgateMinhasReservasUseCase();

        Test.startTest();
        	List<Resgate__c> resgateResponse = resgateMinhasReservasUseCase.minhasReservas(null, null, null, null, contaTeste.id);
        Test.stopTest();
        
        System.assertEquals('RES051103-1059', resgateResponse[0].Numero_da_reserva__c);
    }
    
    @isTest
    public static void adicionaNumeroDaReservaNaQueryRetornaReserva() {
        String numeroDaReserva = 'RES051103-1059';
        AccountRepository accountRepository = new AccountRepository();
        Account contaTeste = accountRepository.obterPeloCPF('47275101033');
        
        ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = new ResgateMinhasReservasUseCase();

        Test.startTest();
        	List<Resgate__c> resgateResponse = resgateMinhasReservasUseCase.minhasReservas(numeroDaReserva, null, null, null, contaTeste.id);
        Test.stopTest();
        
        System.assertEquals(numeroDaReserva, resgateResponse[0].Numero_da_reserva__c);
    }
    
    @isTest
    public static void adicionaStatusDaReservaNaQueryRetornaReserva() {
        String status = 'Utilizado';
        AccountRepository accountRepository = new AccountRepository();
        Account contaTeste = accountRepository.obterPeloCPF('47275101033');
        
        ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = new ResgateMinhasReservasUseCase();

        Test.startTest();
        	List<Resgate__c> resgateResponse = resgateMinhasReservasUseCase.minhasReservas(null, status, null, null, contaTeste.id);
        Test.stopTest();
        
        System.assertEquals('RES051103-1059', resgateResponse[0].Numero_da_reserva__c);
    }
    
    @isTest
    public static void adicionaDataInicioDaReservaNaQueryRetornaReserva() {
        String dataInicio = '2022-08-20';
        AccountRepository accountRepository = new AccountRepository();
        Account contaTeste = accountRepository.obterPeloCPF('47275101033');
        
        ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = new ResgateMinhasReservasUseCase();

        Test.startTest();
        	List<Resgate__c> resgateResponse = resgateMinhasReservasUseCase.minhasReservas(null, null, dataInicio, null, contaTeste.id);
        Test.stopTest();
        
        System.assertEquals('RES051103-1059', resgateResponse[0].Numero_da_reserva__c);
    }
    
    @isTest
    public static void adicionaRangeDoCheckinDaReservaNaQueryRetornaReserva() {
        String dataInicio = '2022-08-20';
        String dataFim = '2022-08-23';
        AccountRepository accountRepository = new AccountRepository();
        Account contaTeste = accountRepository.obterPeloCPF('47275101033');
        
        ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = new ResgateMinhasReservasUseCase();

        Test.startTest();
        	List<Resgate__c> resgateResponse = resgateMinhasReservasUseCase.minhasReservas(null, null, dataInicio, dataFim, contaTeste.id);
        Test.stopTest();
        
        System.assertEquals('RES051103-1059', resgateResponse[0].Numero_da_reserva__c);
    }
}
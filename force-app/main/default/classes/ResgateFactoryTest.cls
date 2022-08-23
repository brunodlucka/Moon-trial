@IsTest
public class ResgateFactoryTest {
    @IsTest
    static void deveCriarResgateComDadosValidos () {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Decimal valorInicial = 128.00;

        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, valorInicial);

        carta.Conta__c = conta.Id;

        insert carta;

        Test.startTest();

        Resgate__c resgate = new ResgateFactory().criarResgate(carta);

        Test.stopTest();
        
        System.assertEquals(resgate.Conta__c, carta.Conta__c);
    }

    @IsTest
    public static void deveCriarResgateComDadosValidosUtilizandoEntrada () {
        ResgateFactory.CriarResgateInput entradaCriarResgate = new ResgateFactory.CriarResgateInput();
        
        entradaCriarResgate.definirStatusComoConfirmado();
        entradaCriarResgate.definirTipoDeRegistroComoResgate();

        entradaCriarResgate.definirIdDoCaso('50004000008tpHvAAI');
        entradaCriarResgate.definirIdDaConta('00104000017ivPJAAY');
        entradaCriarResgate.definirNumeroDaReserva('RES769394-1305');

        ResgateFactory resgateFactory = new ResgateFactory();

        Resgate__c resgate = resgateFactory.criarResgate(entradaCriarResgate);

        System.assertEquals('Confirmado', resgate.Status__c);
        System.assertEquals('50004000008tpHvAAI', resgate.Caso__c);
        System.assertEquals('00104000017ivPJAAY', resgate.Conta__c);
        System.assertEquals('RES769394-1305', resgate.Numero_da_reserva__c);

        Id idDoTipoDeRegistro = Schema.SObjectType.Resgate__c.getRecordTypeInfosByDeveloperName()
            .get('Reserva_Clube_Montreal')
            .getRecordTypeId();

        System.assertEquals(idDoTipoDeRegistro, resgate.RecordTypeId);
    }

    @IsTest
    public static void deveCriarItemDeResgateComDadosValidos () {
        ResgateFactory.CriarItemDeResgateInput entradaCriarItemDeResgate = new ResgateFactory.CriarItemDeResgateInput();
        
        entradaCriarItemDeResgate.definirItemComoHospedagem();
        entradaCriarItemDeResgate.definirTipoDeRegistroComoHotelReservaClubeMontreal();

        Date dataDeCheckIn = Date.today().addDays(3);
        Date dataDeCheckOut = Date.today().addDays(7);

        entradaCriarItemDeResgate.definirIdDoResgate('a1b04000000Brx5AAC');
        entradaCriarItemDeResgate.definirIdDaAdministracaoHotelaria('a2a04000000WkCgAAK');
        entradaCriarItemDeResgate.definirDataDeCheckIn(dataDeCheckIn);
        entradaCriarItemDeResgate.definirDataDeCheckOut(dataDeCheckOut);

        ResgateFactory resgateFactory = new ResgateFactory();

        Item_de_Resgate__c itemDeResgate = resgateFactory.criarItemDeResgate(entradaCriarItemDeResgate);

        System.assertEquals('a1b04000000Brx5AAC', itemDeResgate.Resgate__c);
        System.assertEquals('a2a04000000WkCgAAK', itemDeResgate.Administracao_Hotelaria__c);
        System.assertEquals('Hospedagem', itemDeResgate.Item__c);

        System.assertEquals(dataDeCheckIn, itemDeResgate.Check_in__c);
        System.assertEquals(dataDeCheckOut, itemDeResgate.Check_out__c);

        Id idDoTipoDeRegistro = Schema.SObjectType.Item_de_Resgate__c.getRecordTypeInfosByDeveloperName()
            .get('Hotel_Reserva_Clube_Montreal')
            .getRecordTypeId();

        System.assertEquals(idDoTipoDeRegistro, itemDeResgate.RecordTypeId);
    }
}
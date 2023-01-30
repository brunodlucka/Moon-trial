@IsTest
public class ResgateFactoryTest 
{
    @TestSetup
    public static void criarDados() 
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Decimal valorInicial = 128.00;

        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 128.00);

        carta.Conta__c = conta.Id;

        insert carta;

        Resgate__c resgate = new ResgateFactory().criarResgate(carta);
        insert resgate;
    }

    @IsTest
    public static void deveCriarResgateComDadosValidosUtilizandoEntrada() 
    {
        ResgateFactory.CriarResgateInput entradaCriarResgate = new ResgateFactory.CriarResgateInput();
        Account conta = [SELECT Id FROM Account LIMIT 1];
        Case caso = [SELECT Id FROM Case LIMIT 1];
        Resgate__c resgateAnterior = [SELECT Id FROM Resgate__c LIMIT 1];
        Id idDoTipoDeRegistro = Schema.SObjectType.Resgate__c.getRecordTypeInfosByDeveloperName().get('Reserva_Clube_Montreal') .getRecordTypeId();
        
        entradaCriarResgate.definirStatusComoConfirmado();
        entradaCriarResgate.definirTipoDeRegistroComoResgate();

        entradaCriarResgate.definirIdDoCaso(caso.Id);
        entradaCriarResgate.definirIdDaConta(conta.Id);
        entradaCriarResgate.definirNumeroDaReserva('RES769394-1305');
        entradaCriarResgate.definirValorDaReserva(123);
        entradaCriarResgate.definirPontuacaoDaReserva(123);
        entradaCriarResgate.definirUniqueID('1234');
        entradaCriarResgate.definirCodigoHotel(1698);
        entradaCriarResgate.definirQuantidadeCiclosDescontados(2);
        entradaCriarResgate.definirTipoDeRegistro(idDoTipoDeRegistro);
        entradaCriarResgate.definirDataCancelamentoGratis(Date.newInstance(2023, 01, 27));
        entradaCriarResgate.definirDataDeCheckIn(Date.newInstance(2023, 01, 27), '14:00 PM');
        entradaCriarResgate.definirDataDeCheckOut(Date.newInstance(2023, 01, 30), '12:00 PM');
        entradaCriarResgate.definirValor(1000);
       
        ResgateFactory resgateFactory = new ResgateFactory();

        Test.startTest();
        Resgate__c resgate = resgateFactory.criarResgate(entradaCriarResgate);
        insert resgate;
        Test.stopTest();

        System.assertEquals('Confirmado', resgate.Status__c, 'Status diferente de confirmado');
        System.assertEquals(caso.Id, resgate.Caso__c, 'Id diferente do objeto resgate');
        System.assertEquals(conta.Id, resgate.Conta__c, 'Id diferente do objeto resgate');

        System.assertEquals(idDoTipoDeRegistro, resgate.RecordTypeId, 'Id diferente do tipo de registro Reserva_Clube_Montreal');
    }

    @IsTest
    public static void deveCriarItemDeResgateComDadosValidos () 
    {
        ResgateFactory.CriarItemDeResgateInput entradaCriarItemDeResgate = new ResgateFactory.CriarItemDeResgateInput();
        Resgate__c resgateAnterior = [SELECT Id FROM Resgate__c LIMIT 1];

        entradaCriarItemDeResgate.definirItemComoHospedagem();
        entradaCriarItemDeResgate.definirTipoDeRegistroComoHotelReservaClubeMontreal();
        entradaCriarItemDeResgate.definirIdDoResgate(resgateAnterior.Id);
        entradaCriarItemDeResgate.definirNomeDoQuarto('1');
        entradaCriarItemDeResgate.definirDescricaoDoQuarto('TESTE');
        entradaCriarItemDeResgate.definirPoliticaDeCancelamento('TESTE');
        entradaCriarItemDeResgate.definirRegimeDeAlimentacao('TESTE');
        entradaCriarItemDeResgate.definirQuantidadeQuartos(1);
        entradaCriarItemDeResgate.definirRoomId(12345);
        entradaCriarItemDeResgate.obterQuantidadeQuartos();        

        ResgateFactory resgateFactory = new ResgateFactory();

        Test.startTest();
        List<Item_de_Resgate__c> itemDeResgate = resgateFactory.criarItemDeResgate(new List<ResgateFactory.CriarItemDeResgateInput>{entradaCriarItemDeResgate});
        Test.stopTest();        

        System.assertEquals('Hospedagem', itemDeResgate[0].Item__c, 'Id diferente do objeto resgate');

        Id idDoTipoDeRegistro = Schema.SObjectType.Item_de_Resgate__c.getRecordTypeInfosByDeveloperName().get('Hotel_Reserva_Clube_Montreal').getRecordTypeId();

        System.assertEquals(idDoTipoDeRegistro, itemDeResgate[0].RecordTypeId, 'Id diferente do tipo de registro Reserva_Clube_Montreal');
    }

    @isTest
    public static void convertDatetimeTest() {
        Datetime dt = ResgateFactory.convertDatetime(Date.newInstance(2023, 01, 27), '12:00 PM');
        System.assertEquals(Datetime.newInstance(2023, 01, 27, 12, 0, 0), dt);

        Datetime dt2 = ResgateFactory.convertDatetime(Date.newInstance(2023, 01, 27), '12:00 AM');
        System.assertEquals(Datetime.newInstance(2023, 01, 27, 0, 0, 0), dt2);

        Datetime dt3 = ResgateFactory.convertDatetime(Date.newInstance(2023, 01, 27), '05:00 AM');
        System.assertEquals(Datetime.newInstance(2023, 01, 27, 5, 0, 0), dt3);

        Datetime dt4 = ResgateFactory.convertDatetime(Date.newInstance(2023, 01, 27), '05:00 PM');
        System.assertEquals(Datetime.newInstance(2023, 01, 27, 17, 0, 0), dt4);
    }
}
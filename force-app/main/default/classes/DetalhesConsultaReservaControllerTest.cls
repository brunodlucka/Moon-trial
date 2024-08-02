@isTest
public class DetalhesConsultaReservaControllerTest {
    public static final String ID_VINDI_FICTICIO = '172758';
    @TestSetup
    public static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId);

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.IdVindi__c = ID_VINDI_FICTICIO;
        insert produto;

        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);
        //Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, reserva);
        //
        List<Asset> assets = new List<Asset>{
            	new Asset(AccountId = conta.id, Resgate__c = reserva.Id, Name = 'Diaria', Status = AssetPickListsValues.RESERVADO, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAtual.id),  
          		new Asset(AccountId = conta.id, Resgate__c = reserva.Id, Name = 'Diaria2', Status = AssetPickListsValues.RESERVADO, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAtual.id),
           		new Asset(AccountId = conta.id, Resgate__c = reserva.Id, Name = 'Diaria3', Status = AssetPickListsValues.RESERVADO, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAtual.id),
                new Asset(AccountId = conta.id, Resgate__c = reserva.Id, Name = 'Diaria4', Status = AssetPickListsValues.RESERVADO, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAtual.id)
        };
        insert assets;

        List<Item_de_resgate__c> listaItemResgate = new List<Item_de_resgate__c>();
        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto.RoomId__c = 2892;
        //quarto.QuantidadeDeQuartos__c = 1;
        listaItemResgate.add(quarto);
        
        Item_de_resgate__c quarto2 = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto2.RoomId__c = 2893;
        //quarto2.QuantidadeDeQuartos__c = 1;
        listaItemResgate.add(quarto2);
        
        Item_de_resgate__c quarto3 = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto3.RoomId__c = 2895;
        quarto3.QuantidadeDeQuartos__c = 1;
        listaItemResgate.add(quarto3);
        insert listaItemResgate;
        
        List<Hospede__c> hospedes = new List<Hospede__c>();
        Hospede__c hospede = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Hospede1', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede);
        Hospede__c hospede2 = TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Hospede2', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede2);
        Hospede__c hospede3 = TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Hospede3', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede3);
        insert hospedes;
    }

    @isTest
    public static void gerarVoucherComSucessoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        String base64 = DetalhesConsultaReservaController.gerarVoucherEmBase64(reserva.Numero_da_reserva__c);
        System.assertEquals('RmFrZQ==', base64, 'Deveria ter montado essa string');
    }

    @isTest
    public static void gerarVoucherDocumentTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        Test.startTest();
            String linkURL = DetalhesConsultaReservaController.gerarVoucherDocument(reserva.Id, reserva.Numero_da_reserva__c);
        Test.stopTest();
        System.assertEquals(linkURL != null, true, 'Deveria retornar link');
    }

    @isTest
    public static void cenarioExececaoAoGerarVoucher() {
        String base64 = DetalhesConsultaReservaController.gerarVoucherEmBase64(null);

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assertEquals(DetalhesConsultaReservaController.EXCECAO, base64, 'Deveria ter retornado a palavra excecao');
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
    
    @isTest
    public static void obterDetalhesDaReservaSucessoTest() {
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        String numeroReserva = null;

        Test.startTest();
        DetalhesConsultaReservaController.Output output =  DetalhesConsultaReservaController.obter(resgate.id,numeroReserva);
        Test.stopTest();
        System.assertEquals('20/08/2022', output.checkIn);
        System.assertEquals('23/08/2022', output.checkOut);
        System.debug('20/08/2022' + output.resgate);
		System.debug('23/08/2022' + output.hospedes);
        System.debug('OUTPUT.itensDeResgate EDU ' + output.itensDeResgate);
        System.debug('OUTPUT.dadosDiaria EDU ' + output.dadosDiaria);
        System.debug('OUTPUT.quartosSelecionados EDU ' + output.quartosSelecionados);
    }
}
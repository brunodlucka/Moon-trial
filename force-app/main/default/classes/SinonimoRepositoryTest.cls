@isTest
public class SinonimoRepositoryTest {

    static void makeData(){
        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(true, admHotelaria.Id);
    }

    @isTest
    public static void obterPorAdministracaoHotelariaIdsTest() {
        makeData();

        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Test.startTest();
        List<Sinonimo__c> sinonimos = new SinonimoRepository().obterPor(new List<Id>{admHotelaria.Id});
        Test.stopTest();

        System.assert(!sinonimos.isEmpty(), 'Deveria haver ao menos um sinônimo');
    }

    @isTest
    public static void retornoVazioTest() {
        makeData();

        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];
        Sinonimo__c sinonimo = [SELECT Id, Name, Administracao_Hotelaria__c FROM Sinonimo__c];
        delete sinonimo;

        Test.startTest();
        List<Sinonimo__c> sinonimos = new SinonimoRepository().obterPor(new List<Id>{admHotelaria.Id});
        Test.stopTest();

        System.assert(sinonimos.isEmpty(), 'Não deveria haver nenhum sinônimo');
    }

    @isTest
    public static void obterSinonimosPrincipaisPorAdministracaoHotelariaIdsTest() {
        makeData();

        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        sinonimo.Sinonimo_principal__c = false;
        sinonimo.Name = 'São Paulo';
        insert sinonimo;

        Test.startTest();
        List<Sinonimo__c> sinonimosPrincipais = new SinonimoRepository().obterSinonimosPrincipaisPor(new List<Id>{admHotelaria.Id});
        Test.stopTest();

        System.assert(sinonimosPrincipais.size() == 1, 'Deveria haver apenas um sinônimo pois o que foi criado acima não é um sinonimo principal');
    }

    @isTest
    public static void obterSinonimosPrincipaisPorAdministracaoHotelariaNameTest() {
        makeData();

        Administracao_Hotelaria__c admHotelaria = [ SELECT 
        Id, 
        Name,
        Id_da_cidade_Omnibees__c,
        Id_do_estado_Omnibees__c,
        Id_do_pais_Omnibees__c,
        Id_do_hotel_Omnibees__c,
        Localizacao__r.Id_da_cidade_Omnibees__c,
        Localizacao__r.Id_do_estado_Omnibees__c,
        Localizacao__r.Id_do_pais_Omnibees__c,
        RecordType.Name,
        RecordTypeId 
        FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        sinonimo.Sinonimo_principal__c = false;
        sinonimo.Name = 'São Paulo';
        insert sinonimo;

        Test.startTest();
        List<Sinonimo__c> sinonimosPrincipais = new SinonimoRepository().obterSinonimosPrincipaisPor('São');
        Test.stopTest();

        System.assert(sinonimosPrincipais.size() == 1, 'Deveria haver apenas um sinônimo pois o que foi criado acima não é um sinonimo principal');
    }

    @isTest 
    public static void testarOperacoesDMLInsertUpdateObjetoTest() {
        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        
        SinonimoRepository repo = new SinonimoRepository();

        sinonimo = (Sinonimo__c)repo.cadastrar(sinonimo);
        sinonimo.Name = 'Testando limite de caracteres do campo name; Testando limite de caracteres do campo name;';
        sinonimo = (Sinonimo__c)repo.atualizar(sinonimo);

        sinonimo = repo.obterPor(new List<Id>{admHotelaria.Id}).get(0);

        System.assertEquals(80, sinonimo.Name.length());
    }

    @isTest 
    public static void testarOperacoesDMLInsertUpdateListTest() {
        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        
        SinonimoRepository repo = new SinonimoRepository();

        List<Sinonimo__c> sinonimos = (List<Sinonimo__c>)repo.cadastrar(new List<Sinonimo__c>{sinonimo});
        sinonimo = sinonimos.get(0);

        sinonimo.Name = 'Testando limite de caracteres do campo name; Testando limite de caracteres do campo name;';
        repo.atualizar(new List<Sinonimo__c>{sinonimo});

        sinonimo = repo.obterPor(new List<Id>{admHotelaria.Id}).get(0);

        System.assertEquals(80, sinonimo.Name.length());
    }

}
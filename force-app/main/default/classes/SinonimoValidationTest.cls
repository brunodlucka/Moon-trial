@isTest
public class SinonimoValidationTest {

    @TestSetup
    public static void criarDadosTest() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Sinonimo_Trigger__c = true;
        upsert checkBoxTrigger;

        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(true, admHotelaria.Id);
    }

    @isTest
    public static void deletarUltimoSinonimoDaAdmHotelariaTest() {
        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];
        Sinonimo__c sinonimo = [SELECT Id, Name, Administracao_Hotelaria__c FROM Sinonimo__c];

        try {
            delete sinonimo;
        } catch (Exception e) {
            System.Assert(e.getMessage().contains(SinonimoValidation.MSG_ERRO), 'Deveria impedir a exclusão e exibir esta mensagem');
        }
    }

    @isTest
    public static void deletarSinonimoQueNaoSejaOUltimoDevePermitirAExclusaoTest() {
        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        sinonimo.Name = 'São Paulo';
        sinonimo.Sinonimo_principal__c = false;
        insert sinonimo;

        delete sinonimo;

        List<Sinonimo__c> sinonimos = [SELECT Id, Name, Administracao_Hotelaria__c FROM Sinonimo__c];

        System.assertEquals(1, sinonimos.size(), 'Deveria haver apenas um sinônimo');
    }

    @isTest
    public static void validarDuplicidadeDeSinonimoPrincipalTest() {
        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        sinonimo.Sinonimo_principal__c = true;

         try {
            insert sinonimo;
            System.Assert(false, 'Deveria impedir a criação');
        } catch (Exception e) {
            System.Assert(true);
        }
    }

    @isTest
    public static void massTest() {
        Administracao_Hotelaria__c admHotelaria2 = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelaria2.Cidade_Omnibees__c = 'Rio de Janeiro';
        admHotelaria2.Id_da_cidade_Omnibees__c = '123457';
        admHotelaria2.Id_do_estado_Omnibees__c = '78911';
        admHotelaria2.Id_do_pais_Omnibees__c = '40';

        Administracao_Hotelaria__c admHotelaria3 = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelaria3.Cidade_Omnibees__c = 'Minas Gerais';
        admHotelaria3.Id_da_cidade_Omnibees__c = '123458';
        admHotelaria3.Id_do_estado_Omnibees__c = '78912';
        admHotelaria3.Id_do_pais_Omnibees__c = '40';

        insert new List<Administracao_Hotelaria__c>{admHotelaria2, admHotelaria3};

        List<Sinonimo__c> sinonimos = new List<Sinonimo__c>();

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria2.Id);
        sinonimo.Sinonimo_principal__c = true;
        sinonimo.Name = admHotelaria2.Cidade_Omnibees__c;
        sinonimos.add(sinonimo);

        sinonimo = TestUtils.criarSinonimo(false, admHotelaria3.Id);
        sinonimo.Sinonimo_principal__c = true;
        sinonimo.Name = admHotelaria3.Cidade_Omnibees__c;
        sinonimos.add(sinonimo);

        for(Integer i=0; i<100; i++) {
            sinonimo = TestUtils.criarSinonimo(false, admHotelaria2.Id);
            sinonimo.Sinonimo_principal__c = false;
            sinonimo.name = admHotelaria2.Cidade_Omnibees__c + i;
            sinonimos.add(sinonimo);
        }

        for(Integer i=0; i<100; i++) {
            sinonimo = TestUtils.criarSinonimo(false, admHotelaria3.Id);
            sinonimo.Sinonimo_principal__c = false;
            sinonimo.Name = admHotelaria3.Cidade_Omnibees__c + i;
            sinonimos.add(sinonimo);
        }

        insert sinonimos;

        sinonimos = [SELECT Id, Name, Administracao_Hotelaria__c, Sinonimo_Principal__c FROM Sinonimo__c];

        System.assert(sinonimos.size() == 203, 'Deveria haver 203 sinônimos');
    }
}
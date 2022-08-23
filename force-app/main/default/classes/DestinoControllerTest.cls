@isTest
public class DestinoControllerTest {

    @TestSetup
    public static void criarDadosTest(){
        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(false);
        insert admHotelaria;
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(true, admHotelaria.Id);
    }


    @isTest
    public static void consultarDestinosTest(){
        
        Test.startTest();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = DestinoController.consultarDestinos('sao');
        Test.stopTest();
        
        
        System.assert(retorno.destinos != null, 'Nãp deveria o retorno de destino estar nulo');
        System.assert(retorno.destinos.size() >0 != null, 'Deveria ao menos ter um retorno de destino');
    }
}
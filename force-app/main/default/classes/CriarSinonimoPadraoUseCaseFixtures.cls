@IsTest
public class CriarSinonimoPadraoUseCaseFixtures {
    public static Sinonimo__c criarSinonimo (String nome, Id idDaAdministracaoHotelaria) {
        Sinonimo__c sinonimo = new Sinonimo__c();

        sinonimo.Ativo__c = true;

        sinonimo.Name = nome;     
        sinonimo.Administracao_Hotelaria__c = idDaAdministracaoHotelaria;
        
        return sinonimo;
    }
}
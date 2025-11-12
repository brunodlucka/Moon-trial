@isTest
public class CupomRepositoryTest {
    
    @isTest
    public static void deveRetornarOCupomPeloIdTest() {
        Cupom__c cupom = new Cupom__c();
        cupom.Qntde_desconto__c = 10;
        insert cupom;

        CupomRepository repo = new CupomRepository();

        Test.startTest();
        Cupom__c cupomRetornado = repo.obterCupomPorId(cupom.Id);
        Test.stopTest();

        Assert.isNotNull(cupomRetornado);
    }
    
}
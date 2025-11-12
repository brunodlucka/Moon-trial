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

        @isTest
        public static void deveRetornarCupomPorNomeTest() {
            Cupom__c cupom = new Cupom__c();
            cupom.Name = 'CUPOM_TESTE';
            cupom.Qntde_desconto__c = 20;
            insert cupom;

            Test.startTest();
            List<Cupom__c> cupons = CupomRepository.obterCupomPorNome('CUPOM_TESTE');
            Test.stopTest();

            Assert.isTrue(cupons.size() > 0);
            Assert.areEqual('CUPOM_TESTE', cupons[0].Name);
        }
}
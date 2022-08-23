@isTest
public class PricebookRepositoryTest {

    @isTest
    public static void obterPricebookPadraoTest() {
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;

        standardPricebook = new PricebookRepository().obterPricebookPadrao();

        System.assert(standardPricebook != null, 'Deveria existir um pricebook padrão');
    }
}
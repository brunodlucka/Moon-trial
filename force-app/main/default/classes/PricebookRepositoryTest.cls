@isTest
public class PricebookRepositoryTest {

    @isTest
    public static void obterPricebookPadraoTest() {
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;

        standardPricebook = new PricebookRepository().obterPricebookPadrao();

        System.assert(standardPricebook != null, 'Deveria existir um pricebook padrão');
    }

    @isTest
    public static void obterPricebookDeRenovacaoTest() {
        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        catalogoRenovacao = new PricebookRepository().obterPricebookDeRenovacao();

        System.assert(catalogoRenovacao != null, 'Deveria existir um pricebook de renovação');
    }
}
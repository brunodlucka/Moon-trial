@isTest
public class QuotePickListsValuesTest {
	@isTest
    public static void acertarConstantesTest() {
        System.assertEquals('Approved', QuotePickListsValues.APROVADA);
        System.assertEquals('Draft', QuotePickListsValues.DRAFT);
        System.assertEquals('Adição de Diárias',QuotePickListsValues.ADICAO_DIARIAS);
        System.assertEquals('Adesão',QuotePickListsValues.ADESAO);
        System.assertEquals('Migração',QuotePickListsValues.MIGRACAO);
        System.assertEquals('Mensal',QuotePickListsValues.MENSAL);
        System.assertEquals('Redução',QuotePickListsValues.REDUCAO);
    }
}
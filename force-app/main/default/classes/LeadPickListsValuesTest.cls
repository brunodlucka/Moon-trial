@isTest
public class LeadPickListsValuesTest {
    
    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals('Fechado - Não Convertido', LeadPickListsValues.STATUS_FECHADO_NAO_CONVERTIDO);
        System.assertEquals('Fechado - Convertido', LeadPickListsValues.STATUS_FECHADO_CONVERTIDO);
        System.assertEquals('Aberto', LeadPickListsValues.STATUS_ABERTO);
        System.assertEquals('Oportunidade criada pelo site', LeadPickListsValues.MOTIVO_INSUCESSO_OPORTUNIDADE_CRIADA_SITE);
    }
}
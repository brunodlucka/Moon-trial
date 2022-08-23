@isTest
public class ContratoFilhoPickListsValuesTest {

    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals(ContratoFilhoPickListsValues.ATIVO, 'Draft');  // O nome de API para o Status Ativo é o Status Padrão 'Draft'. "Ativo" é apenas uma tradução
        System.assertEquals(ContratoFilhoPickListsValues.INATIVO, 'Inativo');
        System.assertEquals(ContratoFilhoPickListsValues.CANCELADO, 'Cancelado');
    }
}
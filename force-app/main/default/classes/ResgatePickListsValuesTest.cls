@IsTest
public class ResgatePickListsValuesTest {
    @IsTest
    public static void deveConterDadosValidos () {
        System.assertEquals('Novo', ResgatePickListsValues.NOVO);
        System.assertEquals('Confirmado', ResgatePickListsValues.CONFIRMADO);
        System.assertEquals('Concluído', ResgatePickListsValues.CONCLUIDO);
        System.assertEquals('Cancelado', ResgatePickListsValues.CANCELADO);
        System.assertEquals('Aguardando pagamento', ResgatePickListsValues.AGUARDANDO_PAGAMENTO);
        System.assertEquals('Reserva Clube Montreal', ResgatePickListsValues.RESERVA_CLUBE_MONTREAL);
        System.assertEquals('Utilizado', ResgatePickListsValues.UTILIZADO);
        System.assertEquals('Perdão de noshow - Devolvido integral', ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL);
        System.assertEquals('Perdão de noshow - Devolvido parcial', ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL);
    }
}
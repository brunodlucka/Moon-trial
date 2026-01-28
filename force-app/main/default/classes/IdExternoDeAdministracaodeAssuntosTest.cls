@isTest
public class IdExternoDeAdministracaodeAssuntosTest {

	@isTest
    public static void acertarConstantesTest() {
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA, 'AS-0021');
		System.assertEquals(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA, 'AS-0017');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.EMISSAO_DE_BOLETO, 'AS-0031');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.REDEFINICAO_DE_SENHA, 'AS-0041');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.EMISSAO_DE_VOUCHER, 'AS-0080');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.ADICIONAR_OU_ALTERAR_HOSPEDES, 'AS-0013');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.ALTERAR_PERIODO_DA_RESERVA, 'AS-0006');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.DESCONTO_DE_RETENCAO, 'AS-0091');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.ADICAO_DIARIAS, 'AS-0002');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.REDUCAO_DE_DIARIAS, 'AS-0009');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.DOWNGRADE_PLANO, 'AS-0004');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.MIGRACAO_PLANO, 'AS-0101');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.REVISAO_NO_SHOW, 'AS-0026');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_PLANO, 'AS-0018');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_INVOLUNTARIO_PLANO, 'AS-0089');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.BONIFICACAO_DIARIAS, 'AS-0100');
        System.assertEquals(IdExternoDeAdministracaodeAssuntos.CONGELAMENTO, 'AS-0090');
    }
}
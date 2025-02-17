@isTest
public class CasePickListsValuesTest {
    @isTest
    public static void deveConterConstantesValidas () {
        System.assertEquals(CasePickListsValues.ATIVO, 'Ativo');
        System.assertEquals(CasePickListsValues.RECEPTIVO, 'Receptivo');
        System.assertEquals(CasePickListsValues.PRIMEIRO_NIVEL, '1º Nível');
        System.assertEquals(CasePickListsValues.SEGUNDO_NIVEL, '2º Nível');
        System.assertEquals(CasePickListsValues.AUTOMATICO, 'Automático');
        System.assertEquals(CasePickListsValues.NOVO, 'Novo');
        System.assertEquals(CasePickListsValues.FINALIZADO, 'Finalizado');
        System.assertEquals(CasePickListsValues.EM_ANDAMENTO, 'Em andamento');
        System.assertEquals(CasePickListsValues.CANCELAMENTO_CREDITO, 'Cancelamento voluntário crédito');
        System.assertEquals(CasePickListsValues.CANCELAMENTO_DEBITO, 'Cancelamento voluntário débito');
        System.assertEquals(CasePickListsValues.CANCELAMENTO_QUITADO, 'Cancelamento voluntário quitado');
        System.assertEquals(CasePickListsValues.AUTOMACAO, 'Automação');
        System.assertEquals(CasePickListsValues.SOLICITACAO, 'Solicitação');
        System.assertEquals(CasePickListsValues.SAC, 'SAC');
        System.assertEquals(CasePickListsValues.PRIORIDADE_ALTA, 'Alta');
        System.assertEquals(CasePickListsValues.PRIORIDADE_MEDIA, 'Média');
        System.assertEquals(CasePickListsValues.PRIORIDADE_BAIXA, 'Baixa');
        System.assertEquals(CasePickListsValues.CLIENTE_INADIMPLENTE_EM_4_PARCELAS, 'Cliente inadimplente em 4 parcelas');
        System.assertEquals(CasePickListsValues.PARCIAL, 'Parcial');
        System.assertEquals(CasePickListsValues.TOTAL, 'Total');
        System.assertEquals(CasePickListsValues.URA, 'URA');
        System.assertEquals(CasePickListsValues.WEB, 'Web');
        System.assertEquals(CasePickListsValues.AGUARDANDO_APROVACAO, 'Aguardando aprovação');
        System.assertEquals(CasePickListsValues.PORTAL_CLIENTE, 'Portal do Cliente');
        System.assertEquals(CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS, 'Desistência dentro 7 dias');
        System.assertEquals(CasePickListsValues.AUTORIZADO_HOTEL, 'Autorizado pelo hotel');
        System.assertEquals(CasePickListsValues.AUTORIZADO_GESTOR, 'Autorizado pelo gestor');
    }
}
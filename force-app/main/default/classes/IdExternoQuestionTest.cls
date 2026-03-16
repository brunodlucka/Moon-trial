@isTest
public class IdExternoQuestionTest {
    @isTest
    public static void acertarConstantesTest(){
        System.assertEquals('SQAC-0001', IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO);
        System.assertEquals('SQAC-0002', IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO);
        System.assertEquals('SQAC-0005', IdExternoQuestion.ID_EXTERNO_QUESTAO_NIVEL_FACILIDADE);
        System.assertEquals('SQAC-0006', IdExternoQuestion.ID_EXTERNO_QUESTAO_SOLICITACAO_ATENDIDA);
    }
}
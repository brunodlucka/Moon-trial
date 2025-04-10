@isTest
public class CasoTipoDeRegistroTest {
  private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType geral = obterTipoDeRegistro('Geral');
        RecordType retencao = obterTipoDeRegistro('Retencao');
        RecordType cancelamentoAssinatura = obterTipoDeRegistro('Cancelamento_de_Assinaturas');
        RecordType cobranca = obterTipoDeRegistro('Cobranca');
        RecordType manutencaoAssinatura = obterTipoDeRegistro('Manutencao_de_Assinatura');
        RecordType reserva = obterTipoDeRegistro('Reservas');
        RecordType reducao = obterTipoDeRegistro('Reducao');
        RecordType financeiro = obterTipoDeRegistro('Financeiro');

        System.assertEquals(CasoTipoDeRegistro.GERAL, geral.Id);
        System.assertEquals(CasoTipoDeRegistro.RETENCAO, retencao.Id);
        System.assertEquals(CasoTipoDeRegistro.CANCELAMENTO_ASSINATURA, cancelamentoAssinatura.Id);
        System.assertEquals(CasoTipoDeRegistro.COBRANCA, cobranca.Id);
        System.assertEquals(CasoTipoDeRegistro.MANUTENCAO_ASSINATURA, manutencaoAssinatura.Id);
        System.assertEquals(CasoTipoDeRegistro.RESERVA, reserva.Id);
        System.assertEquals(CasoTipoDeRegistro.REDUCAO, reducao.Id);
        System.assertEquals(CasoTipoDeRegistro.FINANCEIRO, financeiro.Id);
    }
}
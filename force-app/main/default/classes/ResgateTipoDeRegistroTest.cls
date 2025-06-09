@isTest
public class ResgateTipoDeRegistroTest {

    private static RecordType obterTipoDeRegistro(String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SobjectType = 'Resgate__c' AND DeveloperName =: developerName
        ];
    }

    @isTest
    public static void deveConterTiposDeRegistroValidos (){
        RecordType conversao = obterTipoDeRegistro('Conversao');
        RecordType descontoMensalidade = obterTipoDeRegistro('Desconto_em_Mensalidade');
        RecordType reservaClubeMontreal = obterTipoDeRegistro('Reserva_Clube_Montreal');
        RecordType ressarcimento = obterTipoDeRegistro('Ressarcimento');
        RecordType abatimentoFaturas = obterTipoDeRegistro('Abatimento_Faturas');
        RecordType consumoCredito = obterTipoDeRegistro('Consumo_credito');
        RecordType registrosExpirados = obterTipoDeRegistro('RegistrosExpirados');

        System.assertEquals(ResgateTipoDeRegistro.CONVERSAO, conversao.Id);
        System.assertEquals(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, descontoMensalidade.Id);
        System.assertEquals(ResgateTipoDeRegistro.RESERVA, reservaClubeMontreal.Id);
        System.assertEquals(ResgateTipoDeRegistro.RESSARCIMENTO, ressarcimento.Id);
        System.assertEquals(ResgateTipoDeRegistro.ABATIMENTO_FATURAS, abatimentoFaturas.Id);
        System.assertEquals(ResgateTipoDeRegistro.CONSUMO_CREDITO, consumoCredito.Id);
        System.assertEquals(ResgateTipoDeRegistro.REGISTROS_EXPIRADOS, registrosExpirados.Id);
    }
}
@isTest
public class ResgateDeCreditoTipoDeRegistroTest {
       
    private static RecordType obterTipoDeRegistro(String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SobjectType = 'Resgate_de_Credito__c' AND DeveloperName =: developerName
        ];
    }

    @isTest
    public static void deveConterTiposDeRegistroValidos() {
        RecordType abatimentoMensalidade = obterTipoDeRegistro('Abatimento_mensalidade');
        RecordType abatimentoMensalidadeAtual = obterTipoDeRegistro('Abatimento_mensalidade_atual');
        RecordType abatimentoMensalidadeNovo = obterTipoDeRegistro('Abatimento_mensalidade_novo');
        RecordType abatimentoMulta = obterTipoDeRegistro('Abatimento_multa');
        RecordType conversao = obterTipoDeRegistro('Conversao');

        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE, abatimentoMensalidade.Id);
        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL, abatimentoMensalidadeAtual.Id);
        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO, abatimentoMensalidadeNovo.Id);
        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA, abatimentoMulta.Id);
        System.assertEquals(ResgateDeCreditoTipoDeRegistro.CONVERSAO, conversao.Id);
    }
}
@IsTest
public with sharing class RequisicaoOmnibeesTest {
    private static void inserirTargetOmnibees () {
        Empresa__c configuracao = new Empresa__c();

        configuracao.Name = 'TargetOmnibees';
        configuracao.Valor__c = 'Test';

        insert configuracao;
    }
    @IsTest
    public static void deveConterDadosValidos () {
        inserirTargetOmnibees();

        PingRequisicaoOmnibees ping = new PingRequisicaoOmnibees();

        System.assertNotEquals(null, ping.obterTimeStamp());

        Integer uuidStringLength = 36;

        System.assertEquals(uuidStringLength, ping.obterEchoToken().length());

        System.assertEquals(4, ping.obterVersion());
        System.assertEquals('br', ping.obterPrimaryLangID());

        System.assertEquals('Test', ping.obterTarget());

    }

    class PingRequisicaoOmnibees extends RequisicaoOmnibees {}
}
/**
 * @Author: João Pedro Bonini
 * @Descrição: Classe de Teste da Classe ConfiguracaoConversaoOmnibeesUtils
 *             cobertura atual 100%
 * @Data: 03/08/2022
 */
@isTest
public class ConfiguracaoConversaoOmnibeesUtilsTest {
    public static final Integer FATOR_DOLAR = 109;
    public static final Integer FATOR_EURO = 34;
    public static final Integer FATOR_INEXISTENTE = 2;

    @TestSetup
    static void criarDados(){
        ConversaoOmnibees__c conversaoDolar = new ConversaoOmnibees__c();
        conversaoDolar.Name = 'CodigoDolar';
        conversaoDolar.Codigo_de_fator_de_moeda__c = 109.00;

        ConversaoOmnibees__c conversaoEuro = new ConversaoOmnibees__c();
        conversaoEuro.Name = 'CodigoEuro';
        conversaoEuro.Codigo_de_fator_de_moeda__c = 34.00;

        ConversaoOmnibees__c fatorDolar = new ConversaoOmnibees__c();
        fatorDolar.Name = 'FatorConversaoDolar';
        fatorDolar.Codigo_de_fator_de_moeda__c = 6.0;

        ConversaoOmnibees__c fatorEuro = new ConversaoOmnibees__c();
        fatorEuro.Name = 'FatorConversaoEuro';
        fatorEuro.Codigo_de_fator_de_moeda__c = 7.0;

        insert conversaoDolar;
        insert conversaoEuro;
        insert fatorDolar;
        insert fatorEuro;
    }

    @isTest
    public static void obterFatorDeConversao_DolarTest(){
        List<Integer> fatores = new List<Integer>{FATOR_DOLAR};
        List<Decimal> retorno = new List<Decimal>();

        test.StartTest();
        retorno = ConfiguracaoConversaoOmnibeesUtils.obterFatorDeConversao(fatores);
        test.StopTest();

        System.assertEquals(6.0, retorno[0]);
    }
    @isTest
    public static void obterFatorDeConversao_EuroTest(){
        List<Integer> fatores = new List<Integer>{FATOR_EURO};
        List<Decimal> retorno = new List<Decimal>();

        test.StartTest();
        retorno = ConfiguracaoConversaoOmnibeesUtils.obterFatorDeConversao(fatores);
        test.StopTest();

        System.assertEquals(7.0, retorno[0]);
    }
    @isTest
    public static void obterFatorDeConversao_ValorInexistenteTest(){
        List<Integer> fatores = new List<Integer>{FATOR_INEXISTENTE};
        List<Decimal> retorno = new List<Decimal>();

        test.StartTest();
        retorno = ConfiguracaoConversaoOmnibeesUtils.obterFatorDeConversao(fatores);
        test.StopTest();

        System.assertEquals(1, retorno[0]);
    }
}
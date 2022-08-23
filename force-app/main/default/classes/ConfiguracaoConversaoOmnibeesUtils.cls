public class ConfiguracaoConversaoOmnibeesUtils {
    public static final String CODIGO_DOLAR = 'CodigoDolar';
    public static final String CODIGO_EURO = 'CodigoEuro';
    public static final String FATOR_CONVERSAO_DOLAR = 'FatorConversaoDolar';
    public static final String FATOR_CONVERSAO_EURO = 'FatorConversaoEuro';

    public static List<Decimal> obterFatorDeConversao(List<Integer> currencyCode) {

        List<Decimal> fator = new List<Decimal>();

            for(Integer fatorMoedaCorrente : currencyCode){
                System.Debug('ConversaoOmnibees__c-->>>'+ConversaoOmnibees__c.getInstance(CODIGO_DOLAR));
                if(fatorMoedaCorrente == ConversaoOmnibees__c.getInstance(CODIGO_DOLAR).Codigo_de_fator_de_moeda__c) {
                    fator.add(ConversaoOmnibees__c.getInstance(FATOR_CONVERSAO_DOLAR).Codigo_de_fator_de_moeda__c);
                }
                else if(fatorMoedaCorrente == ConversaoOmnibees__c.getInstance(CODIGO_EURO).Codigo_de_fator_de_moeda__c){
                    fator.add(ConversaoOmnibees__c.getInstance(FATOR_CONVERSAO_EURO).Codigo_de_fator_de_moeda__c);
                }
                else{
                    fator.add(1);
                }
            }

            return fator;
    }
}
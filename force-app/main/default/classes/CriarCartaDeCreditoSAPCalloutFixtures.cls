@IsTest
public class CriarCartaDeCreditoSAPCalloutFixtures {
    public static Request_Parameters__c criarParametroLoginSAP () {
        Request_Parameters__c parametro = new Request_Parameters__c();

        parametro.Name = 'LoginSAP';
        parametro.Method__c = 'POST';
        parametro.Endpoint__c = '/Login';
        parametro.Named_Credential__c = 'SAP';
        parametro.Content_Type__c = 'application/json';
        parametro.TimeOut__c = 20000;

        return parametro;
    }

    public static Request_Parameters__c criarParametroCriarCartaDeCreditoSAP () {
        Request_Parameters__c parametro = new Request_Parameters__c();

        parametro.Name = 'CriarCartaDeCreditoSAP';
        parametro.Method__c = 'POST';
        parametro.Endpoint__c = '/CreditNotes';
        parametro.Named_Credential__c = 'SAP';
        parametro.Content_Type__c = 'application/json';
        parametro.TimeOut__c = 20000;

        return parametro;
    }

    public class ComandoStub implements CriarCartaDeCreditoSAPCallout.ComandoInterface {
        private String cardCode = '123456';
        private String textoLivre = 'Esse é um texto livre.';

        private Integer precoUnitario = 100;

        private Date dataDeEmissao = Date.newInstance(2022, 05, 01);
        private Date dataDeValidade = Date.newInstance(2022, 08, 01);

        public String obterCardCode () {
            return cardCode;
        }

        public Date obterDataDeEmissao () {
            return dataDeEmissao;
        }

        public Date obterDataDeValidade () {
            return dataDeValidade;
        }

        public String obterTextoLivre () {
            return textoLivre;
        }

        public Integer obterPrecoUnitario() {
            return precoUnitario;
        }        
    }
}
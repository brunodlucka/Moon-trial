@isTest
public class EmailDeBoletosFacadeTest {
    private static Account criarConta () {
        return new Account(
            Name = 'John Doe',
            Email__c = 'johndoe@acme.com',
            Celular__c = '11988776655'
        );
    }

    private static List<EmailDeBoletos.Boleto> criarBoletos () {
        EmailDeBoletos.Boleto boleto1 = new EmailDeBoletos.Boleto();
        EmailDeBoletos.Boleto boleto2 = new EmailDeBoletos.Boleto();

        boleto1.url = 'https://sandbox-app.vindi.com.br/customer/charges/1';
        boleto1.valor = '100.00';
        boleto1.dataDeVencimento = Datetime.newInstance(2030, 1, 1);

        boleto2.url = 'https://sandbox-app.vindi.com.br/customer/charges/2';
        boleto2.valor = '200.0';
        boleto2.dataDeVencimento = Datetime.newInstance(2030, 2, 1);

        return new List<EmailDeBoletos.Boleto> {
            boleto1,
            boleto2
        };
    }
    
    @isTest
    public static void deveEnviarEmail () {
        Account conta = criarConta();
        List<EmailDeBoletos.Boleto> boletos = criarBoletos();

        insert conta;

        EmailDeBoletosFacade facade = new EmailDeBoletosFacade(
            new StaticResourceRepository()
        );

        Test.startTest();

        facade.enviarParaConta(conta, boletos);

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.assertEquals(1, quantidadeDeEmailsEnviados);
    }
}
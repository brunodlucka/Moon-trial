@isTest
public class EmailExtratoFinanceiroTest {

    @isTest
    public static void enviarEmailComExtratoFinanceiroTest() {
        Account conta = TestUtils.criarConta(true);

        EmailExtratoFinanceiro.ExtratoPdf extratoPdf = new EmailExtratoFinanceiro.ExtratoPdf(conta);
        EmailExtratoFinanceiro emailExtratoFinanceiro = new EmailExtratoFinanceiro(extratoPdf);
        emailExtratoFinanceiro.adicionarDestinatario(conta.Email__c);

        String corpo = extratoPdf.montarCorpo();
        Boolean contemPrimeiroNome = corpo.contains(conta.Name.substringBefore(' '));
        Boolean contemTexto = corpo.contains('Conforme solicitado, segue em anexo seu extrato financeiro');

        Boolean enviadoComSucesso = emailExtratoFinanceiro.enviar();

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
        System.assertEquals(true, contemPrimeiroNome, 'Deveria conter no corpo do email o primeiro nome da conta');
        System.assertEquals(true, contemTexto, 'Deveria conter o corpo do email o texto: "Conforme solicitado, segue em anexo seu extrato financeiro"');
    }
}
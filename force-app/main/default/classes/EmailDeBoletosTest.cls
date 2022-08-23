@isTest
public class EmailDeBoletosTest {
    public static final String MODELO_PAI = '<h1>Olá, {0}!</h1><ul>{1}</ul>';
    public static final String MODELO_ITEM = '<li><a href="{0}">{1} - {2}</a></li>';

    private static String obterAssunto () {
        return '2° via de boleto';
    }

    private static String obterRemetente () {
        return 'naoresponda@empresa.com.br';
    }

    private static void inserirConta () {
        Account conta = new Account();

        conta.Name = 'John Doe';
        conta.Email__c = 'johndoe@acme.com';
        conta.Celular__c = '11988776655';
        
        insert conta;
    }

    private static void inserirConfiguracaoDeEmpresa (String nome, String valor) {
        Empresa__c configuracao = new Empresa__c();

        configuracao.Name = nome;
        configuracao.Valor__c = valor;

        insert configuracao;
    }

    private static List<EmailDeBoletos.Boleto> criarBoletos () {
        EmailDeBoletos.Boleto boleto1 = new EmailDeBoletos.Boleto();
        EmailDeBoletos.Boleto boleto2 = new EmailDeBoletos.Boleto();

        boleto1.url = 'https://sandbox-app.vindi.com.br/customer/charges/1';
        boleto1.valor = '100.00';
        boleto1.dataDeVencimento = Datetime.newInstance(2030, 1, 1);

        boleto2.url = 'https://sandbox-app.vindi.com.br/customer/charges/2';
        boleto2.valor = '200.00';
        boleto2.dataDeVencimento = Datetime.newInstance(2030, 2, 1);

        return new List<EmailDeBoletos.Boleto> {
            boleto1,
            boleto2
        };
    }

    private static Account obterConta () {
        return [SELECT Id, Name, Email__c FROM Account];
    }

    private static void configurarCenarioValido () {
        inserirConta();

        inserirConfiguracaoDeEmpresa('Remetente', obterRemetente());
        inserirConfiguracaoDeEmpresa('AssuntoDoEmailDeBoletos', obterAssunto());
    }

    @IsTest
    public static void deveSerParametrizado () {
        configurarCenarioValido();

        EmailDeBoletos email = new EmailDeBoletos(null);

        System.assertEquals(obterAssunto(), email.obterAssunto());
        System.assertEquals(obterRemetente(), email.obterRemetente());
    }

    private static void verificarBoleto (String url, String valor, String data, String resultado) {
        Boolean contemUrl = resultado.contains(url);
        Boolean contemValor = resultado.contains(valor);
        Boolean contemDataDeVencimento = resultado.contains(data);

        System.assert(contemUrl, 'O HTML montado não contém a URL do boleto.');
        System.assert(contemValor, 'O HTML montado não contém o valor do boleto.');
        System.assert(contemDataDeVencimento, 'O montado montado não contém a data de vencimento do boleto.');
    }

    @isTest
    public static void deveMontarCorpo () {
        configurarCenarioValido();

        Account conta = obterConta();
        List<EmailDeBoletos.Boleto> boletos = criarBoletos();

        EmailDeBoletos.Corpo corpo = new EmailDeBoletos.Corpo(conta, boletos);

        corpo.definirModeloPai(MODELO_PAI);
        corpo.definirModeloItem(MODELO_ITEM);

        String resultado = corpo.montar();

        String urlEsperada1 = 'https://sandbox-app.vindi.com.br/customer/charges/1';
        String valorEsperado1 = 'R$ 100,00';
        String dataEsperada1 = '01/01/2030';

        verificarBoleto(urlEsperada1, valorEsperado1, dataEsperada1, resultado);

        String urlEsperada2 = 'https://sandbox-app.vindi.com.br/customer/charges/1';
        String valorEsperado2 = 'R$ 200,00';
        String dataEsperada2 = '01/02/2030';

        verificarBoleto(urlEsperada2, valorEsperado2, dataEsperada2, resultado);        

        String primeiroNomeDaConta = conta.Name.substringBefore(' ');

        Boolean contemPrimeiroNomeDaConta = resultado.contains(primeiroNomeDaConta);

        System.assert(contemPrimeiroNomeDaConta, 'O HTML montado não contém o primeiro nome da conta.');
    }

    @isTest
    public static void deveEnviarEmail () {
        configurarCenarioValido();

        Account conta = obterConta();
        List<EmailDeBoletos.Boleto> boletos = criarBoletos();

        EmailDeBoletos.Corpo corpo = new EmailDeBoletos.Corpo(conta, boletos);

        corpo.definirModeloPai(MODELO_PAI);
        corpo.definirModeloItem(MODELO_ITEM);

        EmailDeBoletos email = new EmailDeBoletos(corpo);

        email.adicionarDestinatario(conta.Email__c);

        Test.startTest();

        email.enviar();

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.assertEquals(1, quantidadeDeEmailsEnviados);
    }
}
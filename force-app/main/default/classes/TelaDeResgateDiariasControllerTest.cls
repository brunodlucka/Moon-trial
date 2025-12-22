@isTest
public class TelaDeResgateDiariasControllerTest 
{
    @TestSetup
    static void criarDados()
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(false, direito);
        admAssunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA;
        insert admAssunto;

        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);
        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(true);
        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(true, cidade);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Minimo__c = 0;
        produto.Valor_Maximo__c = 10;
        insert produto;

        Product2 produtoTriplo = TestUtils.criarProdutoBasicoDuplo();
        produtoTriplo.ProductCode = 'COMPLETOTRIPLO';
        produtoTriplo.Valor_Minimo__c = 0;
        produtoTriplo.Valor_Maximo__c = 9999;
        insert produtoTriplo;

        Id catalogoPadraoId = Test.getStandardPricebookId();

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Forma_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId);

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
        List<Asset> lstAtivos = TestUtils.criarListaDeAtivos(false, 10, conta, produto, assinatura);
        for(Asset a : lstAtivos){
            a.Data_Validade_Fim__c = Date.today().addDays(1); 
            a.Data_Validade_Inicio__c = Date.today().addDays(-10);
        }
        
        insert lstAtivos;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        
        insert resgate;      

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }
    @isTest 
    static void sucessoObterAssinaturaAtivaDoCasoDeReservaTest()
    {   
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(acc.Id);

        TelaDeResgateDiariasController.Output output = new TelaDeResgateDiariasController.Output();
        output.converterDa(listaAssinaturasAtivas);
        
        Test.startTest();
        output = TelaDeResgateDiariasController.obterAssinaturasAtivas(caso.id, Date.today(), Date.today().addDays(1));    
        System.debug(output);
        Test.stopTest();

        System.assertEquals(10, output.listaAssinaturas[0].diariasDisponiveis, 'A qtd de ativos é diferente de 10.');
        System.assertEquals('Básico Duplo', output.listaAssinaturas[0].nomeProduto, 'O Produto não é Básico Duplo');
    } 
    @isTest
    static void sucessoObterHospedesNaContaTest() {
        // Obtém o caso e dados criados no TestSetup
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Resgate__c resgate = [SELECT Id FROM Resgate__c WHERE Caso__c = :caso.Id LIMIT 1];

        // CPFs válidos segundo o cálculo oficial (não geram erro de validação)
        String cpfValido1 = '11144477735';
        String cpfValido2 = '98765432100';

        // Cria hóspedes
        Hospede__c hospedeCompleto = new Hospede__c(
            Name = 'João da Silva',
            CPF__c = cpfValido1,
            Data_de_Nascimento__c = Date.newInstance(1990, 5, 20),
            Telefone_Contato__c = '11999999999',
            Resgate__c = resgate.Id
        );

        // Mesmo nome, menos dados (para testar substituição)
        Hospede__c hospedeIncompleto = new Hospede__c(
            Name = 'João da Silva',
            Resgate__c = resgate.Id
        );

        Hospede__c hospedeOutro = new Hospede__c(
            Name = 'Maria Souza',
            CPF__c = cpfValido2,
            Telefone_Contato__c = '11888888888',
            Resgate__c = resgate.Id
        );

        insert new List<Hospede__c>{ hospedeCompleto, hospedeIncompleto, hospedeOutro };

        Test.startTest();
        List<TelaDeResgateDiariasController.HospedesDaConta> resultado = TelaDeResgateDiariasController.obterHospedesNaConta(caso.Id);
        Test.stopTest();

        System.assertNotEquals(0, resultado.size(), 'Deve retornar hóspedes');
        System.assertEquals(2, resultado.size(), 'Deve retornar apenas dois hóspedes únicos (João e Maria)');

        TelaDeResgateDiariasController.HospedesDaConta joao = null;
        TelaDeResgateDiariasController.HospedesDaConta maria = null;
        for (TelaDeResgateDiariasController.HospedesDaConta h : resultado) {
            if (h.Name == 'João da Silva') joao = h;
            if (h.Name == 'Maria Souza') maria = h;
        }

        Assert.isNotNull(joao, 'Deve retornar João da Silva');
        System.assertEquals(cpfValido1, joao.Cpf, 'Deve ser o João com CPF válido preenchido');
        System.assertEquals('11999999999', joao.TelefoneContato, 'Deve ser o João com telefone preenchido');

        Assert.isNotNull(maria, 'Deve retornar Maria Souza');
        System.assertEquals(cpfValido2, maria.Cpf, 'CPF da Maria deve estar correto e válido');
    }
}
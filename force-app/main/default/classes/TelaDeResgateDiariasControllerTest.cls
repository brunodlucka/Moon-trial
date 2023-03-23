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
        }
        
        insert lstAtivos;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.RecordTypeId = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
        
        insert resgate;      
    }
    @isTest 
    static void sucessoObterAssinaturaAtivaDoCasoDeReservaTest()
    {   
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountIdCheckin(acc.Id, Date.today());

        TelaDeResgateDiariasController.Output output = new TelaDeResgateDiariasController.Output();
        output.converterDa(listaAssinaturasAtivas);
        
        Test.startTest();
        output = TelaDeResgateDiariasController.obterAssinaturasAtivas(caso.id, DateTime.now());    
        System.debug(output);
        Test.stopTest();

        System.assertEquals(10, output.listaAssinaturas[0].diariasDisponiveis, 'A qtd de ativos é diferente de 10.');
        System.assertEquals('Básico Duplo', output.listaAssinaturas[0].nomeProduto, 'O Produto não é Básico Duplo');
    }
    @isTest 
    static void sucessoCalcularPontuacaoTarifasTest()
    {   
        TelaDeResgateDiariasController.QuartoDTO quarto = new TelaDeResgateDiariasController.QuartoDTO();
        
        TelaDeResgateDiariasController.TarifaDTO tarifa = new TelaDeResgateDiariasController.TarifaDTO();
        tarifa.classificacao = 'Completo Triplo';
        tarifa.TotalAfterTax = 309.75 * 3;
        tarifa.quantidade = 1;

        quarto.tarifas = new List<TelaDeResgateDiariasController.TarifaDTO>{tarifa};
        List<TelaDeResgateDiariasController.QuartoDTO> quartosEscolhidos = new List<TelaDeResgateDiariasController.QuartoDTO>{quarto};
        Integer pontuacao = 0;

        Test.startTest();
        pontuacao = TelaDeResgateDiariasController.calcularPontuacaoTarifas(quartosEscolhidos, Datetime.now().addDays(7), Datetime.now().addDays(10));

        Test.stopTest();

        System.assertEquals(pontuacao, 1859814, 'A pontuação é diferente de 1859814: ');
    }    
}
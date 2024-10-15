@IsTest
public class CriarCartaDeCreditoSAPUseCaseTest {
    private static Case obterCaso () {
        return [SELECT Id FROM Case];
    }

    private static Account obterConta () {
        return [SELECT Id FROM Account];
    }
    
    private static SBQQ__Subscription__c obterAssinatura () {
        return [SELECT Id FROM SBQQ__Subscription__c];
    }

    private static List<Carta_de_Credito__c> obterCartasDeCredito () {
        return [SELECT Id, Origem__c FROM Carta_de_Credito__c];
    }

    private static List<AsyncApexJob> obterTrabalhosEnfileirados () {
        return [SELECT Id, Status, NumberOfErrors FROM AsyncApexJob WHERE JobType = 'Queueable'];
    }

    private static Carta_de_Credito__c obterCartaDeCredito () {
        return [
            SELECT Id,
                Origem__c,
                DocEntry_SAP__c,
                Valor_inicial__c,
            	Valor_pago__c,
                Data_de_emissao__c,
                Data_de_validade__c,
                Conta__r.Id_SAP__c,
                Conta__r.Id_SAP_txt__c,
                Caso__r.Assinatura__r.UnitPrice_SAP__c,
                Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
            	AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
            	AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.TransNum__c,
                AssinaturaCancelada__r.Valor_Total_Liquido_da_Assinatura__c,
            	Valor_diarias_utilizadas__c,
            	DocEntry_para_diarias_utilzadas__c,
            	TransNum_para_diarias_utilzadas__c,
            	Valor_total_multas__c,
            	TransNum_para_multa__c,
            	DocEntry_para_multa__c,
                ReconcileAmount_SAP__c
            FROM Carta_de_Credito__c
        ];
    }

    private static void inserirCartaDeCredito (String origem) {
        Case caso = obterCaso();
        Account conta = obterConta();
        SBQQ__Subscription__c assinatura = obterAssinatura();
        System.debug('assinatura: ' + assinatura);

        Carta_de_Credito__c cartaDeCredito = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito(origem, caso.Id, conta.Id, assinatura.id);

        insert cartaDeCredito;
    }

    private static void configurarCenarioPadrao () {
        Id idDaTabelaDePreco = Test.getStandardPricebookId();

        Account conta = CriarCartaDeCreditoSAPUseCaseFixtures.criarConta();

        insert conta;

        SBQQ__Quote__c cotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarCotacao();

        insert cotacao;

        Product2 produto = CriarCartaDeCreditoSAPUseCaseFixtures.criarProduto();

        insert produto;

        PricebookEntry entradaDaTabelaDePreco = CriarCartaDeCreditoSAPUseCaseFixtures.criarEntradaDaTabelaDePreco(produto.Id, idDaTabelaDePreco);

        insert entradaDaTabelaDePreco;

        SBQQ__QuoteLine__c linhaDeCotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarLinhaDeCotacao(cotacao.Id, produto.Id, entradaDaTabelaDePreco.Id);

        insert linhaDeCotacao;

        SBQQ__Subscription__c assinatura = CriarCartaDeCreditoSAPUseCaseFixtures.criarAssinatura(linhaDeCotacao.Id);

        insert assinatura;

        Case caso = CriarCartaDeCreditoSAPUseCaseFixtures.criarCaso(conta.Id, assinatura.Id);

        insert caso;
    }

    private static void configurarCenarioComDiferentesOrigens () {
        configurarCenarioPadrao();

        List<String> origens = new List<String> {
            'Upgrade de plano',
            'Cancelamento',
            'Upgrade de plano',
            'Redução de diárias',
            'Downgrade de plano',
            'Redução de diárias',
            'Indicações'
        };

        Case caso = obterCaso();
        Account conta = obterConta();
        SBQQ__Subscription__c assinatura = obterAssinatura();
        System.debug('assinatura 2 ' + assinatura);

        List<Carta_de_Credito__c> cartasDeCredito = new List<Carta_de_Credito__c>();

        for (String origem : origens) {
            Carta_de_Credito__c cartaDeCredito = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito(origem, caso.Id, conta.Id, assinatura.id);

            cartasDeCredito.add(cartaDeCredito);
        }

        insert cartasDeCredito;
    }
    
    private static void configurarCenarioComReducaoDeDiarias () {
        configurarCenarioPadrao();
        inserirCartaDeCredito('Redução de diárias');
    }

    private static void configurarCenarioComUpgrade () {
        configurarCenarioPadrao();
        inserirCartaDeCredito('Upgrade de plano');
    }

    private static void configurarCenarioCancelamento () {
        configurarCenarioPadrao();
        inserirCartaDeCredito('Cancelamento');
    }

    @IsTest
    public static void deveEncapsularCartaDeCredito () {
        configurarCenarioComReducaoDeDiarias();

        Case caso = obterCaso();
        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);
		System.debug('cartaDeCredito ' + cartaDeCredito);
        System.debug('cartaDeCreditoEncapsulada ' + cartaDeCreditoEncapsulada);
        System.assertEquals(1000, cartaDeCreditoEncapsulada.obterValorPago());
        System.assertEquals(500, cartaDeCreditoEncapsulada.obterReconcileAmountSAP());
        System.assertEquals(500, cartaDeCreditoEncapsulada.obterValorInicial());
        System.assertEquals(200, cartaDeCreditoEncapsulada.obterPrecoAbatidoDaAssinatura());

        System.assertEquals(4637, cartaDeCreditoEncapsulada.obterDocEntryDaLinhaDeCotacao());
        System.assertEquals(8164, cartaDeCreditoEncapsulada.obterTransNumDaLinhaDeCotacao());

        System.assertEquals(4637, cartaDeCreditoEncapsulada.obterDocEntryDaLinhaDeCotacaoDaNovaAssinatura());
        System.assertEquals(8164, cartaDeCreditoEncapsulada.obterTransNumDaLinhaDeCotacaoDaNovaAssinatura());

        System.assertEquals(Date.newInstance(2022, 01, 01), cartaDeCreditoEncapsulada.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), cartaDeCreditoEncapsulada.obterDataDeValidade());

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(caso.Id, cartaDeCreditoEncapsulada.obterIdDoCaso());
        System.assertEquals(cartaDeCredito, cartaDeCreditoEncapsulada.obterCartaDeCredito());
        System.assertEquals(idDoSapEsperado, cartaDeCreditoEncapsulada.obterIdDoSAP());
    }

    @IsTest
    public static void deveDefinirDocEntryDaCartaDeCredito () {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        cartaDeCreditoEncapsulada.definirDocEntrySAP(8195);

        System.assertEquals('8195', cartaDeCredito.DocEntry_SAP__c);
    }

    @IsTest
    public static void criarCartaDeCreditoReducaoDeDiariasPrincipalDeveConterDadosValidos () {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoReducaoDeDiariasPrincipal criarCartaDeCreditoPrincipal = 
        new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoReducaoDeDiariasPrincipal(cartaDeCreditoEncapsulada);

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Carta de crédito do cliente ' + idDoSapEsperado + '.';

        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoPrincipal.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoPrincipal.obterTextoLivre());

        System.assertEquals(500, criarCartaDeCreditoPrincipal.obterPrecoUnitario());

        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoPrincipal.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoPrincipal.obterDataDeValidade());

        System.assert(criarCartaDeCreditoPrincipal.obterReconciliacao() instanceOf CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoReducaoDeDiariasPrincipal, 'Deveria ser verdadeiro');
    }

    @IsTest
    public static void criarCartaDeCreditoReducaoDeDiariasSecundariaDeveConterDadosValidos () {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoReducaoDeDiariasSecundaria criarCartaDeCreditoSecundaria = 
        new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoReducaoDeDiariasSecundaria(cartaDeCreditoEncapsulada);

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Abatimento por redução de diárias do cliente ' + idDoSapEsperado + '.';

        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoSecundaria.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoSecundaria.obterTextoLivre());

        System.assertEquals(200, criarCartaDeCreditoSecundaria.obterPrecoUnitario());

        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoSecundaria.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoSecundaria.obterDataDeValidade());

        System.assert(criarCartaDeCreditoSecundaria.obterReconciliacao() instanceOf CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria, 'Deveria ser verdadeiro');
    }

    @isTest
    public static void criarCartaDeCreditoCancelamentoPrincipalTest()  {

        configurarCenarioCancelamento();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();
        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoCancelamentoPrincipal criarCartaDeCreditoPrincipal = new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoCancelamentoPrincipal(cartaDeCreditoEncapsulada);
        
        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Carta de crédito do cliente ' + idDoSapEsperado + '.';

        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoPrincipal.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoPrincipal.obterTextoLivre());
        System.assertEquals(1000,criarCartaDeCreditoPrincipal.obterPrecoUnitario());

        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoPrincipal.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoPrincipal.obterDataDeValidade());
        
    }

    @isTest 
    public static void criarCartaDeCreditoCancelamentoSecundariaTest() {

        configurarCenarioCancelamento();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();
        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);
        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoCancelamentoSecundaria criarCartaDeCreditoSecundaria = new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoCancelamentoSecundaria(cartaDeCreditoEncapsulada);

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Abatimento por cancelamento de assinatura do cliente ' + idDoSapEsperado + '.';
        
        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoSecundaria.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoSecundaria.obterTextoLivre());
        System.assertEquals(-1000, criarCartaDeCreditoSecundaria.obterPrecoUnitario());
        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoSecundaria.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoSecundaria.obterDataDeValidade());

    }

    @IsTest
    public static void criarCartaDeCreditoUpgradeDowngradePrincipalDeveConterDadosValidos () {
        configurarCenarioComUpgrade();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoUpgradeDowngradePrincipal criarCartaDeCreditoPrincipal = 
        new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoUpgradeDowngradePrincipal(new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito));

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Carta de crédito do cliente ' + idDoSapEsperado + '.';

        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoPrincipal.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoPrincipal.obterTextoLivre());

        System.assertEquals(500, criarCartaDeCreditoPrincipal.obterPrecoUnitario());

        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoPrincipal.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoPrincipal.obterDataDeValidade());

        System.assert(criarCartaDeCreditoPrincipal.obterReconciliacao() instanceOf CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoUpgradeDowngradePrincipal, 'Deveria ser verdadeiro');
    }

    @IsTest
    public static void criarCartaDeCreditoUpgradeDowngradeSecundariaDeveConterDadosValidos () {
        configurarCenarioComUpgrade();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoUpgradeDowngradeSecundaria criarCartaDeCreditoSecundaria = 
        new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoUpgradeDowngradeSecundaria(cartaDeCreditoEncapsulada);

        String idDoSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;
        String textoLivreEsperado = 'Abatimento por mudança de categoria do cliente ' + idDoSapEsperado + '.';

        System.assertEquals(idDoSapEsperado, criarCartaDeCreditoSecundaria.obterCardCode());
        System.assertEquals(textoLivreEsperado, criarCartaDeCreditoSecundaria.obterTextoLivre());

        System.assertEquals(200, criarCartaDeCreditoSecundaria.obterPrecoUnitario());

        System.assertEquals(Date.newInstance(2022, 01, 01), criarCartaDeCreditoSecundaria.obterDataDeEmissao());
        System.assertEquals(Date.newInstance(2022, 04, 01), criarCartaDeCreditoSecundaria.obterDataDeValidade());

        System.assert(criarCartaDeCreditoSecundaria.obterReconciliacao() instanceOf CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria, 'Deveria ser verdadeiro');
    }

    @IsTest
    public static void deveFiltrarCartasDeCredito () {
        configurarCenarioComDiferentesOrigens();

        List<Carta_de_Credito__c> cartasDeCredito = obterCartasDeCredito();

        List<Carta_de_Credito__c> cartasDeCreditoFiltradas = CriarCartaDeCreditoSAPUseCase.filtrarCartasDeCredito(cartasDeCredito);

        List<String> origensValidas = new List<String> {
            'Redução de diárias',
            'Upgrade de plano',
            'Downgrade de plano',
            'Cancelamento'
        };

        System.assertEquals(6, cartasDeCreditoFiltradas.size());

        for (Carta_de_Credito__c cartaDeCreditoFiltrada : cartasDeCreditoFiltradas) {
            System.assert(origensValidas.contains(cartaDeCreditoFiltrada.Origem__c));
        }
    }

    @IsTest
    public static void deveAtualizarCampoDocEntryDaCartaDeCredito () {
        configurarCenarioComReducaoDeDiarias();
        
        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CartaDeCreditoRepository repositorioDeCartaDeCredito = new CartaDeCreditoRepository();
        CriarCartaDeCreditoSapUseCaseFixtures.CriarCartaDeCreditoSAPCalloutStub criarCartaDeCreditoCalloutSAPStub = new CriarCartaDeCreditoSapUseCaseFixtures.CriarCartaDeCreditoSAPCalloutStub();
        CriarCartaDeCreditoSapUseCaseFixtures.ReconciliacaoSAPCallotStub reconciliacaoSAPCallOutStub = new CriarCartaDeCreditoSapUseCaseFixtures.ReconciliacaoSAPCallotStub();

        CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoCasoDeUso = new CriarCartaDeCreditoSAPUseCase(
            repositorioDeCartaDeCredito,
            criarCartaDeCreditoCalloutSAPStub,
            reconciliacaoSAPCallOutStub,
            new Log()
        );

        Test.startTest();

        criarCartaDeCreditoCasoDeUso.executar(new List<Carta_de_Credito__c> {
            cartaDeCredito
        });

        Test.stopTest();

        Carta_de_Credito__c cartaDeCreditoAtualizada = obterCartaDeCredito();

        System.assertEquals('645193', cartaDeCreditoAtualizada.DocEntry_SAP__c);
    }

    @IsTest
    public static void deveEnfileirarTrabalhos () {
        configurarCenarioComDiferentesOrigens();
        
        List<Carta_de_Credito__c> cartasDeCredito = obterCartasDeCredito();

        CartaDeCreditoRepository repositorioDeCartaDeCredito = new CartaDeCreditoRepository();
        CriarCartaDeCreditoSapUseCaseFixtures.CriarCartaDeCreditoSAPCalloutStub criarCartaDeCreditoCalloutSAPStub = new CriarCartaDeCreditoSapUseCaseFixtures.CriarCartaDeCreditoSAPCalloutStub();
        CriarCartaDeCreditoSapUseCaseFixtures.ReconciliacaoSAPCallotStub reconciliacaoSAPCallOutStub = new CriarCartaDeCreditoSapUseCaseFixtures.ReconciliacaoSAPCallotStub();

        CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoCasoDeUso = new CriarCartaDeCreditoSAPUseCase(
            repositorioDeCartaDeCredito,
            criarCartaDeCreditoCalloutSAPStub,
            reconciliacaoSAPCallOutStub,
            new Log()
        );

        Test.startTest();

        criarCartaDeCreditoCasoDeUso.executar(cartasDeCredito);

        Test.stopTest();

        List<AsyncApexJob> trabalhos = obterTrabalhosEnfileirados();

        System.assertEquals(6, trabalhos.size());

        for (AsyncApexJob trabalho : trabalhos) {
            System.assertEquals(trabalho.Status, 'Completed');
            System.assertEquals(trabalho.NumberOfErrors, 0);
        }
    }

    @isTest
    public static void reconciliarCartaDeCreditoReducaoDeDiariasPrincipalDeveConterDadosValidosTest() {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCredito reconciliarCartaPrincipal = 
        new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoReducaoDeDiariasPrincipal(cartaDeCreditoEncapsulada);

        reconciliarCartaPrincipal.setTransId(10);
        reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(50);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaPrincipal.getShortName());

        System.assertEquals(50, reconciliarCartaPrincipal.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaPrincipal.getTransIdCartaCredito());
        System.assertEquals(500, reconciliarCartaPrincipal.getReconcileAmount());
        System.assertEquals(4637, reconciliarCartaPrincipal.getSrcObjAbsParcelaUnica());
        System.assertEquals(8164, reconciliarCartaPrincipal.getTransIdParcelaUnica());
    }
    
    @isTest
    public static void reconciliarCartaDeCreditoCancelamentoPrincipalComDiariasUtilizadasTest() {
        configurarCenarioCancelamento();
        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCredito reconciliacaoMulta;

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCredito reconciliarCartaPrincipal = new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoCancelamentoPrincipal(cartaDeCreditoEncapsulada, reconciliacaoMulta);

        reconciliarCartaPrincipal.setTransId(10);
        reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(50);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaPrincipal.getShortName());

        System.assertEquals(50, reconciliarCartaPrincipal.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaPrincipal.getTransIdCartaCredito());
        System.assertEquals(800, reconciliarCartaPrincipal.getReconcileAmount());
        System.assertEquals(43637, reconciliarCartaPrincipal.getSrcObjAbsParcelaUnica());
        System.assertEquals(435637, reconciliarCartaPrincipal.getTransIdParcelaUnica());
    }
    
    @isTest
    public static void reconciliarCartaDeCreditoCancelamentoPrincipalComMultaTest() {
        configurarCenarioCancelamento();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCredito reconciliarCartaPrincipal = new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(cartaDeCreditoEncapsulada);

        reconciliarCartaPrincipal.setTransId(10);
        reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(50);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaPrincipal.getShortName());

        System.assertEquals(50, reconciliarCartaPrincipal.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaPrincipal.getTransIdCartaCredito());
        System.assertEquals(200, reconciliarCartaPrincipal.getReconcileAmount());
        System.assertEquals(43640, reconciliarCartaPrincipal.getSrcObjAbsParcelaUnica());
        System.assertEquals(435650, reconciliarCartaPrincipal.getTransIdParcelaUnica());
    }

    @isTest
    public static void reconciliarCartaDeCreditoUpgradeDowngradePrincipalDeveConterDadosValidosTest() {
        configurarCenarioComUpgrade();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCredito reconciliarCartaPrincipal = 
        new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoUpgradeDowngradePrincipal(cartaDeCreditoEncapsulada);

        reconciliarCartaPrincipal.setTransId(10);
        reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(50);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaPrincipal.getShortName());

        System.assertEquals(50, reconciliarCartaPrincipal.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaPrincipal.getTransIdCartaCredito());
        System.assertEquals(500, reconciliarCartaPrincipal.getReconcileAmount());
        System.assertEquals(4637, reconciliarCartaPrincipal.getSrcObjAbsParcelaUnica());
        System.assertEquals(8164, reconciliarCartaPrincipal.getTransIdParcelaUnica());
    }

    @isTest
    public static void reconciliarCartaDeCreditoReducaoDiariasSecundariaDeveConterDadosValidosTest() {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria reconciliarCartaSecundaria = 
        new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria(cartaDeCreditoEncapsulada);

        reconciliarCartaSecundaria.setTransId(10);
        reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(50);
        reconciliarCartaSecundaria.setReconcileAmount(200);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaSecundaria.getShortName());

        System.assertEquals(50, reconciliarCartaSecundaria.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaSecundaria.getTransIdCartaCredito());
        System.assertEquals(200, reconciliarCartaSecundaria.getReconcileAmount());
        System.assertEquals(4637, reconciliarCartaSecundaria.getSrcObjAbsParcelaUnica());
        System.assertEquals(8164, reconciliarCartaSecundaria.getTransIdParcelaUnica());
    }

    @isTest
    public static void reconciliarCartaDeCreditoUpgradeDowngradeSecundariaDeveConterDadosValidosTest() {
        configurarCenarioComReducaoDeDiarias();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria reconciliarCartaSecundaria = 
        new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria(cartaDeCreditoEncapsulada);

        reconciliarCartaSecundaria.setTransId(10);
        reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(50);
        reconciliarCartaSecundaria.setReconcileAmount(200);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaSecundaria.getShortName());

        System.assertEquals(50, reconciliarCartaSecundaria.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaSecundaria.getTransIdCartaCredito());
        System.assertEquals(200, reconciliarCartaSecundaria.getReconcileAmount());
        System.assertEquals(4637, reconciliarCartaSecundaria.getSrcObjAbsParcelaUnica());
        System.assertEquals(8164, reconciliarCartaSecundaria.getTransIdParcelaUnica());
    }
    
    @isTest
    public static void reconciliarCartaDeCreditoCancelamentoSecundariaDeveConterDadosValidosTest() {
        configurarCenarioCancelamento();

        Carta_de_Credito__c cartaDeCredito = obterCartaDeCredito();

        CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper cartaDeCreditoEncapsulada = new CriarCartaDeCreditoSAPUseCase.CartaDeCreditoWrapper(cartaDeCredito);

        CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoCancelamentoSecundaria reconciliarCartaSecundaria = 
        new CriarCartaDeCreditoSAPUseCase.ReconciliarCartaDeCreditoCancelamentoSecundaria(cartaDeCreditoEncapsulada);

        reconciliarCartaSecundaria.setTransId(10);
        reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(50);
        reconciliarCartaSecundaria.setReconcileAmount(200);

        String idSapEsperado = cartaDeCredito.Conta__r.Id_SAP__c;

        System.assertEquals(idSapEsperado, reconciliarCartaSecundaria.getShortName());

        System.assertEquals(50, reconciliarCartaSecundaria.getSrcObjAbsCartaCredito());
        System.assertEquals(10, reconciliarCartaSecundaria.getTransIdCartaCredito());
        System.assertEquals(-1000, reconciliarCartaSecundaria.getReconcileAmount());
        System.assertEquals(4637, reconciliarCartaSecundaria.getSrcObjAbsParcelaUnica());
        System.assertEquals(8164, reconciliarCartaSecundaria.getTransIdParcelaUnica());
    }
}
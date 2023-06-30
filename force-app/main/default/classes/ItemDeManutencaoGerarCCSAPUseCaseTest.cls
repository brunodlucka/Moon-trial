@isTest
public class ItemDeManutencaoGerarCCSAPUseCaseTest {
    @TestSetup
    static void makeData() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = false;
        insert triggerFlow;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Request_Parameters__c parametro = new Request_Parameters__c();
        parametro.Name = 'LoginSAP';
        parametro.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        parametro.Content_Type__c = 'Application/json';
        parametro.Method__c = 'POST';
        parametro.TimeOut__c = 20000;
        parametro.UserName_Login_SAP__c = 'SBOMONTREAL';
        parametro.Password_Login_SAP__c = 'Jarvis';
        parametro.Company_DB_Login_SAP__c = 'J@rv15@GM';
        insert parametro;

        Request_Parameters__c parametro2 = new Request_Parameters__c();
        parametro2.Name = 'CriarCartaDeCreditoSAP';
        parametro2.Method__c = 'POST';
        parametro2.Endpoint__c = '/CreditNotes';
        parametro2.Named_Credential__c = 'SAP';
        parametro2.Content_Type__c = 'application/json';
        parametro2.TimeOut__c = 20000;
        insert parametro2;

        Request_Parameters__c parametro3 = new Request_Parameters__c();
        parametro3.Name = 'CriarReconciliacaoSAP';
        parametro3.Method__c = 'POST';
        parametro3.Endpoint__c = '/InternalReconciliations';
        parametro3.Named_Credential__c = 'SAP';
        parametro3.Content_Type__c = 'application/json';
        parametro3.TimeOut__c = 20000;
        insert parametro3;
    }

    @isTest
    public static void deveCriarCartaDeCreditoPrincipalESecundariaComSucesso() {
        mockarRequisicoes();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        List<Item_de_manutencao__c> listItensDeManutencao = new List<Item_de_manutencao__c>();
        
        Item_de_manutencao__c itemDeManutMulta = new Item_de_manutencao__c();
        itemDeManutMulta.Assinatura__c = assinatura.Id;
        itemDeManutMulta.Conta__c = conta.Id;
        itemDeManutMulta.Caso__c = caso.Id;
        itemDeManutMulta.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutMulta.Valor__c = 200;
        listItensDeManutencao.add(itemDeManutMulta);

        Item_de_manutencao__c itemDeManutDiariasUtilizadas = new Item_de_manutencao__c();
        itemDeManutDiariasUtilizadas.Assinatura__c = assinatura.Id;
        itemDeManutDiariasUtilizadas.Conta__c = conta.Id;
        itemDeManutDiariasUtilizadas.Caso__c = caso.Id;
        itemDeManutDiariasUtilizadas.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
        itemDeManutDiariasUtilizadas.Valor__c = 500;
        listItensDeManutencao.add(itemDeManutDiariasUtilizadas);

        Item_de_manutencao__c itemDeManutValoresPagos = new Item_de_manutencao__c();
        itemDeManutValoresPagos.Assinatura__c = assinatura.Id;
        itemDeManutValoresPagos.Conta__c = conta.Id;
        itemDeManutValoresPagos.Caso__c = caso.Id;
        itemDeManutValoresPagos.RecordTypeId = ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS;
        itemDeManutValoresPagos.Valor_primario__c = 1000;
        listItensDeManutencao.add(itemDeManutValoresPagos);

        insert listItensDeManutencao;
        
        Log log = new Log();

        Item_de_manutencao__c itemDeManutencao = obterPrimeiroItemDeManutencaoPorTipoDeRegistro(ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS);
        List<Item_de_manutencao__c> itensDeManutencao = new List<Item_de_manutencao__c>();
        itensDeManutencao.add(itemDeManutencao);

        Test.startTest();
        ItemDeManutencaoGerarCCSAPUseCase useCase = new ItemDeManutencaoGerarCCSAPUseCase(log);
        useCase.executar(itensDeManutencao);
        Test.stopTest();

        Item_de_manutencao__c itemDeManutencaoAfter = obterItemDeManutencaoPorId(itemDeManutencao.Id);

        Assert.isNotNull(itemDeManutencaoAfter.DocEntry_primario__c);
        Assert.isNotNull(itemDeManutencaoAfter.DocEntry_secundario__c);
    }

    private static void mockarRequisicoes() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        mockLogin.setStatusCode(200);
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockCartaDeCredito = new StaticResourceCalloutMock();
        mockCartaDeCredito.setStaticResource('CriarCartaDeCreditoSAPSucesso');
        mockCartaDeCredito.setStatusCode(201);
        multiStaticMock.addRequestMock('callout:SAP/CreditNotes', mockCartaDeCredito);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        mockReconciliacao.setStatusCode(201);
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

    private static Item_de_manutencao__c obterPrimeiroItemDeManutencaoPorTipoDeRegistro(String recordTypeId) {
        return [SELECT Id, RecordTypeId, DocEntry_primario__c FROM Item_de_manutencao__c WHERE RecordTypeId =: recordTypeId LIMIT 1];
    }

    private static Item_de_manutencao__c obterItemDeManutencaoPorId(Id idItemDeManutencao) {
        List<Item_de_manutencao__c> itens = [SELECT Id,
                                                Assinatura__c,
                                                Caso__c,
                                                Conta__c,
                                                Assinatura_reconciliada__c,
                                                Diarias_utilizadas_reconciliadas__c,
                                                Multa_nao_compensatoria_reconciliada__c,
                                                DocEntry__c,
                                                DocEntry_primario__c,
                                                DocEntry_secundario__c,
                                                DocNum__c,
                                                DocNum_primario__c,
                                                DocNum_secundario__c,
                                                RecordTypeId,
                                                TransNum__c,
                                                TransNum_primario__c,
                                                TransNum_secundario__c,
                                                Valor__c,
                                                Valor_primario__c,
                                                Valor_secundario__c
                                            FROM Item_de_manutencao__c
                                            WHERE Id =: idItemDeManutencao LIMIT 1];
        
        if (!itens.isEmpty()) {
            return itens[0];
        }

        return null;
    }
}
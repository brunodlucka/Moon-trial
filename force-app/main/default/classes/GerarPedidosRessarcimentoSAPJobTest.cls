@isTest
public class GerarPedidosRessarcimentoSAPJobTest {
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESSARCIMENTO;
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        insert resgate;
        
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.Valor_Maximo__c = 377.70;
        insert produto;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        List<Asset> ativos = TestUtils.criarListaDeAtivos(true, 5, conta, produto, assinatura);

        for (Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.CONVERTIDO;
        }

        update ativos;
    }

    @isTest
    public static void deveAgendarJobTest() {
        Test.startTest();
        GerarPedidosRessarcimentoSAPJob job = new GerarPedidosRessarcimentoSAPJob();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('GerarPedidosRessarcimentoSAPJob', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }

    @isTest
    public static void deveExecutarBatchTest() {
        Test.startTest();
        Id batchJobId = Database.executeBatch(new GerarPedidosRessarcimentoSAPJob());
        Test.stopTest();

        AsyncApexJob job = [SELECT Id FROM AsyncApexJob WHERE Id =: batchJobId];
        Assert.isNotNull(job);
    }
}
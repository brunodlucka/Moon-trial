@isTest
public class CalcularDiariasAssinaturaControllerTest {
    @TestSetup
    static void makeData(){
       TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        triggerFlow.Contrato_Flow__c = false;
        insert triggerFlow;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 300.90);
        insert entrada;
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(cotacao, produto, entrada, 7);
        insert linha;
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
    }

    @isTest
    static void CalcularDiariasAssinaturaFuncaoTest(){
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assetsTeste = [Select Id, 
                                          Status
                                   From Asset
                                   Limit 3];
        
        For(Asset asset : assetsTeste){
            asset.Status = AssetPickListsValues.UTILIZADO;
        }
        update assetsTeste;

        List<String> assinaturaIdTeste = new List<String>{assinatura.Id};
        List<List<String>> listaDaListaAssinaturaIdTeste = new List<List<String>>{assinaturaIdTeste};

        Test.startTest();
        CalcularDiariasAssinaturaController.calcular(listaDaListaAssinaturaIdTeste); 
        Test.stopTest();

        SBQQ__Subscription__c assinaturaResultado =  TestUtils.obterPrimeiraAssinaturaEncontrada();
        System.assertEquals(4, assinaturaResultado.DiariasNaoUtilizadas__c);
        System.assertEquals(3, assinaturaResultado.DiariasUtilizadas__c);

    }

    @isTest
    static void CalcularDiariasAssinaturaFuncaoTestExcecao(){
        String idFalso = '02i05000003KXqJAAW';

        List<String> assinaturaIdFalsoTeste = new List<String>{idFalso};
        List<List<String>> listaDaListaAssinaturaIdTeste = new List<List<String>>{assinaturaIdFalsoTeste};

        Test.startTest();
        CalcularDiariasAssinaturaController.calcular(listaDaListaAssinaturaIdTeste); 
        Test.stopTest();

        List<Log__c> logsRetorno = [Select Id from Log__c where Tipo__c =: LogTipo.EXCECAO];

        System.assertEquals(1, logsRetorno.size());

    }
}
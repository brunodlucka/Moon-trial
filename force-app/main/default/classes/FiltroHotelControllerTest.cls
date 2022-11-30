@isTest
public class FiltroHotelControllerTest {
    public static final String ID_VINDI_FICTICIO = '172758';
       public static final Integer RENEW_QUANTITY_7 = 7;
    @testSetup 
    public static void setup(){
        Account acc = TestUtils.criarConta(false);
        acc.Numero_do_Documento_1__c = '39137050826';
        insert acc;
        Contact c = TestUtils.criarContato(acc, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(false, acc, contratoPai, bookPadraoId);
        contratoFilho.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        insert contratoFilho;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.IdVindi__c = ID_VINDI_FICTICIO;
        produto.Valor_Maximo__c = 500;
        insert produto;

        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, acc, produto, contratoFilho);
        assinaturaAtual.SBQQ__RenewalQuantity__c = RENEW_QUANTITY_7;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);
    }

    @isTest 
    static void sucessoObterInformacoesTest() {
        Test.startTest();
        FiltroHotelController.Resposta resposta = FiltroHotelController.obter(TestUtils.obterPrimeiroCasoEncontrado().Id);
        Test.stopTest();

        System.debug('regimesDeAlimentacao >>> ' + JSON.serialize(resposta.regimesDeAlimentacao));

        System.assertEquals(1, resposta.assinaturas.size());
        System.assertEquals('Completo Duplo', resposta.assinaturas[0].nomeDoProduto);
        System.assert(!resposta.produtos.isEmpty(), 'Deveria ter retornado produtos');
        System.assertEquals(5, resposta.regimesDeAlimentacao.size());
    }

    @isTest
    static void excecaoAoObterAssinaturasTest() {
        String idFalso = 'a1O880000001qz3EAA';

        Test.startTest();
        FiltroHotelController.Resposta resposta = FiltroHotelController.obter(idFalso);
        Test.stopTest();

        System.assert(resposta.assinaturas.isEmpty(), 'Não deveria ter retornado nenhuma assinatura');
        System.assert(resposta.produtos.isEmpty(), 'Não deveria ter retornado nenhum produto');

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    static void excecaoAoObterProdutosTest() {
        Product2 product = [SELECT Id FROM Product2];
        delete product;

        Test.startTest();
        FiltroHotelController.Resposta resposta = FiltroHotelController.obter(TestUtils.obterPrimeiroCasoEncontrado().Id);
        Test.stopTest();

        System.assert(resposta.produtos.isEmpty(), 'Não deveria ter retornado nenhum produto');

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}
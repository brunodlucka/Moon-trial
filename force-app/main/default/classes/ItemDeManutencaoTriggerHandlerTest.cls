@isTest
public class ItemDeManutencaoTriggerHandlerTest {
    @TestSetup
    static void makeData() {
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
    }

    @isTest
    public static void deveAcionarOTriggerHandlerDoItemDeManutencaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Item_de_manutencao__c itemDeManut = new Item_de_manutencao__c();
        itemDeManut.Assinatura__c = assinatura.Id;
        itemDeManut.Conta__c = conta.Id;
        itemDeManut.Caso__c = caso.Id;
        itemDeManut.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManut.Valor__c = 1000;

        Test.startTest();
        insert itemDeManut;
        Test.stopTest();
    }
}
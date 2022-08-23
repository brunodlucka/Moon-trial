@isTest
public class AttachmentRepositoryTest {

    private static final String APPLICATION_PDF = 'application/pdf';

    @TestSetup
    public static void criarDadosTesteConsulta(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        Attachment anexo = TestUtils.criarAnexo(true, contratoFilho.Id, APPLICATION_PDF);
    }

    @isTest
    public static void obterPorParentIdsEContentTypeTest() {
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        
        Test.startTest();
        List<Attachment> anexos = new AttachmentRepository().obterPor(new List<String>{contratoFilho.Id}, APPLICATION_PDF);
        Test.stopTest();

        System.assert(!anexos.isEmpty(), 'Deveria ter pelo menos um anexo');
    }
}
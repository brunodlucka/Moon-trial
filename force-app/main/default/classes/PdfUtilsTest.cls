@isTest
public class PdfUtilsTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = testUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c cartaCredito = TestUtils.criarCartaDeCredito(caso, 50000);
        insert cartaCredito;
    }
    @IsTest
    static void criarPdfTest(){
        Case caso = [Select Id, AccountId From Case Limit 1];
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();

        PageReference pageRef = Page.CartaCreditoPdf;
        Test.setCurrentPage(pageRef);

        Map<Id, ContentVersion> contentVersionPorIdCartaMap = new Map<Id, ContentVersion>();

        Test.startTest();
        contentVersionPorIdCartaMap = PdfUtils.criarPdf(pageRef,
                                                        'Carta de Crédito.pdf',
                                                        cartaCredito.Id,
                                                        contentVersionPorIdCartaMap);
        Test.stopTest();
        
        System.assert(contentVersionPorIdCartaMap.size() == 1);
    }
    @IsTest
    static void criarContentVersionTest(){
        Case caso = [Select Id, AccountId From Case Limit 1];
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();

        PageReference pageRef = Page.CartaCreditoPdf;
        Test.setCurrentPage(pageRef);

        Map<Id, ContentVersion> contentVersionPorIdCartaMap = new Map<Id, ContentVersion>();

        contentVersionPorIdCartaMap = PdfUtils.criarPdf(pageRef,
                                                        'Carta de Crédito.pdf',
                                                        cartaCredito.Id,
                                                        contentVersionPorIdCartaMap);
        Test.startTest();
        Set<Id> setTest = PdfUtils.criarContentVersion(contentVersionPorIdCartaMap);
        Test.stopTest();
        
        System.assert(setTest.size() == 1);
    }
    @IsTest
    static void vincularPdfNoObjetoTest(){
        Case caso = [Select Id, AccountId From Case Limit 1];
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();

        PageReference pageRef = Page.CartaCreditoPdf;
        Test.setCurrentPage(pageRef);

        Map<Id, ContentVersion> contentVersionPorIdCartaMap = new Map<Id, ContentVersion>();

        contentVersionPorIdCartaMap = PdfUtils.criarPdf(pageRef,
                                                        'Carta de Crédito.pdf',
                                                        cartaCredito.Id,
                                                        contentVersionPorIdCartaMap);
        
        Set<Id> idsContentVersion = PdfUtils.criarContentVersion(contentVersionPorIdCartaMap);
        Test.startTest();
        PdfUtils.vincularPdfNoObjeto(idsContentVersion, new Set<Id>{cartaCredito.Id}, contentVersionPorIdCartaMap);
        Test.stopTest();
        
        ContentDocumentLink contentDocumentLinkTest = [Select Id From ContentDocumentLink Where LinkedEntityId =: cartaCredito.Id Limit 1];

        System.assert(contentDocumentLinkTest != null);
    }
}
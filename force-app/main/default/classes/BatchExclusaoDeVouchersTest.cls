@isTest
public without sharing class BatchExclusaoDeVouchersTest {
    @TestSetup
    static void makeData(){

        Blob pdfBlob = Blob.valueOf('TESTE');

        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'voucher-RES000000-0000.pdf';
        contentVersion.PathOnClient = 'voucher-RES000000-0000.pdf';
        contentVersion.VersionData = pdfBlob;
        insert contentVersion;

    }

    @isTest 
    static void queryPadraoTeste(){
        BatchExclusaoDeVouchers exclusaoVouchers = new BatchExclusaoDeVouchers();

        Test.startTest();
            Database.executeBatch(exclusaoVouchers);
        Test.stopTest();

        ContentDocument contentDocument = [SELECT Id FROM ContentDocument LIMIT 1];

        System.assertEquals(true, (contentDocument != null), 'Deveriam existir Content Documents!');
    }

    @isTest 
    static void queryAlternativaTeste(){

        String query = 'SELECT Id FROM ContentDocument';
        BatchExclusaoDeVouchers exclusaoVouchers = new BatchExclusaoDeVouchers(query);

        Test.startTest();
            Database.executeBatch(exclusaoVouchers);
        Test.stopTest();

        List<ContentDocument> contentDocument = [SELECT Id FROM ContentDocument LIMIT 1];

        System.assertEquals(true, (!(contentDocument.size() > 0)), 'Não deveriam existir Content Documents!');
    }

}
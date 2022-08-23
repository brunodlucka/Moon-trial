@isTest
public class ContentVersionRepositoryTest {
    @TestSetup
    static void makeData(){
        ContentVersion itemContentVersion = new ContentVersion();
        itemContentVersion.ContentLocation = 'S'; 
        itemContentVersion.PathOnClient = '.pdf';
        itemContentVersion.Title = 'test';
        itemContentVersion.VersionData = Blob.valueOf('Fake');
        insert itemContentVersion;
    }
    @isTest
    static void obterPorSetId(){
        ContentVersion contentVersionItem = [Select Id 
                                             From ContentVersion 
                                             Limit 1];
        Set<Id> setIdTest = new Set<Id>{contentVersionItem.Id};

        Test.startTest();
        List<ContentVersion> contentVersionTest = new ContentVersionRepository().obterPorSetId(setIdTest);
        Test.stopTest();

        System.assert(contentVersionTest.size() != 0);
    }
}
public class ContentVersionRepository extends AbstractRepository {
    public List<ContentVersion> obterPorSetId(Set<Id> idsContentVersion) {
        return [SELECT Id, 
                       ContentDocumentId 
                FROM ContentVersion 
                WHERE Id =: idsContentVersion];
    }
}
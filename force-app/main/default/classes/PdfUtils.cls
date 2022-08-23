public class PdfUtils {
    public static Map<Id, ContentVersion> criarPdf(PageReference pageRef, String nomeDoPdf, Id idRelacionadoAoPdf, Map<Id, ContentVersion> idObjectToContentVersion){
        pageRef.setRedirect(true);
        Blob blodData = !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');
        if(String.valueOf(blodData) != 'Blob[0]'){
            ContentVersion itemContentVersion = new ContentVersion();
            itemContentVersion.ContentLocation = 'S'; 
            itemContentVersion.PathOnClient = '.pdf';
            itemContentVersion.Title = nomeDoPdf;
            itemContentVersion.VersionData = blodData;
            idObjectToContentVersion.put(idRelacionadoAoPdf, itemContentVersion);
            return idObjectToContentVersion;
        }
        return idObjectToContentVersion;
    }
    
    public static Set<Id> criarContentVersion(Map<Id, ContentVersion> idObjectToContentVersion){
        Set<Id> idsContentVersion = new Set<Id>();
        if(idObjectToContentVersion.size() > 0){
            insert idObjectToContentVersion.values();
            for(ContentVersion conVer : idObjectToContentVersion.values()){
                idsContentVersion.add(conVer.Id);
            }
        }
        return idsContentVersion;
    }

    public static void vincularPdfNoObjeto(Set<Id> idsContentVersion, Set<Id> objetoIds,  Map<Id, ContentVersion> idObjectToContentVersion){
        if(idObjectToContentVersion.size() > 0){
            List<ContentVersion> conVerList = new ContentVersionRepository().obterPorSetId(idsContentVersion);
            Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>(conVerList);
            List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
            for(Id objetoId : objetoIds){
                ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
                contentDocumentLink.ContentDocumentId = contentVersionMap.get(idObjectToContentVersion.get(objetoId).Id).ContentDocumentId;
                contentDocumentLink.LinkedEntityId = objetoId;
                contentDocumentLink.ShareType = 'V';
                contentDocumentLink.Visibility = 'InternalUsers';
                contentDocumentLinkList.add(contentDocumentLink);
            }
            insert contentDocumentLinkList;
        }
    }
}
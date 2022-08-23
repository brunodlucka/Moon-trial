/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Attachment
 * @Data: 27/04/2022
 */

public class AttachmentRepository extends AbstractRepository {

    public List<Attachment> obterPor(List<String> recordsIds, String contentType) {
        return [SELECT Id,
                        Name,
                        Body,
                        ParentId,
                        ContentType
                    FROM Attachment
                    WHERE ParentId IN: recordsIds
                    AND ContentType =: contentType];
    }
}
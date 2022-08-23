/**
 * @Author: John Lima
 * @Descrição: Responsável por extrair as informações recebidas pelo webhook. O campo event.data é serializado nesse ponto pois a desserialização dele é responsabilidade das classes específicas.
 * @Data: 09/11/21
 */

public class WebHookDeserializePayload {
    /*Campos do payload da Vindi*/
    private static final String FIELD_EVENT = 'event';
    private static final String FIELD_TYPE = 'type';
    private static final String FIELD_DATA = 'data';
    /*Campos do payload da Vindi*/

    private String payload;

    public WebHookDeserializePayload(String payload) {
        this.payload = payload;
    }

    public WebHookData deserialize() {
        Map<String, Object> requestMap = (Map<String, Object>) JSON.deserializeUntyped(payload);

        WebHookData.Event event = new WebHookData.Event();
        Map<String, Object> root = (Map<String, Object>)requestMap.get(FIELD_EVENT);
        event.type = root.get(FIELD_TYPE).toString();
        event.data = Json.serialize(root.get(FIELD_DATA));

        WebHookData data = new WebHookData();
        data.event = event;
        return data;
    }
}
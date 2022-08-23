/**
 * @Author: John Lima
 * @Descrição: Controller que recebe as requisições do webhook vindi.
 * @Data: 09/11/21
 */

@RestResource (urlMapping = '/montreal/pushwebhook/*')
global without sharing class WebHookController {

@HttpPost  
global static void handleNotification() {
        try {
            String payload = RestContext.request.requestBody.toString();
            WebHookData data = new WebHookDeserializePayload(payload).deserialize();
            new WebHookActionFactory(data.event.type).instance().execute(data);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }
}
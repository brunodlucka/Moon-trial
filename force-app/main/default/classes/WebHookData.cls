/**
 * @Author: John Lima
 * @Descrição: Dados base do retorno do webhook da vindi. Utilizado pela factory pra delegar a ação pra classe correta com base no campo type.
 * @Data: 09/11/21
 */

public class WebHookData {
    public Event event { get; set; }

    public class Event {
        public string type { get; set; }
        public String data { get; set; }
    }

}
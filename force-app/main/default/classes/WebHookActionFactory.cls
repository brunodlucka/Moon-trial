/**
 * @Author: John Lima
 * @Descrição: Factory que com base no campo type é responsável por delegar a ação de tratativa do webhook recebido para a classe correta.
 * @Data: 09/11/21
 */
public class WebHookActionFactory {
    private static final String CLASSE_INEXISTENTE_EXCEPTION = 'Não há classe responsável por tratar o fluxo [{0}] ';
    private static Map<String, Type> action;
    private String eventType;

    static {
         action = new Map<String, Type>();
         action.put(WebHookEventType.BILL_CREATED, WebHookFaturaEmitidaUseCase.class);
         action.put(WebHookEventType.CHARGE_REJECTED, WebHookCobrancaRejeitadaUseCase.class);
         action.put(WebHookEventType.BILL_PAID, WebHookFaturaPagaUseCase.class);
         action.put(WebHookEventType.BILL_CANCELLED, WebHookFaturaCanceladaFactoryUseCase.class);
         action.put(WebHookEventType.CHARGE_CANCELED, WebHookCobrancaCanceladaUseCase.class);
    }

    public WebHookActionFactory(String eventType) {
        this.eventType = eventType;
    }

    public IWebHookActionUseCase instance() {
        Type classType = action.get(eventType);
        if(classType == null)
            throw new GenericException(String.format(CLASSE_INEXISTENTE_EXCEPTION, new List<Object> {eventType}));

        return (IWebHookActionUseCase)classType.newInstance();
    }
}
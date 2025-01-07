/**
 * @Author: John Lima
 * @Descrição: Tipo de eventos recebidos no webhook.
 * @Data: 09/11/21
 */

public class WebHookEventType {
    public static final String CHARGE_REJECTED = 'charge_rejected';
    public static final String BILL_PAID = 'bill_paid';
    public static final String BILL_CANCELLED = 'bill_canceled';
    public static final String CHARGE_CANCELED = 'charge_canceled';
    public static final String BILL_CREATED = 'bill_created';
}
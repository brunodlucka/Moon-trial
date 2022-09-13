public class EmailDeVoucherDeReservaBotController {

    @InvocableMethod
    public static List<Boolean> executar(List<Resgate__c> reserva) {
        try {
            Resgate__c reservaEnriquecida = new ResgateRepository().obterPorId(reserva.get(0).Id);
            return new List<Boolean>{new EmailDeVoucherDeReserva(new ResgateWrapper(reservaEnriquecida)).enviar()};
        }
        catch (Exception ex) {
            new Log().excecao(ex);
            return new List<Boolean>{false};
        }
    }
}
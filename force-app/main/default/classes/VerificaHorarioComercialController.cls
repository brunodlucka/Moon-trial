public class VerificaHorarioComercialController {

    @InvocableMethod (label = 'Verifica se a chamada está dentro do horário comercial recebido')
    public static List<Boolean> executar(List<String> nome) {
        try {
            String nomeHorarioComercial = nome.get(0);

            BusinessHours bh = new BusinessHoursRepository().obterPorNome(nomeHorarioComercial);

            return new List<Boolean>{BusinessHours.isWithin(bh.Id, Datetime.now())};
        }
        catch (Exception ex) {
            new Log().excecao(ex);
            return new List<Boolean>{false};
        }
    }
}
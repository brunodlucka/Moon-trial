public class QuartoTarifadoOmnibees {
    private Integer idDaTarifa;
    private Integer idDoQuarto;
    private Datetime dataDeCheckIn;
    private Datetime dataDeCheckOut;

    public void definirIdDaTarifa (Integer idDaTarifa) {
        this.idDaTarifa = idDaTarifa;
    }
    
    public void definirIdDoQuarto (Integer idDoQuarto) {
        this.idDoQuarto = idDoQuarto;
    }

    public Integer obterIdDaTarifa () {
        return idDaTarifa;
    }
    
    public Integer obterIdDoQuarto () {
        return idDoQuarto;
    }

    public void definirDataDeCheckIn(Datetime dataDeCheckIn) {
        this.dataDeCheckIn = dataDeCheckIn;
    }

    public void definirDataDeCheckOut(Datetime dataDeCheckOut) {
        this.dataDeCheckOut = dataDeCheckOut;
    }

    public Datetime obterDataDeCheckIn() {
        return this.dataDeCheckIn;
    }

    public Datetime getDataDeCheckOut() {
        return this.dataDeCheckOut;
    }
}
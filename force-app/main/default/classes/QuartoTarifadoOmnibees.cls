public class QuartoTarifadoOmnibees {
    private Integer idDaTarifa;
    private Integer idDoQuarto;
    private Integer quantidadeDeQuartos;
    private Datetime dataDeCheckIn;
    private Datetime dataDeCheckOut;
    //DEFEITO 2431555 - Kaiser - 30/08/2022 - inicio 
    private String politica;
    private String regimeAlimentacao;
    //DEFEITO 2431555 - Kaiser - 30/08/2022 - final

    public void definirIdDaTarifa (Integer idDaTarifa) {
        this.idDaTarifa = idDaTarifa;
    }
    
    public void definirIdDoQuarto (Integer idDoQuarto) {
        this.idDoQuarto = idDoQuarto;
    }

    public void definirQuantidadeDeQuartos (Integer quantidadeDeQuartos) {
        this.quantidadeDeQuartos = quantidadeDeQuartos;
    }
    
    //DEFEITO 2431555 - Kaiser - 30/08/2022 - inicio
    public void definirPolitica (String politica) {
        this.politica = politica;
    }    

    public void definirRegimeAlimentacao (String regimeAlimentacao) {
        this.regimeAlimentacao = regimeAlimentacao;
    }
    
    public String obterPolitica () {
        return politica;
    }    

    public Integer obterQuantidadeDeQuartos  () {
        return quantidadeDeQuartos;
    }   

    public String obterRegimeAlimentacao () {
        return regimeAlimentacao;
    }    
    //DEFEITO 2431555 - Kaiser - 30/08/2022 - final    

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
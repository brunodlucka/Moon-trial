public class QuartoTarifadoOmnibees {

    private Integer idDaTarifa;
    private Integer idDoQuarto;
    private Integer quantidadeDeQuartos;
    private Datetime dataDeCheckIn;
    private Datetime dataDeCheckOut;
    private String politica;
    private String regimeAlimentacao;
    private String extrasIncluidos;
    private Integer quantidadeDeAdultos;
    private Integer quantidadeDeCriancas;
    private Boolean amountIncludingMarkup;
    private Boolean amountIsPackage;
    private Integer roomStayCandidateRPH;
    private Decimal totalAfterTax;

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

    public void definirExtrasIncluidos(String extrasIncluidos) {
        this.extrasIncluidos = extrasIncluidos;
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

    public String obterExtrasIncluidos() {
        return extrasIncluidos;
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

    public void definirRoomStayCandidateRPH(Integer roomStayCandidateRPH) {
        this.roomStayCandidateRPH = roomStayCandidateRPH;
    }

    public Integer obterRoomStayCandidateRPH() {
        return this.RoomStayCandidateRPH;
    }

    public Datetime obterDataDeCheckIn() {
        return this.dataDeCheckIn;
    }

    public Datetime getDataDeCheckOut() {
        return this.dataDeCheckOut;
    }

    public void definirQuantidadeDeAdultos(Integer quantidadeDeAdultos)
    {
        this.quantidadeDeAdultos = quantidadeDeAdultos;
    }

    public void definirQuantidadeDeCriancas(Integer quantidadeDeCriancas)
    {
        this.quantidadeDeCriancas = quantidadeDeCriancas;
    }

    public void definirAmountIncludingMarkup(Boolean amountIncludingMarkup)
    {
        this.amountIncludingMarkup = amountIncludingMarkup;
    }    

    public void definirAmountIsPackage(Boolean amountIsPackage)
    {
        this.amountIsPackage = amountIsPackage;
    }

    public void definirTotalAfterTax(Decimal totalAfterTax) {
        this.totalAfterTax = totalAfterTax;
    }

    public Decimal obterTotalAfterTax() {
        return this.totalAfterTax;
    }

    public Integer obterQuantidadeDeAdultos()
    {
        return quantidadeDeAdultos;
    }  

    public Integer obterQuantidadeDeCriancas()
    {
        return quantidadeDeCriancas;
    }

    public Boolean obterAmountIncludingMarkup()
    {
        return amountIncludingMarkup;
    } 

    public Boolean obterAmountIsPackage()
    {
        return amountIsPackage;
    } 
}
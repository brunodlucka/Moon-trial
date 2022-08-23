public class ControleAdimplenciaVindiUseCase {
    public AccountRepository repositiorioDeConta;
    public CobrancaVindiCallout cobrancaVindiCallout;

    public ControleAdimplenciaVindiUseCase () {
        repositiorioDeConta = new AccountRepository();
        cobrancaVindiCallout = new CobrancaVindiCallout();
    }

    public Boolean consultar (String idVindi) {
        CobrancaVindiCallout.ChargeResponse resposta = cobrancaVindiCallout.consultarCobrancasAbertasPeloIdDoCliente(idVindi);
        
        return resposta.naoTemCobrancas();
    }

}
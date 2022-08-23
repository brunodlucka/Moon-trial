public class ReemissaoDeCobrancaAbertaVindiFacade {    
    private CobrancaVindiCallout callout;

    public ReemissaoDeCobrancaAbertaVindiFacade () {
        callout = new CobrancaVindiCallout();
    }

    private CobrancaVindiCallout.Charge criarCobrancaDeBoleto () {
        CobrancaVindiCallout.Charge cobranca = new CobrancaVindiCallout.Charge();

        cobranca.payment_method_code = CobrancaVindiCallout.BOLETO_CODIGO_DE_METODO_DE_PAGAMENTO;

        return cobranca;
    }

    private CobrancaVindiCallout.Charge reemitirCobrancaParaBoletoPeloId (String idDaCobranca) {
        CobrancaVindiCallout.Charge cobrancaParaReemetir = criarCobrancaDeBoleto();

        CobrancaVindiCallout.ChargeResponse respostaDeCobranca = callout.reemitirCobranca(
            cobrancaParaReemetir, idDaCobranca
        );

        return respostaDeCobranca.charge;
    }

    public List<CobrancaVindiCallout.Charge> reemitirPeloIdDoCliente (String idDoCliente) {
        CobrancaVindiCallout.ChargeResponse respostaDeCobrancasAbertas = callout.consultarCobrancasAbertasPeloIdDoCliente(idDoCliente);

        List<CobrancaVindiCallout.Charge> cobrancasEmBoleto = new List<CobrancaVindiCallout.Charge>();

        for (CobrancaVindiCallout.Charge cobrancaAberta : respostaDeCobrancasAbertas.charges) {
            if (cobrancaAberta.isBoleto()) {
                cobrancasEmBoleto.add(cobrancaAberta);
            } else {
                CobrancaVindiCallout.Charge cobrancaReemitida = reemitirCobrancaParaBoletoPeloId(cobrancaAberta.id);
                
                cobrancasEmBoleto.add(cobrancaReemitida);
            }
        }

        callout.salvarLogs();

        return cobrancasEmBoleto;
    }
}
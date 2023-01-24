public class ControleAdimplenciaVindiUseCase {
    public AccountRepository repositiorioDeConta;
    public CobrancaVindiCallout cobrancaVindiCallout;

    private static final Boolean ADIMPLENTE = true;
    private static final Boolean INADIMPLENTE = false;

    public ControleAdimplenciaVindiUseCase () {
        repositiorioDeConta = new AccountRepository();
        cobrancaVindiCallout = new CobrancaVindiCallout();
    }

    public Boolean consultarPeloIdDaConta (String idDaConta) {
        Account conta = repositiorioDeConta.obterPorId(idDaConta);

        if (conta == null) {
            throw new ContaNaoEncontradaException('A conta `' + idDaConta + '` não foi encontrada.');
        }

        if (conta.Id_Vindi__c == null) {
            throw new ContaSemIdVindiException('O ID da Vindi está nulo.');
        }

        return consultar(conta.Id_Vindi__c);
    }

    public Boolean consultar(String idVindi) {
        CobrancaVindiCallout.ChargeResponse resposta = cobrancaVindiCallout.consultarCobrancasAbertasPeloIdDoCliente(idVindi);

        if (resposta.naoTemCobrancas()) {return ADIMPLENTE;}

        for(CobrancaVindiCallout.Charge cobranca : resposta.charges) {
            if(atendeuRequisitosParaSerConsideradoInadimplente(cobranca)) {
                return INADIMPLENTE;
            }
        }
        return ADIMPLENTE;
    }

    private Boolean atendeuRequisitosParaSerConsideradoInadimplente(CobrancaVindiCallout.Charge cobranca) {
        return 
        cobranca.isCartaoDeCredito()
        ||
        cobranca.isBoleto()
        ||
        (cobranca.isDebitoEmConta() && cobranca.due_at < obterDataDeVencimentoParametrizada());
    }

    private Datetime obterDataDeVencimentoParametrizada() {
        Datetime dataHoraAtual = Datetime.now(); 
        Datetime dataHoraAtualLocal = Datetime.newInstanceGMT(dataHoraAtual.date(), dataHoraAtual.time()); 

        return dataHoraAtualLocal.addDays(-ConfiguracaoEmpresaUtils.obterDiaParaConsultarAdimplencia());
    }

    public class ContaSemIdVindiException extends Exception {}
    public class ContaNaoEncontradaException extends Exception {}
}
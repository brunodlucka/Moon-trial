public class ControleAdimplenciaVindiUseCase {
    public AccountRepository repositiorioDeConta;
    public CobrancaVindiCallout cobrancaVindiCallout;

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
        
        return resposta.naoTemCobrancas();
    }

    public class ContaSemIdVindiException extends Exception {}
    public class ContaNaoEncontradaException extends Exception {}
}
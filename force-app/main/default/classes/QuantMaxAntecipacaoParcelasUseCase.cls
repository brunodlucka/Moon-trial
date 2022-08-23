public class QuantMaxAntecipacaoParcelasUseCase {
    private AccountRepository repositorioDeConta;
    private ObterItensDeProdutoPorAssinaturaCallout obterItensDeProdutoPorAssinaturaCallout;

    public QuantMaxAntecipacaoParcelasUseCase (
        AccountRepository repositorioDeConta,
        ObterItensDeProdutoPorAssinaturaCallout obterItensDeProdutoPorAssinaturaCallout
    ) {
        this.repositorioDeConta = repositorioDeConta;
        this.obterItensDeProdutoPorAssinaturaCallout = obterItensDeProdutoPorAssinaturaCallout;
    }

    private String obterIdDaAssinaturaVindi (Id idDaConta) {
        Account conta = repositorioDeConta.obterPorId(idDaConta);

        if (conta == null) {
            throw new QuantMaxAntecipacaoParcelasException('Não foi possível encontrar a conta `' + idDaConta + '`.');
        }

        String idDaAssinaturaVindi = conta.Id_Assinatura_Vindi__c;

        if (idDaAssinaturaVindi == null) {
            throw new QuantMaxAntecipacaoParcelasException('O ID de assinatura Vindi da conta `' + idDaConta + '` está nulo.');
        }

        return idDaAssinaturaVindi;
    }

    private List<ItemDeProduto> obterItensDeProduto (String idDaAssinaturaVindi) {
        ObterItensDeProdutoPorAssinaturaResponse resposta = obterItensDeProdutoPorAssinaturaCallout.obterPorAssinatura(idDaAssinaturaVindi);

        return resposta.obterItensDeProduto();
    }

        
    private Integer obterQuantidadeMaximaDeAntecipacao (List<ItemDeProduto> itensDeProduto) {
        Integer quantidadeMaximaDeAntecipacao = 0;

        for (ItemDeProduto itemDeProduto : itensDeProduto) {
            Integer quantidadeDeParcelasRestantes = itemDeProduto.obterQuantidadeDeParcelasRestantes();

            if (quantidadeDeParcelasRestantes > quantidadeMaximaDeAntecipacao) {
                quantidadeMaximaDeAntecipacao = quantidadeDeParcelasRestantes;
            }
        }

        return quantidadeMaximaDeAntecipacao;
    }

    public Integer executar (Id idDaConta) {
        String idDaAssinaturaVindi = obterIdDaAssinaturaVindi(idDaConta);

        List<ItemDeProduto> itensDeProduto = obterItensDeProduto(idDaAssinaturaVindi);

        return obterQuantidadeMaximaDeAntecipacao(itensDeProduto);
    }

    public interface ObterItensDeProdutoPorAssinaturaCallout {
        ObterItensDeProdutoPorAssinaturaResponse obterPorAssinatura(String idDaAssinaturaVindi);
    }

    public interface ObterItensDeProdutoPorAssinaturaResponse {
        List<ItemDeProduto> obterItensDeProduto();
    }

    public interface ItemDeProduto {
        Integer obterQuantidadeDeParcelasRestantes();
    }

    class QuantMaxAntecipacaoParcelasException extends Exception {}
}
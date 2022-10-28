@RestResource(urlMapping = '/v1/redefinicao-de-senha')
global class RedefinirSenhaDeComunidadeController {
    @HttpPost
    global static Resposta redefinir () {
        try {
            String idDaConta = RestUtil.obterIdDaContaDaRequisicaoAtual();
            
            if (String.isBlank(idDaConta)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `conta` está nulo ou vazio.');
            }
            
            String idDoProtocolo = RestUtil.obterIdDoProtocoloDaRequisicaoAtual();

            if (String.isBlank(idDoProtocolo)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `protocolo` está nulo ou vazio.');
            }
            
            RedefinirSenhaDeComunidadeUseCase casoDeUsoRedefinirSenhaDeComunidade = new RedefinirSenhaDeComunidadeUseCase();

            casoDeUsoRedefinirSenhaDeComunidade.executar(idDaConta, idDoProtocolo);

            return new Sucesso();
        }
        catch (Exception e) {
            new Log().excecao(e);

            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            
            return new Falha(e.getMessage());
        }
    }

    global interface Resposta {}

    global class Sucesso implements Resposta {}

    global class Falha implements Resposta {
        global String mensagem;
        
        Falha (String mensagem) {
            this.mensagem = mensagem;
        }
    }
}
@RestResource(urlMapping = '/v1/envio-de-boletos')
global class EnvioDeBoletosController {        
    @HttpPost
    global static Resposta enviar () {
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

            EnvioDeBoletosUseCase casoDeUsoDeEnvioDeBoletos = new EnvioDeBoletosUseCase();
            
            casoDeUsoDeEnvioDeBoletos.executar(idDaConta, idDoProtocolo);

            return new Sucesso();
        } catch (Exception e) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);

            new Log().excecao(e);

            return new Falha(e.getMessage());
        }
    }

    global interface Resposta {}
    
    global class Sucesso implements Resposta {}

    global class Falha implements Resposta {
        global String mensagem;

        public Falha (String mensagem) {
            this.mensagem = mensagem;
        }
    }
}
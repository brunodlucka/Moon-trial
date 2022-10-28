@RestResource (urlMapping = '/v1/email-voucher-reserva')
global with sharing class EmailDeVoucherDeReservaUraController {

    @HttpPost
    global static Resposta executar() {
        try {
            String idDaConta = RestUtil.obterIdDaContaDaRequisicaoAtual();
            String idDoProtocolo = RestUtil.obterIdDoProtocoloDaRequisicaoAtual();

            if (String.isBlank(idDaConta)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);
                return new Falha('O parâmetro `conta` está nulo ou vazio.');
            }

            if (String.isBlank(idDoProtocolo)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);
                return new Falha('O parâmetro `protocolo` está nulo ou vazio.');
            }

            Resposta resposta = new Resposta();

            EmailDeVoucherDeReservaUraUseCase.Retorno retorno = new EmailDeVoucherDeReservaUraUseCase(idDaConta, idDoProtocolo).executar();
            resposta.converterDo(retorno);

            return resposta;
        }

        catch (EmailDeVoucherDeReservaUraUseCase.ContaNaoEncontradaException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            return new Falha(ex.getMessage());
        }

        catch (EmailDeVoucherDeReservaUraUseCase.ProtocoloNaoEncontradoException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            return new Falha(ex.getMessage());
        }

        catch (EmailDeVoucherDeReservaUraUseCase.ResgateNaoEncontradoException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            return new Falha(ex.getMessage());
        }

        catch (Exception ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            new Log().excecao(ex);
            return new Falha(ex.getMessage());
        }
    }

    global virtual class Resposta {
        public Boolean sucesso;
        public String mensagem;
        public List<String> vouchersEnviados;
        public List<String> falha;

        public Resposta() {
            this.vouchersEnviados = new List<String>();
            this.falha = new List<String>();
        }

        public void converterDo(EmailDeVoucherDeReservaUraUseCase.Retorno retorno) {
            this.sucesso = retorno.sucesso;
            this.mensagem = retorno.mensagem;
            this.vouchersEnviados = retorno.vouchersEnviados;
            this.falha = retorno.falha;
        }
    }

    global class Falha extends Resposta {

        public Falha(String mensagem) {
            this.sucesso = false;
            this.mensagem = mensagem;
        }
    }
}
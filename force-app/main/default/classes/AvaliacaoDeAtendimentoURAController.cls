@RestResource(urlMapping='/v1/avaliacao-atendimento')
global class AvaliacaoDeAtendimentoURAController {
    @HttpPost
    global static Resposta executar(String idDaConta, String idDoProtocolo, Integer notaDoAtendimento, Integer probabilidadeDeIndicacao) {
        try {  
            
            if (String.isBlank(idDaConta)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `idDaConta` está nulo ou vazio.');
            }
            if (String.isBlank(idDoProtocolo)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `idDoProtocolo` está nulo ou vazio.');
            }
            if (notaDoAtendimento == null) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `notaDoAtendimento` está nulo ou vazio.');
            }
            if (probabilidadeDeIndicacao == null) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `probabilidadeDeIndicacao` está nulo ou vazio.');
            }
            
            new AvaliacaoDeAtendimentoUseCase(idDaConta, idDoProtocolo, notaDoAtendimento, probabilidadeDeIndicacao).executar();
                        
            return new Sucesso();
        }
        catch (AvaliacaoDeAtendimentoUseCase.ContaNaoEncontradaException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            
            return new Falha(ex.getMessage());
        }
        catch (AvaliacaoDeAtendimentoUseCase.ProtocoloNaoEncontradoException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            
            return new Falha(ex.getMessage());
        }
        catch (Exception e) {
            new Log().excecao(e);

            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            
            return new Falha(e.getMessage());
        }
    }

    global abstract class Resposta {
       public Boolean sucesso;
       public String mensagem;
    }

    global class Sucesso extends Resposta {
        public Sucesso(){
            this.sucesso = true;
            this.mensagem = 'As informações foram inseridas com sucesso!';
        }
    }

    global class Falha extends Resposta {
        public Falha(String mensagem){
            this.sucesso = false;
            this.mensagem = mensagem;
        }
    }
}
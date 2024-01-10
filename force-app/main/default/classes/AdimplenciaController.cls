@RestResource(urlMapping='/v1/adimplencia')
global class AdimplenciaController {        
	@HttpGet
    global static Resposta obterAdimplencia () {
        try {
            String idDaConta = RestUtil.obterIdDaContaDaRequisicaoAtual();   
            
            if (String.isBlank(idDaConta)) {
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.BAD_REQUEST);

                return new Falha('O parâmetro `conta` está nulo ou vazio.');
            }
            
            ControleAdimplenciaVindiUseCase controleAdimplenciaVindiUseCase = new ControleAdimplenciaVindiUseCase(DateTime.now());
            
            Boolean adimplente = controleAdimplenciaVindiUseCase.consultarPeloIdDaConta(idDaConta);
            
            return new Sucesso(adimplente);
        }
        catch (ControleAdimplenciaVindiUseCase.ContaNaoEncontradaException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
            
            return new Falha(ex.getMessage());
        }
        catch (ControleAdimplenciaVindiUseCase.ContaSemIdVindiException ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            
            return new Falha(ex.getMessage());
        }
        catch (Exception e) {
            new Log().excecao(e);

            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            
            return new Falha(e.getMessage());
        }
    }

    global interface Resposta {}

    global class Sucesso implements Resposta {
        global Boolean adimplente;
        
        Sucesso (Boolean adimplente) {
            this.adimplente = adimplente;
        }
    }
    
    global class Falha implements Resposta {
        global String mensagem;
        
        Falha (String mensagem) {
            this.mensagem = mensagem;
        }
    }
}
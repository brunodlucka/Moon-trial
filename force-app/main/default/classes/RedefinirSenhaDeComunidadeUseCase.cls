public class RedefinirSenhaDeComunidadeUseCase {
    private final String ID_EXTERNO_DO_ASSUNTO = IdExternoDeAdministracaodeAssuntos.REDEFINICAO_DE_SENHA;

    private CaseFactory fabricaDeCaso;
    private CaseRepository repositorioDeCaso;
    private UserRepository repositorioDeUsuario;
    private AdministracaodeAssuntosRepository repositorioDeAssunto;

    public RedefinirSenhaDeComunidadeUseCase () {
        fabricaDeCaso = new CaseFactory();
        repositorioDeCaso = new CaseRepository();
        repositorioDeUsuario = new UserRepository();
        repositorioDeAssunto = new AdministracaodeAssuntosRepository();
    }

    private User obterUsuarioPeloIdDaConta (Id idDaConta) {
        try {
            return repositorioDeUsuario.obterUsuarioPeloIdDaConta(idDaConta);
        } catch (QueryException e) {
            throw new UsuarioNaoEncontradoException('Usuário não encontrado.', e);
        }
    }

    private void redefinirSenhaDoUsuario (String idDaConta) {
        User usuario = obterUsuarioPeloIdDaConta(idDaConta);
        
        try {
            System.resetPassword(usuario.Id, true);
        } catch (Exception e) {
            throw new SenhaNaoRedefinidaException('Não foi possível redefinir a senha do usuário.', e);
        }
    }

    private void criarCasoDeRedefinicaoDeSenha (String idDaConta, String idDoProtocolo) {
        Administracao_de_Assuntos__c assunto = repositorioDeAssunto.obterPorIdExterno(ID_EXTERNO_DO_ASSUNTO);

        if (assunto == null) {
            throw new AssuntoNaoEncontradoException('Não foi possível encontrar o assunto de redefinição de senha.');
        }
        
        Case caso = fabricaDeCaso.criarCasoDeAtendimento(idDaConta, idDoProtocolo, assunto.Id);

        try {
            repositorioDeCaso.cadastrar(caso);
        } catch (DmlException e) {
            throw new CasoNaoInseridoException('Não foi possível inserir o caso de redefinição de senha.', e);
        }
    }
    
    public void executar (String idDaConta, String idDoProtocolo) {
        redefinirSenhaDoUsuario(idDaConta);
        
        criarCasoDeRedefinicaoDeSenha(idDaConta, idDoProtocolo);
    }

    class UsuarioNaoEncontradoException extends Exception {}
    class SenhaNaoRedefinidaException extends Exception {}
    class AssuntoNaoEncontradoException extends Exception {}
    class CasoNaoInseridoException extends Exception {}
}
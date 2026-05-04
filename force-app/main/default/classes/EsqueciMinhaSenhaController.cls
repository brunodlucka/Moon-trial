/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável por iniciar o processo de reset de senha do usuário de comunidade, quando o mesmo informa o CPF.
 * @Data: 14/12/2022
 */

public without sharing class EsqueciMinhaSenhaController {

    @AuraEnabled
    public static Boolean executar(String cpf) {
        try {
            User usuario = new UserRepository().obterPor(cpf.replace('.','').replace('-',''));
            if(usuario == null) {
                return false;
            }
            if(!usuario.IsActive) {
                return false;
            }

            return Site.forgotPassword(usuario.Username, 'Email_para_redefinir_senha');
        }
        catch (Exception ex) {
            new Log().excecao(ex);
            return false;
        }
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

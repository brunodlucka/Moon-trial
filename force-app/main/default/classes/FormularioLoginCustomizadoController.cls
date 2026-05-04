/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável pelo login do usuário de comunidade através do CPF.
 * @Data: 13/12/2022
 */

public without sharing class FormularioLoginCustomizadoController {

    @AuraEnabled
    public static Resposta login(String cpf, String password, String startUrl) {
        try {
            User usuario = new UserRepository().obterPor(cpf.replace('.','').replace('-',''));
            if(usuario == null) {
                return new Falha();
            }
            if(!usuario.IsActive) {
                return new Falha();
            }

            ApexPages.PageReference lgn = Site.login(usuario.Username, password, startUrl);

            return new Sucesso(lgn?.getUrl());
        }
        catch (Exception ex) {
            return new Falha();
        }
    }

    public abstract class Resposta {
        @AuraEnabled
        public Boolean logouComSucesso;
        @AuraEnabled 
        public String url;
    }

    public class Sucesso extends Resposta {

        public Sucesso(String url) {
            this.logouComSucesso = true;
            this.url = url;
        }
    }

    public class Falha extends Resposta {

        public Falha() {
            this.logouComSucesso = false;
        }
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

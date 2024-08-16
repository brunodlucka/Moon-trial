public class UserRepository extends AbstractRepository{

    public User obterUsuarioLogado() {
        List<User> loggedUser = [SELECT Id,
                                Name,
                                Phone,
                                AccountId

        FROM User
        WHERE Id =: UserInfo.getUserId()];

        if(loggedUser.size() > 0)
            return loggedUser[0];
        return null;
    }

    public User obterUsuarioParaFinalizarCaso() {
        return [SELECT Id, Name FROM User WHERE Name = 'Usuário Integração SF' LIMIT 1];
    }

    public User obterUsuarioPeloIdDaConta (Id idDaConta) {
        return [SELECT Id FROM User WHERE AccountId = :idDaConta AND Contact.Principal__c = true];
    }

    public User obterUsuarioComConta (Id idDoUsuario) {
        return [SELECT Id, Account.Id, Account.Name, Account.Id_Vindi__c, Account.Id_Assinatura_Vindi__c FROM User WHERE Id = :idDoUsuario];
    }

    public User obterPor(String cpf) {
        List<User> usuarios = [SELECT Id, Username, IsActive FROM User WHERE CPF__c =: cpf];

        if(usuarios.size() > 0)
            return usuarios[0];
        return null;
    }

    public User obterUsuarioProcessoAutomatico() {
        return [SELECT Id FROM User WHERE Alias = 'autoproc' LIMIT 1];
    }

    public List<User> obterUsuariosAtivosPorDivisao(String divisao) {
        return [SELECT Id, Name FROM User WHERE IsActive = true AND Division =: divisao];
    }
}
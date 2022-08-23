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
        return [SELECT Id, Name FROM User WHERE Name ='Usuário Integração' LIMIT 1];
    }

    public User obterUsuarioPeloIdDaConta (Id idDaConta) {
        return [SELECT Id FROM User WHERE AccountId = :idDaConta AND Contact.Principal__c = true];
    }

    public User obterUsuarioComConta (Id idDoUsuario) {
        return [SELECT Id, Account.Id, Account.Name, Account.Id_Vindi__c FROM User WHERE Id = :idDoUsuario];
    }
}
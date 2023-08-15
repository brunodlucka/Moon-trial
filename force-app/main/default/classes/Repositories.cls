public class Repositories {
    
    private static AbstractRepository accountRepository;
    

    public static AbstractRepository getAccountRepository() {
        if(Repositories.accountRepository == null) {
            Repositories.accountRepository = new AccountRepository();
        }

        return Repositories.accountRepository;
    }
}
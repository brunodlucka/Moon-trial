public class ConsultaClienteBotUseCase {

    String cpf;
    AccountRepository accountRepo;
    ContactRepository contactRepo;
    Resultado resultado;

    public static final String IDENTIFICADOR_REGEX = '(^[^@]{3}|(?!^)\\G)[^@]';

    public ConsultaClienteBotUseCase(String cpf) {
        this.cpf = cpf;
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
        this.resultado = new Resultado();
    }

    public Resultado consultar() {
        Contact contato = this.contactRepo.obterPor(this.cpf.replace('.','').replace('-',''));
        if(contato == null) {return this.resultado;}

        this.resultado.contato = contato;
        this.resultado.emailMask = contato.Email.replaceAll(IDENTIFICADOR_REGEX, '$1*');

        if(isContatoTitular(contato)) {
            this.resultado.isTitular = true;
        }

        Account conta = this.accountRepo.obterPorId(contato.AccountId);
        this.resultado.conta = conta;

        this.resultado.tipoDaConta = conta.Type;
        this.resultado.emailContaMask = conta.Email__c.replaceAll(IDENTIFICADOR_REGEX, '$1*');

        return this.resultado;
    }

    private Boolean isContatoTitular(Contact contato) {return contato.RecordTypeId == ConfiguracaoEmpresaUtils.PRINCIPAL_RT;}

    public class Resultado {
        public Contact contato;
        public Account conta;
        public Boolean isTitular = false;
        public String tipoDaConta;
        public String emailMask;
        public String emailContaMask;
    }
}
/*
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:13/10/2021
 */

public class AccountValidation {
    public static final String MSGERROR1 = label.msgCPFNaoPodeSerAlterado;
    public static final String MSGERROR2 = label.msgEmailNaoPodeSerAlterado;
    public Map<Id, Account> oldRecordMap;
    public List<Account> newRecordList;
    private ContactRepository contactRepository;

    public AccountValidation(Map<Id, Account> oldRecordMap, List<Account> newRecordList){
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
        this.contactRepository = new ContactRepository();
    }

    public void validacao() {
        set<String> setEmails = new set<String>();
        for(Account conta: newRecordList) {
            setEmails.add(conta.Email__c);
        }

        List<Contact> contatos = this.contactRepository.obterPorEmail(setEmails);
        for(Account conta: newRecordList) {
            verificarCPF(conta, oldRecordMap.get(conta.ID));
            verificarEmail(conta, oldRecordMap.get(conta.ID), contatos);
        }
    }

    private void verificarCPF(Account newAccount, Account oldAccount) {
        if(oldAccount.Numero_do_Documento_1__c != null && oldAccount.Numero_do_Documento_1__c != newAccount.Numero_do_Documento_1__c){
            newAccount.Numero_do_Documento_1__c.addError(MSGERROR1);
        }
    }

    private void verificarEmail(Account newAccount, Account oldAccount, List<Contact> contatos) {
            if(alterouEmail(newAccount, oldAccount) && existeContatoDeOutraContaOuContatoNaoPrincipalDaMesmaContaComOMesmoEmail(newAccount, contatos)) {
                newAccount.addError(MSGERROR2);
            }
    }
    
    private Boolean existeContatoDeOutraContaOuContatoNaoPrincipalDaMesmaContaComOMesmoEmail(Account newAccount, List<Contact> contatos) {//refatorar esse método
        
        for(Contact contato : contatos){
            if(newAccount.Email__c == contato.Email && (newAccount.Id != contato.AccountId || newAccount.Id == contato.AccountId && !contato.Principal__c)) {
                return true;
            }
        }
        return false;
    }
    
    private Boolean alterouEmail(Account newAccount, Account oldAccount) {
        return newAccount.Email__c != oldAccount.Email__c;
    }
}
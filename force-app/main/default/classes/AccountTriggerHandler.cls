/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Contas
 * @Data: 01/11/2021
 */
public class AccountTriggerHandler {
    public Map<Id, Account> oldRecordMap;
    public List<Account> newRecordList;
    //
    public AccountTriggerHandler() {
        this.oldRecordMap = new Map<Id, Account>();
        this.newRecordList = new List<Account>();
    }

    public void onAfterUpdate() {
        new AtualizarDadosClienteUseCase(newRecordList, oldRecordMap).executar();
    }

    public void onBeforeUpdate() {
        AccountValidation contaValidacao = new AccountValidation(oldRecordMap, newRecordList);
        contaValidacao.validacao();
    }

}
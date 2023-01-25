/**
 * @Author:john lima / Bruno Pereira
 * @Descrição: Trigger de Disparo das Contas
 * @Data: 01/11/2021
 */
public class AtualizarDadosClienteUseCase {
    public List<Account> newRecordList;
    public Map<Id, Account> oldRecordMap;

    public AtualizarDadosClienteUseCase(List<Account> newRecordList,Map<Id, Account> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
    }

    public void executar() {
        List<String> contasAAtualizarNaVindi = obterListaDeContasAAtualizar(oldRecordMap, newRecordList);
        if(contasAAtualizarNaVindi.size() == 0)
            return;

		System.enqueueJob(new AtualizarDadosCliente(contasAAtualizarNaVindi));
    }

    private List<String> obterListaDeContasAAtualizar(Map<Id, Account> oldRecordMap, List<Account> newRecordList) {
        List<String> contasQueSeraoAtualizadasNaVindi = new List<String>();
        for(Account conta : newRecordList) {
            if(
                (isClienteIntegrado(conta) && naoAlterouCampoType(conta)) &&
                sofreuAlteracaoNoCampo(conta.Type, oldRecordMap.get(conta.Id).Type) ||
                sofreuAlteracaoNoCampo(conta.Name, oldRecordMap.get(conta.Id).Name) ||//fazer para os outros campos
                sofreuAlteracaoNoCampo(conta.Email__c, oldRecordMap.get(conta.Id).Email__c) ||
                sofreuAlteracaoNoCampo(conta.Description, oldRecordMap.get(conta.Id).Description) ||
                sofreuAlteracaoNoCampo(conta.BillingStreet, oldRecordMap.get(conta.Id).BillingStreet) ||
                sofreuAlteracaoNoCampo(conta.Numero_Local__c, oldRecordMap.get(conta.Id).Numero_Local__c) ||
                sofreuAlteracaoNoCampo(conta.BillingPostalCode, oldRecordMap.get(conta.Id).BillingPostalCode) ||
                sofreuAlteracaoNoCampo(conta.Bairro__c, oldRecordMap.get(conta.Id).Bairro__c) ||
                sofreuAlteracaoNoCampo(conta.BillingCity, oldRecordMap.get(conta.Id).BillingCity) ||
                sofreuAlteracaoNoCampo(conta.BillingState, oldRecordMap.get(conta.Id).BillingState) ||
                sofreuAlteracaoNoCampo(conta.Phone, oldRecordMap.get(conta.Id).Phone)||
                sofreuAlteracaoNoCampo(conta.Extensao__c, oldRecordMap.get(conta.Id).Extensao__c)||
                sofreuAlteracaoNoCampo(conta.Celular__c, oldRecordMap.get(conta.Id).Celular__c)||
                sofreuAlteracaoNoCampo(conta.Complemento__c, oldRecordMap.get(conta.Id).Complemento__c))
            {
                contasQueSeraoAtualizadasNaVindi.add(conta.Id);
            }
        }
        return contasQueSeraoAtualizadasNaVindi;
    }

    /*Campo Type é alterado por outro processo assíncrono*/
    private Boolean naoAlterouCampoType(Account conta) {
        return oldRecordMap.get(conta.Id).Type == conta.Type;
    }

    private Boolean isClienteIntegrado(Account conta) {
        return conta.Id_Vindi__c != null;
    }

    private Boolean sofreuAlteracaoNoCampo(String atual, String antigo) {
        return atual != antigo;
    }

    public class AtualizarDadosCliente implements Queueable, Database.AllowsCallouts {
        List<Account> accounts;
        ClienteVindiCallout clienteVindiCallout;
        ClienteSAPCallout clienteSAPCallout;
        AccountRepository accountRepo;
        Log log;

        public AtualizarDadosCliente(List<String> accountIds) {
            this.log = new Log();
            this.clienteVindiCallout = new ClienteVindiCallout(log);
            this.clienteSAPCallout = new ClienteSAPCallout(log);
            this.accountRepo = new AccountRepository();
            this.accounts = this.accountRepo.obterPorIds(accountIds);
        }

        public void execute(QueueableContext context) {
            try{
                for(Account account : accounts) {
					atualizarClienteVindi(account);
                	if(inseridoNoSAP(account)){
                    	atualizarClienteSAP(account);
                	}   
                }
                
                processosSalesforce();
            }
            catch(Exception e){
                new Log().excecao(e);
            }
        }

        private void atualizarClienteVindi(Account account) {
            ClienteVindiCallout.Customer cliente = new ClienteVindiCallout.Customer(); 
            cliente.converterDa(account);
            cliente.metadata = null;
            ClienteVindiCallout.CustomerResponse response = clienteVindiCallout.atualizar(cliente);
            response?.customer?.preencherIdsDeTelefoneNa(account);
        }

        private void atualizarClienteSAP(Account account) {
            try{
                clienteSAPCallout.atualizar(account);
            }
            catch(Exception e){
                new Log().excecao(e);
            }
        }

        private void processosSalesforce() {
            this.accountRepo.atualizar(accounts);
            this.log.salvar();
        }

        private Boolean inseridoNoSAP(Account account) {
            return account.Cliente_Inserido_no_SAP__c;
        }
    }
}
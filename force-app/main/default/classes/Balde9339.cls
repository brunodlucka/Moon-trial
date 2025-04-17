public class Balde9339 implements Queueable, Database.AllowsCallouts, Finalizer {

    List<Account> contasList = new List<Account>();
    
    public void execute(QueueableContext context) {

        List<Account> contas = [
            SELECT Id,
                    Id_Vindi__c,  
                    DevePassarPorBalde__c,
                    JaPassouPorBalde__c, 
                    (
                        SELECT Id,
                            Id_Fatura_Vindi__c,
                            Vencimento_da_fatura__c,
                            Forma_de_pagamento__c,
                            Valor__c,
                            Protocolo__c
                        FROM Cases 
                        WHERE Assunto__r.Id_externo__c = 'AS-0083'
                        AND Status <> 'Finalizado'
                        ORDER BY CreatedDate DESC
                    ),
                    (
                        SELECT Id 
                        FROM Contacts
                    ) 
            FROM Account
            WHERE DevePassarPorBalde__c = true 
            AND JaPassouPorBalde__c = false
            LIMIT 100
        ];

        System.debug('Contas Size::: ' + contas.size());

        if(!contas.isEmpty()) {

            this.contasList = contas;

            List<Case> casosParaAtualizar = new List<Case>();
            List<Case> casosParaInserir = new List<Case>();
            Map<Id, Protocolo__c> protocoloMap = new Map<Id, Protocolo__c>();
            Set<Id> contasVerificadas = new Set<Id>();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse resposta = new FaturaVindiCallout.BillResponse();

            AdministracaodeAssuntosRepository AdministracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();
            Administracao_de_Assuntos__c administracaoDeAssuntos = AdministracaodeAssuntosRepository.obterPorIdExterno('AS-0083');
            Id filaId = new FilaRepository().obterFila('Fila Cobrança', 'Case').QueueId;
            
            for(Account conta : contas) {

                if(contasVerificadas.contains(conta.Id)) {
                    System.debug('Já foi verificado');
                    continue;
                }

                if(conta.Cases.size() > 0) {

                    String idFaturaVindi;
                    Date vencimentoDaFatura;
                    String formaDePagamento;
                    Decimal valor;

                    System.debug('Quantidade de casos em aberto::: ' + conta.Cases.size());

                    for(Case caso : conta.Cases) {
                        caso.Status = CasePickListsValues.FINALIZADO;
                        caso.Description = 'Finalizado via limpeza de dados da US9339';

                        idFaturaVindi = caso.Id_Fatura_Vindi__c;
                        vencimentoDaFatura = caso.Vencimento_da_fatura__c;
                        formaDePagamento = caso.Forma_de_pagamento__c;
                        valor = caso.Valor__c;

                        casosParaAtualizar.add(caso);
                    }

                    resposta = faturaVindiCallout.consultarFaturasEmAberto(conta.Id_Vindi__c);

                    if(resposta.bills.size() > 0) {

                        System.debug('Quantidade de faturas em aberto::: ' + resposta.bills.size());

                        Case casoUnificador = new Case();
                        casoUnificador.AccountId = conta.Id;

                        Protocolo__c protocolo = new Protocolo__c();
                        protocolo.Conta__c = conta.Id;
                        protocolo.Contato__c = conta.Contacts.get(0).Id;
                        protocolo.Origem__c = 'Automação';
                        protocoloMap.put(conta.Id, protocolo);

                        if(conta.Contacts.size() > 0) {
                            casoUnificador.ContactId = conta.Contacts.get(0).Id;
                        }

                        casoUnificador.Origin = CasePickListsValues.AUTOMATICO;
                        casoUnificador.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
                        casoUnificador.Assunto__c = administracaoDeAssuntos?.Id;
                        casoUnificador.Status = CasePickListsValues.NOVO;
                        casoUnificador.Categoria__c = CasePickListsValues.AUTOMATICO;
                        casoUnificador.QuantidadeDeFaturas__c = 0;
                        casoUnificador.ValorTotalEmAtraso__c = 0;
                        casoUnificador.VencimentoDaFaturaMaisAntiga__c = System.today();
                        casoUnificador.Ids_Faturas_Inadimplentes_Vindi__c = '';

                        casoUnificador.Id_Fatura_Vindi__c = idFaturaVindi;
                        casoUnificador.Vencimento_da_fatura__c = vencimentoDaFatura;
                        casoUnificador.Forma_de_pagamento__c = formaDePagamento;
                        casoUnificador.Valor_da_Fatura__c = valor;
                        casoUnificador.OwnerId = filaId;

                        for(FaturaVindiCallout.BillExtension fatura : resposta.bills) {                
                            casoUnificador.QuantidadeDeFaturas__c++;
                            casoUnificador.ValorTotalEmAtraso__c  += Decimal.valueOf(fatura.amount);
                            casoUnificador.VencimentoDaFaturaMaisAntiga__c = fatura.due_at.date() < casoUnificador.VencimentoDaFaturaMaisAntiga__c ? fatura.due_at.date() : casoUnificador.VencimentoDaFaturaMaisAntiga__c;
                            casoUnificador.Ids_Faturas_Inadimplentes_Vindi__c += fatura.id + '#' + String.valueOf(fatura.due_at.date()).removeEnd(' 00:00:00') + ',';
                        }

                        casosParaInserir.add(casoUnificador);
                    }
                }

                conta.DevePassarPorBalde__c = false;
                conta.JaPassouPorBalde__c = true;
                contasVerificadas.add(conta.Id);
            }

            new ProtocoloRepository().cadastrar(protocoloMap.values());

            for(Case casoParaInserir : casosParaInserir) {
                casoParaInserir.Protocolo__c = protocoloMap.get(casoParaInserir.AccountId)?.Id;
            }

            update contas;
            update casosParaAtualizar;
            insert casosParaInserir;

            System.attachFinalizer(this); 
        }
    }

    public void execute(System.FinalizerContext context) {
        if(!contasList.isEmpty()) {
            System.debug('Entrei no finalizer para dar chain');
            Integer delayMinutos = 1;
            ID jobID = System.enqueueJob(new Balde9339(), delayMinutos); 
        }
    }
}
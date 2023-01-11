global class ConsultaAdimplenciaBoletoVindiScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        executeAsync();
    }

    @TestVisible
    @Future(callout=true)
    private static void executeAsync() {
        try {
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            AdministracaodeAssuntosRepository assuntoRepo = new AdministracaodeAssuntosRepository();
            CaseRepository caseRepo = new CaseRepository();

            FaturaVindiCallout.BillResponse resposta = faturaVindiCallout.consultarInadimplencia();
            if(resposta.bills.isEmpty())
                return;

            System.debug('Resposta Vindi: ' + resposta);

            List<String> clienteVindiIds = obterClienteIdsVindi(resposta.bills);
            List<String> faturaVindiIds = obterIdsFaturaVindi(resposta.bills);
            List<Account> contas = [SELECT Id_Vindi__c, Name, Id, (SELECT Id FROM Contacts WHERE Principal__c = true LIMIT 1) FROM Account WHERE Id_Vindi__c IN :clienteVindiIds];
            Map<String, Account> contaPorCustomerIdVindiMap = obterContaPorCustomerIdVindi(contas);
            Administracao_de_Assuntos__c assunto = assuntoRepo.obterPorIdExterno('AS-0083');
            List<Case> casos = [SELECT AccountId, Origem__c, Id_Fatura_Vindi__c FROM Case WHERE Id_Fatura_Vindi__c IN :faturaVindiIds];
            
            // obtem os casos de cobranca manual abertos para utilizar o mesmo protocolo e proprietario
            Set<Id> setAccountIds = obterAccountIds(contas);
            List<Case> casosAbertos = caseRepo.obterCasosNaoFinalizadosCobrancaManualPor(setAccountIds);
            Map<Id, List<Case>> casosAbertosPorContaMap = obterMapDeCasosPorConta(casosAbertos);

            Map<String, Case> casoPorFaturaVindiId = obterCasoPorFaturaId(casos);
            criarCasos(resposta.bills, contaPorCustomerIdVindiMap, casoPorFaturaVindiId, assunto, casosAbertosPorContaMap);

            faturaVindiCallout.salvarLogs();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private static List<String> obterClienteIdsVindi(List<FaturaVindiCallout.BillExtension> bills) {
        List<String> ids = new List<String>();
        for(FaturaVindiCallout.BillExtension bill : bills) {
            String customerIdVindi = String.valueOf(bill.customer.id);
            ids.add(customerIdVindi);
        }
        return ids;
    }

    private static List<String> obterIdsFaturaVindi(List<FaturaVindiCallout.BillExtension> bills) {
        List<String> idsFatura = new List<String>();
        for(FaturaVindiCallout.BillExtension bill : bills) {
            idsFatura.add(String.valueOf(bill.id));
        }
        return idsFatura;
    }

    private static Map<String, Account> obterContaPorCustomerIdVindi(List<Account> contas) {
        Map<String, Account> contaPorCustomerIdVindi = new Map <String, Account>();
        for( Account conta : contas){
            contaPorCustomerIdVindi.put(conta.Id_Vindi__c, conta);
        }
        return contaPorCustomerIdVindi;
    }

    private static Map<String, Case> obterCasoPorFaturaId(List<Case> casos) {
        Map<String, Case> CasoPorConta = new Map <String, Case>();
        for( Case caso : casos){
            CasoPorConta.put(caso.Id_Fatura_Vindi__c, caso);
        }
        return CasoPorConta;
    }

    private static Set<Id> obterAccountIds(List<Account> contas) {
        Set<Id> setAccountIds = new Set<Id>();
        for(Account conta : contas) { 
            setAccountIds.add(conta.Id);
        }
        return setAccountIds;
    }

    private static Map<Id, List<Case>> obterMapDeCasosPorConta(List<Case> casos) {
        Map<Id, List<Case>> mapCasosPorConta = new Map<Id, List<Case>>();
        for(Case caso : casos) {
            if(!mapCasosPorConta.containsKey(caso.AccountId)) {
                mapCasosPorConta.put(caso.AccountId, new List<Case>());
            }

            mapCasosPorConta.get(caso.AccountId).add(caso);
        }
        System.debug('Map de casos abertos por conta: ' + mapCasosPorConta);
        return mapCasosPorConta;
    }

    private static void criarProtocolo(List<Protocolo__c> protocolos, Account conta) {
        Boolean contemProtocoloDaConta = false;

        for(Protocolo__c protocolo : protocolos) {
            if(protocolo.Conta__c == conta.Id) {
                contemProtocoloDaConta = true;
            }
        }

        if(contemProtocoloDaConta)
            return;

        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        protocolo.Contato__c = conta.Contacts.get(0).Id;
        protocolo.Origem__c = 'Automação';
        protocolos.add(protocolo);
    }

    private static void preencherIdProtocoloNoCaso(List<Protocolo__c> protocolos, List<Case> casos) {
        for(Case caso : casos) {
            for(Protocolo__c protocolo : protocolos) {
                if(caso.AccountId == protocolo.Conta__c && caso.Protocolo__c == null) {
                    caso.Protocolo__c = protocolo.Id;
                    break;
                }
            }
        }
    }

    private static void criarCasos(List<FaturaVindiCallout.BillExtension> bills, Map<String, Account> contaPorCustomerIdVindiMap, Map<String, Case> casoPorFaturaVindiId, Administracao_de_Assuntos__c assunto, Map<Id, List<Case>> casosAbertosPorContaMap) {
        List<Case> casos = new List<Case>();
        List<Protocolo__c> protocolos = new List<Protocolo__c>();
        List<QueueSobject> filaCobranca = [SELECT QueueId, Queue.Name, SobjectType FROM QueueSobject WHERE Queue.Name = 'Fila Cobrança' AND SobjectType = 'Case'];

        for(FaturaVindiCallout.BillExtension fatura : bills) {
            
            if(existeCasoPara(fatura, casoPorFaturaVindiId)) {
                continue;
            }

            for(FaturaVindiCallout.Charge charge : fatura.charges) {
                if(charge.isCobrancaBoleto()) {
                    Account conta = contaPorCustomerIdVindiMap.get(String.valueOf(fatura.customer.id));
                    if(conta != null){
                        if (!casosAbertosPorContaMap.containsKey(conta.Id)) {
                            criarProtocolo(protocolos, conta);
                        }
                        
                        Case caso = new Case();
                        caso.AccountId = conta.Id;
                        caso.ContactId = conta.Contacts.get(0).Id;
                        caso.Origin = CasePickListsValues.AUTOMATICO;
                        caso.Id_Fatura_Vindi__c = fatura.id;
                        caso.RecordTypeId = ConfiguracaoEmpresaUtils.COBRANCA_RT;
                        caso.Assunto__c = assunto?.Id; 
                        caso.Vencimento_da_fatura__c = Date.newInstance(fatura.due_at.year(), fatura.due_at.month(), fatura.due_at.day());
                        caso.Forma_de_pagamento__c = OpportunityPickListsValues.BOLETO;
                        caso.Status = CasePickListsValues.NOVO;
                        caso.Categoria__c = CasePickListsValues.AUTOMATICO;
                        String valor = fatura.amount;
                        Decimal strToDec = decimal.valueOf(valor);
                        caso.Valor_da_Fatura__c = strToDec;
                        caso.Protocolo__c = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].Protocolo__c : null;
                        caso.OwnerId = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].OwnerId : filaCobranca[0].QueueId;
                        casos.add(caso);  
                    }
                }
            }
        }

        insert protocolos;
        preencherIdProtocoloNoCaso(protocolos, casos);
        insert casos;
    }
    
     private static Boolean existeCasoPara(FaturaVindiCallout.BillExtension fatura, Map<String, Case> casoPorFaturaVindiId){
        return casoPorFaturaVindiId.get(String.valueOf(fatura.id)) != null;
    }
}
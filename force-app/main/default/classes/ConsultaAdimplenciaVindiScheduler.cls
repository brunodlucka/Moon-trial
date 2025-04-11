global class ConsultaAdimplenciaVindiScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        executeAsync();
    }

    @TestVisible
    @Future(callout=true)
    public static void executeAsync() {
        try {
            Integer quantidadeDiasCompensacaoBoleto = ConfiguracaoEmpresaUtils.obterDiasParaCompensacaoBoleto();
            Integer quantidadeDiasDataFinalConsultaBoleto = ConfiguracaoEmpresaUtils.obterDiasParaConsultaBoleto();
            Date dataCompensacaoBoleto = Date.today().addDays(-quantidadeDiasCompensacaoBoleto);
            Date dataFinalConsultaBoleto = Date.today().addDays(-quantidadeDiasDataFinalConsultaBoleto);
            String URL_API_CONSULTA_INADIMPLENCIA_VINDI = 'due_at%3C={0}+AND+due_at%3E{1}+AND+payment_method_id={2}+AND+status=pending';
            System.debug('URL API::: ' + URL_API_CONSULTA_INADIMPLENCIA_VINDI);
            String idMetodoPagamento = String.valueOf(ConfiguracaoEmpresaUtils.obterIdMetodoPagamento());
            String consultaUrl = String.format(URL_API_CONSULTA_INADIMPLENCIA_VINDI, new String[]{dataCompensacaoBoleto.format(),dataFinalConsultaBoleto.format(), idMetodoPagamento});
            System.debug('Consulta URL::: ' + consultaUrl);
            
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse resposta = faturaVindiCallout.consultarFaturasVindi(consultaUrl);

            if(resposta.bills.isEmpty()) { return; }
            
            System.debug('Resposta Vindi: ' + resposta);
            
            List<String> idClienteVindiList = obterIdsClienteVindi(resposta.bills);
            List<String> idFaturaVindiList = obterIdsFaturaVindi(resposta.bills);
            System.debug('idFaturaVindiList::: ' + idFaturaVindiList);
            List<Account> contaList = [SELECT Id_Vindi__c, Name, Id, (SELECT Id FROM Contacts WHERE Principal__c = true LIMIT 1) FROM Account WHERE Id_Vindi__c IN :idClienteVindiList WITH SECURITY_ENFORCED];
            List<Case> casoList = [SELECT AccountId, Origem__c, Id_Fatura_Vindi__c FROM Case WHERE Id_Fatura_Vindi__c IN :idFaturaVindiList WITH SECURITY_ENFORCED];
            Map<String, Account> contaPorCustomerIdVindiMap = obterContaPorCustomerIdVindi(contaList);
            AdministracaodeAssuntosRepository AdministracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();
            Administracao_de_Assuntos__c administracaoDeAssuntos = AdministracaodeAssuntosRepository.obterPorIdExterno('AS-0083');
            
            // obtem os casos de cobranca manual abertos para utilizar o mesmo protocolo e proprietario
            Set<Id> idContaSet = obterAccountIds(contaList);
            CaseRepository caseRepository = new CaseRepository();
            List<Case> casoAbertoList = caseRepository.obterCasosNaoFinalizadosCobrancaManualPor(idContaSet);
            Map<Id, List<Case>> casosAbertosPorContaMap = obterMapDeCasosPorConta(casoAbertoList);
            Map<String, Case> casoPorFaturaVindiIdMap = obterCasoPorFaturaId(casoList);

            criarCasos(resposta.bills, contaPorCustomerIdVindiMap, administracaoDeAssuntos, casosAbertosPorContaMap);

            faturaVindiCallout.salvarLogs();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private static List<String> obterIdsClienteVindi(List<FaturaVindiCallout.BillExtension> bills) {
        List<String> ids = new List<String>();
        for(FaturaVindiCallout.BillExtension bill : bills) {
            String customerIdVindi = String.valueOf(bill.customer.id);
            ids.add(customerIdVindi);
        }
        return ids;
    }

    private static List<String> obterIdsFaturaVindi(List<FaturaVindiCallout.BillExtension> bills) {
        List<String> idFaturaList = new List<String>();
        for(FaturaVindiCallout.BillExtension bill : bills) {
            idFaturaList.add(String.valueOf(bill.id));
        }
        return idFaturaList;
    }

    private static Map<String, Account> obterContaPorCustomerIdVindi(List<Account> contaList) {
        Map<String, Account> contaPorCustomerIdVindiMap = new Map <String, Account>();
        for( Account conta : contaList){
            contaPorCustomerIdVindiMap.put(conta.Id_Vindi__c, conta);
        }
        return contaPorCustomerIdVindiMap;
    }

    private static Map<String, Case> obterCasoPorFaturaId(List<Case> casoList) {
        Map<String, Case> CasoPorContaMap = new Map <String, Case>();
        for( Case caso : casoList){
            CasoPorContaMap.put(caso.Id_Fatura_Vindi__c, caso);
        }
        return CasoPorContaMap;
    }

    private static Set<Id> obterAccountIds(List<Account> contaList) {
        Set<Id> idContaSet = new Set<Id>();
        for(Account conta : contaList) { 
            idContaSet.add(conta.Id);
        }
        return idContaSet;
    }

    private static Map<Id, List<Case>> obterMapDeCasosPorConta(List<Case> casoList) {
        Map<Id, List<Case>> casosPorContaMap = new Map<Id, List<Case>>();
        for(Case caso : casoList) {
            if(!casosPorContaMap.containsKey(caso.AccountId)) {
                casosPorContaMap.put(caso.AccountId, new List<Case>());
            }

            casosPorContaMap.get(caso.AccountId).add(caso);
        }
        System.debug('Map de casos abertos por conta: ' + casosPorContaMap);
        return casosPorContaMap;
    }

    private static void criarProtocolo(List<Protocolo__c> protocoloList, Account conta) {
        Boolean contemProtocoloDaConta = false;

        for(Protocolo__c protocolo : protocoloList) {
            if(protocolo.Conta__c == conta.Id) {
                contemProtocoloDaConta = true;
            }
        }

        if(contemProtocoloDaConta)
            return;

        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        if(conta.Contacts.size() > 0){
            protocolo.Contato__c = conta.Contacts.get(0).Id;
        }
        protocolo.Origem__c = 'Automação';
        protocoloList.add(protocolo);
    }

    private static void preencherIdProtocoloNoCaso(List<Protocolo__c> protocoloList, List<Case> casoList) {
        for(Case caso : casoList) {
            for(Protocolo__c protocolo : protocoloList) {
                if(caso.AccountId == protocolo.Conta__c && caso.Protocolo__c == null) {
                    caso.Protocolo__c = protocolo.Id;
                    break;
                }
            }
        }
    }

    // private static Boolean possuiRegistroCobrancaRejeitadaVindi(String idVindi) {
    //     List<CobrancaRejeitadaVindi__b> cobrancaRegeitadaVindi = [SELECT IdVindiFatura__c FROM CobrancaRejeitadaVindi__b WHERE IdVindiFatura__c = :idVindi];
    //     return (cobrancaRegeitadaVindi.size() > 0);
    // }

    private static void criarCasos(
        List<FaturaVindiCallout.BillExtension> bills, 
        Map<String, Account> contaPorCustomerIdVindiMap, 
        Administracao_de_Assuntos__c administracaoDeAssuntos, 
        Map<Id, List<Case>> casosAbertosPorContaMap
    ) {
        List<Case> casoList = new List<Case>();
        List<Protocolo__c> protocoloList = new List<Protocolo__c>();
        List<QueueSobject> filaCobrancaList = [SELECT QueueId, Queue.Name, SobjectType FROM QueueSobject WHERE Queue.Name = 'Fila Cobrança' AND SobjectType = 'Case'];
        CobrancaRejeitadaVindiUseCase cobrancaRejeitadaUseCase = new CobrancaRejeitadaVindiUseCase();

        for(FaturaVindiCallout.BillExtension fatura : bills) {

            for(FaturaVindiCallout.Charge charge : fatura.charges) {

                Account conta = contaPorCustomerIdVindiMap.get(String.valueOf(fatura.customer.id));

                if(charge.isCobrancaBoleto() && conta != null) {

                    AgregarInformacoesDeCobrancaUseCase.Data data = new AgregarInformacoesDeCobrancaUseCase.Data();
                    data.charge.amount  = fatura.amount;
                    data.charge.bill.id = fatura.id;
                    data.charge.due_at  = fatura.due_at;

                    AgregarInformacoesDeCobrancaUseCase agregador = new AgregarInformacoesDeCobrancaUseCase(data, conta.Id);

                    if(agregador.possuiCasoDeCobrancaAberto) {
                        if(agregador.faturaJaAgregada) {
                            System.debug('Fatura já agregada, continue');
                            continue;
                        } else {
                            agregador.agregarInformacoesDeCobranca();
                        }
                    } else {
                        
                        if (!casosAbertosPorContaMap.containsKey(conta.Id)) {
                            criarProtocolo(protocoloList, conta);
                        }
                        
                        Case caso = new Case();
                        caso.AccountId = conta.Id;
                        if(conta.Contacts.size() > 0){
                            caso.ContactId = conta.Contacts.get(0).Id;
                        }
                        caso.Origin = CasePickListsValues.AUTOMATICO;
                        caso.Id_Fatura_Vindi__c = fatura.id;
                        caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
                        caso.Assunto__c = administracaoDeAssuntos?.Id; 
                        caso.Vencimento_da_fatura__c = Date.newInstance(fatura.due_at.year(), fatura.due_at.month(), fatura.due_at.day());
                        caso.Forma_de_pagamento__c = OpportunityPickListsValues.BOLETO;
                        caso.Status = CasePickListsValues.NOVO;
                        caso.Categoria__c = CasePickListsValues.AUTOMATICO;
                        String valor = fatura.amount;
                        Decimal strToDec = decimal.valueOf(valor);
                        caso.Valor_da_Fatura__c = strToDec;
                        caso.Protocolo__c = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].Protocolo__c : null;
                        caso.OwnerId = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].OwnerId : filaCobrancaList[0].QueueId;
                        casoList.add(caso);
                    }
                }

                // String data = '{"charge":' + JSON.serialize(charge).removeEnd('}') + ',"bill": {"id":"' + fatura.id + '"}}}';

                // AgregarInformacoesDeCobrancaUseCase agregador = new AgregarInformacoesDeCobrancaUseCase(data, conta);

                // if(agregador.possuiCasoDeCobrancaAberto) {
                //     if(agregador.faturaJaAgregada) {
                //         System.debug('Fatura já agregada, continue');
                //         continue;
                //     } else {
                //         agregador.agregarInformacoesDeCobranca();
                //     }
                // } else {
                //     if(charge.isCobrancaBoleto() && conta != null) {

                //         if(cobrancaRejeitadaUseCase.possuiRegistroCobrancaRejeitadaVindi(fatura.Id)) {                            
                //             cobrancaRejeitadaUseCase.buscarRegistrosDeCobrancaParaExcluir(fatura.id);
                //         }

                //         if (!casosAbertosPorContaMap.containsKey(conta.Id)) {
                //             criarProtocolo(protocoloList, conta);
                //         }

                //         Case caso = new Case();
                //         caso.AccountId = conta.Id;
                //         if(conta.Contacts.size() > 0){
                //             caso.ContactId = conta.Contacts.get(0).Id;
                //         }
                //         caso.Origin = CasePickListsValues.AUTOMATICO;
                //         caso.Id_Fatura_Vindi__c = fatura.id;
                //         caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
                //         caso.Assunto__c = administracaoDeAssuntos?.Id; 
                //         caso.Vencimento_da_fatura__c = Date.newInstance(fatura.due_at.year(), fatura.due_at.month(), fatura.due_at.day());
                //         caso.Forma_de_pagamento__c = OpportunityPickListsValues.BOLETO;
                //         caso.Status = CasePickListsValues.NOVO;
                //         caso.Categoria__c = CasePickListsValues.AUTOMATICO;
                //         String valor = fatura.amount;
                //         Decimal strToDec = decimal.valueOf(valor);
                //         caso.Valor_da_Fatura__c = strToDec;
                //         caso.Protocolo__c = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].Protocolo__c : null;
                //         caso.OwnerId = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].OwnerId : filaCobrancaList[0].QueueId;
                //         casoList.add(caso);
                //     }
                // }
            }
        }
        
        insert protocoloList;
        preencherIdProtocoloNoCaso(protocoloList, casoList);
        insert casoList;
    }

    // private static void criarCasos(List<FaturaVindiCallout.BillExtension> bills, Map<String, Account> contaPorCustomerIdVindiMap, Map<String, Case> casoPorFaturaVindiIdMap, Administracao_de_Assuntos__c administracaoDeAssuntos, Map<Id, List<Case>> casosAbertosPorContaMap) {
    //     List<Case> casoList = new List<Case>();
    //     List<Protocolo__c> protocoloList = new List<Protocolo__c>();
    //     List<QueueSobject> filaCobrancaList = [SELECT QueueId, Queue.Name, SobjectType FROM QueueSobject WHERE Queue.Name = 'Fila Cobrança' AND SobjectType = 'Case'];

    //     System.debug('Faturas para loopar::: ' + bills);
    //     System.debug('Size::: ' + bills.size());

    //     for(FaturaVindiCallout.BillExtension fatura : bills) {

    //         Account conta = contaPorCustomerIdVindiMap.get(String.valueOf(fatura.customer.id));

    //         // System.debug('Fatura::: ' + fatura);
    //         // String testeSerialize = '{"bill":' + JSON.serialize(fatura) + '}';
    //         // System.debug('testeSerialize::: ' + testeSerialize);

    //         // AgregarInformacoesDeCobrancaUseCase agregador = new AgregarInformacoesDeCobrancaUseCase(testeSerialize, conta);
            
    //         if(existeCasoPara(fatura, casoPorFaturaVindiIdMap)) {
    //             System.debug('Entrou no continue');
    //             continue;
    //         }

    //         for(FaturaVindiCallout.Charge charge : fatura.charges) {
    //             String testeCharge = JSON.serialize(charge);
    //             System.debug('testeCharge::: ' + testeCharge);
    //             String testeCharge2 = '{"charge":' + JSON.serialize(charge).removeEnd('}') + ',"bill": {"id":"' + fatura.id + '"}}}';
    //             // String testeCharge2 = '{"charge":' + JSON.serialize(charge) + '}';
    //             System.debug('testeCharge2::: ' + testeCharge2);
    //             AgregarInformacoesDeCobrancaUseCase agregador = new AgregarInformacoesDeCobrancaUseCase(testeCharge2, conta);
    //             // Account conta = contaPorCustomerIdVindiMap.get(String.valueOf(fatura.customer.id));
    //             if(charge.isCobrancaBoleto() && conta != null) {
    //                 if (!casosAbertosPorContaMap.containsKey(conta.Id)) {
    //                     criarProtocolo(protocoloList, conta);
    //                 }
                    
    //                 Case caso = new Case();
    //                 caso.AccountId = conta.Id;
    //                 if(conta.Contacts.size() > 0){
    //                     caso.ContactId = conta.Contacts.get(0).Id;
    //                 }
    //                 caso.Origin = CasePickListsValues.AUTOMATICO;
    //                 caso.Id_Fatura_Vindi__c = fatura.id;
    //                 caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
    //                 caso.Assunto__c = administracaoDeAssuntos?.Id; 
    //                 caso.Vencimento_da_fatura__c = Date.newInstance(fatura.due_at.year(), fatura.due_at.month(), fatura.due_at.day());
    //                 caso.Forma_de_pagamento__c = OpportunityPickListsValues.BOLETO;
    //                 caso.Status = CasePickListsValues.NOVO;
    //                 caso.Categoria__c = CasePickListsValues.AUTOMATICO;
    //                 String valor = fatura.amount;
    //                 Decimal strToDec = decimal.valueOf(valor);
    //                 caso.Valor_da_Fatura__c = strToDec;
    //                 caso.Protocolo__c = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].Protocolo__c : null;
    //                 caso.OwnerId = casosAbertosPorContaMap.containsKey(conta.Id) ? casosAbertosPorContaMap.get(conta.Id)[0].OwnerId : filaCobrancaList[0].QueueId;
    //                 casoList.add(caso);  
    //             }
    //         }
    //     }

    //     insert protocoloList;
    //     preencherIdProtocoloNoCaso(protocoloList, casoList);
    //     insert casoList;
    // }
    
     private static Boolean existeCasoPara(FaturaVindiCallout.BillExtension fatura, Map<String, Case> casoPorFaturaVindiIdMap){
        return casoPorFaturaVindiIdMap.get(String.valueOf(fatura.id)) != null;
    }
}
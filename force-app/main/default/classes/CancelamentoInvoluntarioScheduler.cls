global class CancelamentoInvoluntarioScheduler implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    Log log;

    ContratoPaiRepository contratoPaiRepo;
    CaseRepository caseRepo;
    AccountRepository accRepo;
    SubscriptionRepository assinaturaRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    CobrancaVindiCallout cobrancaVindiCallOut;
    
    Map<Id, Account> contaPorIdMap = new Map<Id, Account>();
    Map<Id, List<SBQQ__Subscription__c>> assinaturasPorContaMap = new Map<Id, List<SBQQ__Subscription__c>>();
    Map<Id, List<Case>> casosPorContaMap = new Map<Id, List<Case>>();
    Map<Id, Contrato_Pai__c> contratoPaiPorContaMap = new Map<Id, Contrato_Pai__c>();

    public CancelamentoInvoluntarioScheduler() {
        this.log = new Log();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.caseRepo = new CaseRepository();
        this.accRepo = new AccountRepository();
        this.assinaturaRepo = new SubscriptionRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.cobrancaVindiCallOut = new CobrancaVindiCallout(log);
    }

    public List<Contrato_Pai__c> start(Database.BatchableContext bc) {        
        System.debug('iniciando batch...');
        List<Contrato_Pai__c> contratosInadimplentes = this.contratoPaiRepo.obterContratosQueExcederamLimiteDeCobranca(ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto());
        System.debug('contratos: ' + contratosInadimplentes);
        return contratosInadimplentes;
    }
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 1);
    }   

    public void finish(Database.BatchableContext bc) {
        System.debug('Processo de cancelamento involuntário finalizado');
    }

    public void execute(Database.BatchableContext bc, List<Contrato_Pai__c> contratosInadimplentes) {
        montarMapas(contratosInadimplentes);

        for (Account conta : this.contaPorIdMap.values()) {
            List<SBQQ__Subscription__c> assinaturasConta = this.assinaturasPorContaMap.get(conta.Id);
            if (assinaturasConta == null) { assinaturasConta = new List<SBQQ__Subscription__c>(); }

            System.debug('execute conta: ' + conta);
            System.debug('execute conta assinaturas size: ' + assinaturasConta.size());
            
            try {
                List<Case> casosInadimplentes = this.casosPorContaMap.get(conta.Id);
    
                if (casosInadimplentes == null) { continue; }

                Date dataVencimentoMaisAntiga = casosInadimplentes[0].Vencimento_da_fatura__c;

                if (!atingiuLimiteDeCasosDeCobrancaEmAberto(casosInadimplentes)) { continue; }
                if (!atingiuLimiteVencimentoPrimeiraCobranca(casosInadimplentes)) { continue; }

                CobrancaVindiCallout.ChargeResponse resposta = this.cobrancaVindiCallOut.consultarCobrancaPor(conta.Id_Vindi__c, dataVencimentoMaisAntiga);

                if (!atingiuLimiteDeFaturasEmAbertoNaVindi(resposta)) {
                    List<Case> casosComFaturaPaga = procurarCasosComFaturaPagaNaVindi(resposta, casosInadimplentes);
                    fecharCasos(casosComFaturaPaga);
                    this.log.setContaId(conta.Id);
                    this.cobrancaVindiCallOut.salvarLogs();
                    continue;
                }

                Case casoCancelamento = criarCasoInvoluntario(conta);
                System.debug('execute casoCancelamento: ' + casoCancelamento);

                Contrato_Pai__c contratoPai = this.contratoPaiPorContaMap.get(conta.Id);

                cancelar(conta, contratoPai, casoCancelamento);
            } catch (Exception ex) {
                new Log().excecao(ex, conta);
            }            
        }
    }

    private void cancelar(Account conta, Contrato_Pai__c contratoPai, Case casoCancelamento) {
        List<SBQQ__Subscription__c> assinaturasPorConta = this.assinaturasPorContaMap.get(conta.Id);
        List<CancelamentoInvoluntarioUseCase.ParametrosProcesso> parametrosDeCancelamento = montarEstruturaDeCalculoDeValoresDeCancelamento(assinaturasPorConta, contratoPai, casoCancelamento);
        
        System.debug('cancelar contaCancelamentoInvol: ' + conta);
        System.debug('cancelar parametrosDeCancelamento: ' + parametrosDeCancelamento);

        SBQQ.TriggerControl.disable();  //Desabilita as triggers padrao do CPQ que não temos acesso.
        try {
            new CancelamentoInvoluntarioUseCase(parametrosDeCancelamento, casoCancelamento, conta.Id, this.log).iniciar();

            // se o caso involuntario possuir ID gerado, encerra os casos de cobrança manual
            if (casoCancelamento.Id != null) {
                List<Case> casosParaFinalizar = this.casosPorContaMap.get(conta.Id);
                fecharCasos(casosParaFinalizar);
            }
        } 
        catch (Exception ex) {
            SBQQ.TriggerControl.enable();
            throw ex;
        }
        SBQQ.TriggerControl.enable();
    }

    private List<CancelamentoInvoluntarioUseCase.ParametrosProcesso> montarEstruturaDeCalculoDeValoresDeCancelamento(List<SBQQ__Subscription__c> assinaturas, Contrato_Pai__c contratoPai, Case casoCancelemento){
        List<CalculoValoresAssinaturaController.FlowInputs> listaDeValoreCalculados = new List<CalculoValoresAssinaturaController.FlowInputs>();
        List<CancelamentoInvoluntarioUseCase.ParametrosProcesso> listaDeEstruturaCancelemnto = new List<CancelamentoInvoluntarioUseCase.ParametrosProcesso>();
        Integer contadorDeAssinaturaAtiva = assinaturas.size();

        for(SBQQ__Subscription__c assinatura : assinaturas){
            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calcularMultas(assinatura, (Integer)assinatura.DiariasNaoUtilizadas__c, contadorDeAssinaturaAtiva, contratoPai.Data_Inicio__c );
            CancelamentoInvoluntarioUseCase.ParametrosProcesso param = new CancelamentoInvoluntarioUseCase.ParametrosProcesso();

            param.subscriptionId = assinatura.id;
            param.casoId = casoCancelemento.Id;
            param.diariasUtilizadas = (Integer)assinatura.DiariasUtilizadas__c;
            param.multaNaoCompensatoria = resultado.multaNaoCompensatoria.setScale(2);
            param.valorPago = resultado.valorPago.setScale(2);
            param.motivoCancelamento = CasePickListsValues.CLIENTE_INADIMPLENTE_EM_4_PARCELAS;
            param.saldoFinal = resultado.saldoFinal.setScale(2);
            param.numAssinaturasAtivas = contadorDeAssinaturaAtiva;
            param.debitosPendentes = resultado.debitosPendentes.setScale(2);
            param.idsMultasEmAberto = resultado.idsMultasEmAberto;

            listaDeEstruturaCancelemnto.add(param);
        }
        return listaDeEstruturaCancelemnto;
    }
    
    private CalculadoraValoresAssinaturaUseCase.Resultado calcularMultas(SBQQ__Subscription__c assinatura, Integer diasAlterados, Integer numAssinaturasAtivas, Date dataAtivacaoContratoPai){

        System.debug('calcularMultas assinaturaId: ' + assinatura.Id);
        String assinaturaVindiId = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        String produtoVindiId = assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
        AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProductItem(produtoVindiId);
        CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraCancelamentoAssinaturaUseCase(assinatura, diasAlterados, productItem.cycles, numAssinaturasAtivas, dataAtivacaoContratoPai);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();
        System.debug('calcularMultas resultado: ' + resultado);
        return resultado;
    }        

    private Case criarCasoInvoluntario(Account conta){
        ContactRepository contatoRepo = new ContactRepository();

        Case casoInvoluntario = new Case();
        Administracao_de_Assuntos__c assunto = this.assuntoRepo.obterPorIdExterno('AS-0089');
        Contact contatoPrincipal = contatoRepo.obterContatoPrincipalDa(conta);
        casoInvoluntario.AccountId = conta.Id;
        casoInvoluntario.ContactId = contatoPrincipal.Id;
        casoInvoluntario.Origin = CasePickListsValues.AUTOMATICO;
        casoInvoluntario.RecordTypeId = CasoTipoDeRegistro.CANCELAMENTO_ASSINATURA;
        casoInvoluntario.Assunto__c = assunto?.Id;
        casoInvoluntario.Priority = CasePickListsValues.PRIORIDADE_BAIXA;
        casoInvoluntario.Status = CasePickListsValues.FINALIZADO;
        casoInvoluntario.Categoria__c = CasePickListsValues.AUTOMATICO;
        casoInvoluntario.Motivo_do_cancelamento__c = CasePickListsValues.CLIENTE_INADIMPLENTE_EM_4_PARCELAS;
        return casoInvoluntario;
    }

    private void montarMapas(List<Contrato_Pai__c> contratosInadimplentes) {
        List<Id> contasId = obterAccountIds(contratosInadimplentes);
        this.contaPorIdMap = new Map<Id, Account>(this.accRepo.obterPorIds(contasId));
        List<Case> casosInadimplentes = this.caseRepo.obterCasosInadimplentesAbertoPor(contasId);
        this.casosPorContaMap = obterCasosPorConta(casosInadimplentes);
        List<SBQQ__Subscription__c> assinaturas = this.assinaturaRepo.obterAssinaturasParaCancelamentoPor(contasId);
        this.assinaturasPorContaMap = obterAssinaturasPorConta(assinaturas);
    }

    private List<Id> obterAccountIds(List<Contrato_Pai__c> contratosInadimplentes) {
        List<Id> ids = new List<Id>();
        for(Contrato_Pai__c contrato : contratosInadimplentes) {
            this.contratoPaiPorContaMap.put(contrato.Conta__c, contrato);
            Id contaId = contrato.Conta__c;
            ids.add(contaId);
        }
        return ids;
    }

    private static Map<Id, List<Case>> obterCasosPorConta(List<Case> casosInadimplentes) {
        Map<Id, List<Case>> casosPorAccountId = new Map<Id, List<Case>>();
        for(Case caso : casosInadimplentes) {
            if(casosPorAccountId.containsKey(caso.AccountId)) {
                casosPorAccountId.get(caso.AccountId).add(caso);
            } else {
                casosPorAccountId.put(caso.AccountId, new List<Case> {caso});
            }
        }
        return casosPorAccountId;
    }

    private static Map<Id, List<SBQQ__Subscription__c>> obterAssinaturasPorConta(List<SBQQ__Subscription__c> assinaturas) {
        Map<Id, List<SBQQ__Subscription__c>> assinaturasPorAccountId = new Map<Id, List<SBQQ__Subscription__c>>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            if(assinaturasPorAccountId.containsKey(assinatura.SBQQ__Account__c)) {
                assinaturasPorAccountId.get(assinatura.SBQQ__Account__c).add(assinatura);
            } else {
                assinaturasPorAccountId.put(assinatura.SBQQ__Account__c, new List<SBQQ__Subscription__c> {assinatura});
            }
        }
        return assinaturasPorAccountId;
    }

    private Boolean atingiuLimiteVencimentoPrimeiraCobranca(List<Case> casosInadimplentes) {
        return casosInadimplentes[0].Vencimento_da_fatura__c.daysBetween(Date.today()) >= ConfiguracaoEmpresaUtils.obterTempoDoLimiteVencimentoDaFaturaMaisAntiga();
    }   

    private Boolean atingiuLimiteDeCasosDeCobrancaEmAberto(List<Case> casosInadimplentes) {
        return casosInadimplentes.size() >= ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
    }

    private Boolean atingiuLimiteDeFaturasEmAbertoNaVindi(CobrancaVindiCallout.ChargeResponse resposta) {
        return resposta.quantidadeDeFaturasEmAberto() >= ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
    }

    private List<Case> procurarCasosComFaturaPagaNaVindi(CobrancaVindiCallout.ChargeResponse resposta, List<Case> casosInadimplentes) {
        List<Case> casosComFaturaPaga = new List<Case>();
        for (Case caso : casosInadimplentes) {
            for (CobrancaVindiCallout.Charge charge : resposta.charges) {
                if (caso.Id_Fatura_Vindi__c == String.valueOf(charge.bill.id) && charge.status == 'paid') { 
                    casosComFaturaPaga.add(caso);
                    break;
                }
            }
        }
        return casosComFaturaPaga;
    }

    private void fecharCasos(List<Case> casosParaFinalizar) {
        List<Case> casosFinalizados = new List<Case>();
        for (Case caso : casosParaFinalizar) {
            caso.Status = CasePickListsValues.FINALIZADO;
            caso.Motivo_da_finalizacao__c = CasePickListsValues.MOTIVO_FINALIZACAO_CANCELAMENTO_INVOLUNTARIO;
            casosFinalizados.add(caso);
        }

        this.caseRepo.atualizar(casosFinalizados);
    }
}
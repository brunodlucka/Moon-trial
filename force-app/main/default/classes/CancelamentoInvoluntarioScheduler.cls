global class CancelamentoInvoluntarioScheduler implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    ContratoPaiRepository contratoPaiRepo = new ContratoPaiRepository();
    CaseRepository caseRepo = new CaseRepository();
    AccountRepository accRepo = new AccountRepository();
    SubscriptionRepository assinaturaRepo = new SubscriptionRepository();
    ProtocoloRepository protoRepo = new ProtocoloRepository();
    AdministracaodeAssuntosRepository assuntoRepo = new AdministracaodeAssuntosRepository();
    CobrancaVindiCallout cobrancaVindiCallOut = new CobrancaVindiCallout();
    
    Map<Id, Account> contaPorIdMap = new Map<Id, Account>();
    Map<Id, List<SBQQ__Subscription__c>> assinaturasPorContaMap = new Map<Id, List<SBQQ__Subscription__c>>();
    Map<Id, List<Case>> casosPorContaMap = new Map<Id, List<Case>>();
    Map<Id, Contrato_Pai__c> contratoPaiPorContaMap = new Map<Id, Contrato_Pai__c>();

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
        System.debug('execute contaPorIdMap: ' + this.contaPorIdMap);
        System.debug('execute assinaturasPorContaMap: ' + this.assinaturasPorContaMap);
        System.debug('execute casosPorContaMap: ' + this.casosPorContaMap);
        System.debug('execute contratoPaiPorContaMap: ' + this.contratoPaiPorContaMap);

        for (Account conta : this.contaPorIdMap.values()) {
            try {
                List<Case> casosInadimplentes = this.casosPorContaMap.get(conta.Id);
    
                if (!atingiuLimiteDeCasosDeCobrancaEmAberto(casosInadimplentes)) { continue; }
                if (!atingiuLimiteVencimentoPrimeiraCobranca(casosInadimplentes)) { continue; }

                CobrancaVindiCallout.ChargeResponse resposta = this.cobrancaVindiCallOut.consultarCobrancaPor(conta.Id_Vindi__c);

                if (!atingiuLimiteDeFaturasEmAbertoNaVindi(resposta)) {
                    List<Case> casosComFaturaPaga = procurarCasosComFaturaPagaNaVindi(resposta, casosInadimplentes);
                    fecharCasos(casosComFaturaPaga);
                    continue;
                }

                Case casoCancelamento = criarCasoInvoluntario(conta);
                System.debug('execute casoCancelamento: ' + casoCancelamento);

                Contrato_Pai__c contratoPai = this.contratoPaiPorContaMap.get(conta.Id);

                cancelar(conta, contratoPai, casoCancelamento);
            } catch (Exception ex) {
                System.debug('conta exception: ' + conta);
                new Log().excecao(ex, conta);
            }            
        }
    }

    private void cancelar(Account conta, Contrato_Pai__c contratoPai, Case casoCancelamento) {
        List<SBQQ__Subscription__c> assinaturasPorConta = this.assinaturasPorContaMap.get(conta.Id);
        List<EfetuarCancelInvoluntarioUseCase.ParametrosProcesso> parametrosDeCancelamento = montarEstruturaDeCalculoDeValoresDeCancelamento(assinaturasPorConta, contratoPai, casoCancelamento);
        
        SBQQ.TriggerControl.disable();  //Desabilita as triggers padrao do CPQ que não temos acesso.
        try {
            System.debug('cancelar conta: ' + conta.Id);
            System.debug('cancelar parametrosDeCancelamento: ' + parametrosDeCancelamento);
            new EfetuarCancelInvoluntarioUseCase(parametrosDeCancelamento, casoCancelamento, conta.Id).iniciar();
            System.debug('cancelar pos chamada useCase');
        } 
        catch (Exception ex) {
            SBQQ.TriggerControl.enable();
            throw ex;
        }
        SBQQ.TriggerControl.enable();
    }
    
    private Boolean saldoFinalPositivo(Case casoInvoluntario) {return casoInvoluntario.Saldo_Final__c > 0;}
    
    private Boolean saldoFinalNegativo(Case casoInvoluntario) {return casoInvoluntario.Saldo_Final__c < 0;}

    private List<EfetuarCancelInvoluntarioUseCase.ParametrosProcesso> montarEstruturaDeCalculoDeValoresDeCancelamento(List<SBQQ__Subscription__c> assinaturas, Contrato_Pai__c contratoPai, Case casoCancelemento){
        List<CalculoValoresAssinaturaController.FlowInputs> listaDeValoreCalculados = new List<CalculoValoresAssinaturaController.FlowInputs>();
        List<EfetuarCancelInvoluntarioUseCase.ParametrosProcesso> listaDeEstruturaCancelemnto = new List<EfetuarCancelInvoluntarioUseCase.ParametrosProcesso>();
        Integer contadorDeAssinaturaAtiva = assinaturas.size();

        for(SBQQ__Subscription__c assinatura : assinaturas){
            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calcularMultas(assinatura, (Integer)assinatura.DiariasNaoUtilizadas__c, contadorDeAssinaturaAtiva, contratoPai.Data_Inicio__c );
            EfetuarCancelInvoluntarioUseCase.ParametrosProcesso param = new EfetuarCancelInvoluntarioUseCase.ParametrosProcesso();

            param.subscriptionId = assinatura.id;
            param.casoId = casoCancelemento.Id;
            param.diariasUtilizadas = (Integer)assinatura.DiariasUtilizadas__c;
            param.multaNaoCompensatoria = resultado.multaNaoCompensatoria;
            param.multaPermanenciaMinima = resultado.multaPermanenciaMinima;
            param.valorPago = resultado.valorPago;
            param.motivoCancelamento = CasePickListsValues.CLIENTE_INADIMPLENTE_EM_4_PARCELAS;
            param.saldoFinal = resultado.saldoFinal;
            param.numAssinaturasAtivas = contadorDeAssinaturaAtiva;
            param.multaAdesao = resultado.multaAdesao;
            param.debitosPendentes = resultado.debitosPendentes;
            param.idsMultasEmAberto = resultado.idsMultasEmAberto;
            if(isUltimaAssinaturaAtiva(contadorDeAssinaturaAtiva)){
                param.cancelamentoTotalOuParcial = 'Total';
            }else{
                param.cancelamentoTotalOuParcial = 'Parcial';
            }
            contadorDeAssinaturaAtiva = contadorDeAssinaturaAtiva-1;
            listaDeEstruturaCancelemnto.add(param);
        }
        return listaDeEstruturaCancelemnto;
    }
    
    private CalculadoraValoresAssinaturaUseCase.Resultado calcularMultas(SBQQ__Subscription__c assinatura, Integer diasAlterados, Integer numAssinaturasAtivas, Date dataAtivacaoContratoPai){

        String assinaturaVindiId = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        String produtoVindiId = assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
        AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProductItem(produtoVindiId);
        CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraCancelamentoAssinaturaUseCase(assinatura, diasAlterados, productItem.cycles, numAssinaturasAtivas, dataAtivacaoContratoPai);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();
        return resultado;
    }        
    
    private Boolean isUltimaAssinaturaAtiva(Integer contadorDeAssinaturaAtiva){
        return contadorDeAssinaturaAtiva == 1;
    }

    private Protocolo__c criarProtocoloParaCasoInvoluntario(Account conta) {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        protocolo.Origem__c = 'Automação';
        return protocolo;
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
        return casosInadimplentes.size() == ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
    }

    private Boolean atingiuLimiteDeFaturasEmAbertoNaVindi(CobrancaVindiCallout.ChargeResponse resposta) {
        return resposta.charges.size() >= ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
    }

    private List<Case> procurarCasosComFaturaPagaNaVindi(CobrancaVindiCallout.ChargeResponse resposta, List<Case> casosInadimplentes) {
        List<Case> casosComFaturaPaga = new List<Case>();
        for (Case caso : casosInadimplentes) {
            Boolean encontrouFaturaDoCaso = false;
            for (CobrancaVindiCallout.Charge charge : resposta.charges) {
                if (caso.Id_Fatura_Vindi__c == String.valueOf(charge.bill.id)) {
                    encontrouFaturaDoCaso = true;
                    break;
                }
            }

            if (!encontrouFaturaDoCaso) {
                casosComFaturaPaga.add(caso);
            }
        }
        return casosComFaturaPaga;
    }

    private void fecharCasos(List<Case> casosComFaturaPaga) {
        List<Case> casosFinalizados = new List<Case>();
        for (Case casoComFaturaPaga : casosComFaturaPaga) {
            casoComFaturaPaga.Status = CasePickListsValues.FINALIZADO;
            casosFinalizados.add(casoComFaturaPaga);
        }

        this.caseRepo.atualizar(casosFinalizados);
    }
}
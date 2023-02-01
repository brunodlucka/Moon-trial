public class CancelamentoInvoluntarioUseCase {
    ContratoPaiRepository contratoPaiRepo;
    CaseRepository caseRepo;
    AccountRepository accRepo;
    SubscriptionRepository assinaturaRepo;
    ProtocoloRepository protoRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    
    Map<Id, Account> contaPorIdMap;
    Map<Id, List<SBQQ__Subscription__c>> assinaturasPorContaMap;
    Map<Id, List<Case>> casosPorContaMap;
    
    public CancelamentoInvoluntarioUseCase() {
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.accRepo = new AccountRepository();
        this.assinaturaRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();
        this.protoRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
    }
    
    public void iniciar() {
        List<Contrato_Pai__c> contratosInadimplentes = contratoPaiRepo.obterContratosQueExcederamLimiteDeCobranca(ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto());
        System.debug('contratosInadimplentes: ' + contratosInadimplentes.size());
        montarMapas(contratosInadimplentes);
        enfileirarCancelamento(contratosInadimplentes);
    }
    
    private void enfileirarCancelamento(List<Contrato_Pai__c> contratosInadimplentes) {

        for(Contrato_Pai__c contratoPai : contratosInadimplentes){
            Account conta = contaPorIdMap.get(contratoPai.Conta__c);
            
            List<Case> casosInadimplentes = casosPorContaMap.get(conta.Id);
            if(!atingiuLimiteDeCasosDeCobrancaEmAberto(casosInadimplentes)){
                continue;
            }
            
            if(!atingiuLimiteVencimentoPrimeiraCobranca(casosInadimplentes)){
                continue;
            }
            Case casoCancelamento = criarCasoInvoluntario(conta);
            System.enqueueJob(new CancelarContratos(conta, contratoPai, casosInadimplentes, assinaturasPorContaMap, casoCancelamento));
        }
    }
    
    public class CancelarContratos implements Queueable, Database.AllowsCallouts {
        Map<Id, List<SBQQ__Subscription__c>> assinaturasPorContaMap;
        CobrancaVindiCallout cobrancaVindiCallOut;
        Account conta;
        AdministracaodeAssuntosRepository assuntoRepo;
        Contrato_Pai__c contratoPai;
        CaseRepository caseRepo;
        SubscriptionRepository assinaRepo;
        ProtocoloRepository protoRepo;
        List<Case> casosInadimplentes;
        Case casoCancelamento;
        
        public CancelarContratos(Account conta, Contrato_Pai__c contratoPai, List<Case> casosInadimplentes, Map<Id, List<SBQQ__Subscription__c>> assinaturasPorContaMap, Case casoCancelamento) {
            this.conta = conta;
            this.assinaRepo = new SubscriptionRepository();
            this.contratoPai = contratoPai;
            this.casoCancelamento = casoCancelamento;
            this.assinaturasPorContaMap = assinaturasPorContaMap;
            this.casosInadimplentes = casosInadimplentes;
            this.cobrancaVindiCallOut = new CobrancaVindiCallout();
            this.protoRepo = new ProtocoloRepository();
            this.caseRepo = new CaseRepository();
            this.assuntoRepo = new AdministracaodeAssuntosRepository();
        }

        public void execute(QueueableContext context) {
            try {
                CobrancaVindiCallout.ChargeResponse resposta = cobrancaVindiCallOut.consultarCobrancaPor(conta.Id_Vindi__c);
                
                if(!atingiuLimiteDeFaturasEmAbertoNaVindi(resposta)){
                    List<Case> casosComFaturaPaga = procurarCasosComFaturaPagaNaVindi(resposta, casosInadimplentes);
                    fecharCasos(casosComFaturaPaga);
                    caseRepo.excluir(casoCancelamento);
                    return;
                }
                
                cancelar(conta, contratoPai, casoCancelamento);
            } 
            catch (Exception ex) {
                new Log().excecao(ex);
            }
            
        }
        
        private void cancelar(Account conta, Contrato_Pai__c contratoPai, Case casoCancelamento) {
            List<SBQQ__Subscription__c> assinaturasPorConta = assinaturasPorContaMap.get(conta.Id);
            List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> parametrosDeCancelamento = montarEstruturaDeCalculoDeValoresDeCancelamento(assinaturasPorConta, contratoPai, casoCancelamento);
            
            SBQQ.TriggerControl.disable();  //Desabilita as triggers padrao do CPQ que não temos acesso.
            try {
                new EfetuarCancelamentoAssinaturaUseCase(parametrosDeCancelamento).iniciar();
                finalizarOperacaoesCancelamento(conta, parametrosDeCancelamento, casoCancelamento);
            } 
            catch (Exception ex) {
                SBQQ.TriggerControl.enable();
                throw ex;
            }
            SBQQ.TriggerControl.enable();
        }

        private void finalizarOperacaoesCancelamento(Account conta, List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> parametrosDeCancelamento, Case casoCancelamento){

            List<SBQQ__Subscription__c> assinaturasPorConta = assinaturasPorContaMap.get(conta.Id);
            assinaturasPorConta = this.assinaRepo.obterPorId(obterAssinaturasIds(assinaturasPorConta));//analisar necessidade
            
          	List<SBQQ__Subscription__c> assinaturasCancelamentoInvoluntario = calcularValoresPendentesAposCancelamentoTotal(casoCancelamento, parametrosDeCancelamento, assinaturasPorConta);
            assinaRepo.atualizar(assinaturasCancelamentoInvoluntario);
            caseRepo.atualizar(casoCancelamento);
        }
        
        private List<SBQQ__Subscription__c> calcularValoresPendentesAposCancelamentoTotal(Case casoCancelamento, List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> parametrosDeCancelamento, List<SBQQ__Subscription__c> assinaturasPorConta) {
            List<SBQQ__Subscription__c> assinaturasCancelamentoInvoluntario = new List<SBQQ__Subscription__c>();
            casoCancelamento.Cancelamento_Parcial_ou_Total__c = CasePickListsValues.TOTAL;
            Decimal multaPermanenciaMinima = 0;
            Decimal multaNaoCompensatoria = 0;
            Decimal multaAdesao = 0;
            Decimal debitosPendentes = 0;
            Decimal valorPago = 0;
            Decimal saldoFinal = 0;
            Decimal valorDiariasUtilizadas = 0;
            String assinaturasCanceladas = '';
            for (SBQQ__Subscription__c assinatura : assinaturasPorConta) {
                for (EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametro : parametrosDeCancelamento) {
                    if(assinatura.id == parametro.subscriptionId){
                        multaPermanenciaMinima = multaPermanenciaMinima + parametro.multaPermanenciaMinima;
                        casoCancelamento.Multa_por_permanencia_minima__c = multaPermanenciaMinima;
                        multaNaoCompensatoria = multaNaoCompensatoria + parametro.multaNaoCompensatoria;
                        casoCancelamento.Multa_nao_compensatoria__c = multaNaoCompensatoria;
                        multaAdesao = multaAdesao + parametro.multaAdesao;
                        casoCancelamento.Multa_de_Adesao__c = multaAdesao;
                        debitosPendentes = debitosPendentes + parametro.debitosPendentes;
                        casoCancelamento.Debitos_pendentes__c = debitosPendentes;
                        valorPago = valorPago + parametro.valorPago;
                        casoCancelamento.Valor_Pago_Assinaturas_Canceladas__c = valorPago;
                        saldoFinal = saldoFinal + parametro.saldoFinal;
                        casoCancelamento.Saldo_Final__c = saldoFinal;
                        valorDiariasUtilizadas = valorDiariasUtilizadas + assinatura.DiariasUtilizadas__c * assinatura.SBQQ__NetPrice__c;
                        casoCancelamento.Valor_Total_Diarias_Utilizadas__c = valorDiariasUtilizadas;
                        assinaturasCanceladas = assinaturasCanceladas + '\n' + assinatura.name + ' - ' + assinatura.SBQQ__ProductName__c;
                        casoCancelamento.Assinaturas_Canceladas__c = assinaturasCanceladas;
                    }
                    if(saldoFinalPositivo(casoCancelamento)) {
                        assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO;
                    } else if(saldoFinalNegativo(casoCancelamento)) {
                        assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO;
                    } else {
                        assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;
                    }
                    casoCancelamento.Tipo_de_cancelamento__c = assinatura.Status__c;
                }
                assinaturasCancelamentoInvoluntario.add(assinatura);
            }
            System.debug('Caso Involuntario' + casoCancelamento);
            return assinaturasCancelamentoInvoluntario;
        }
        
        private Boolean saldoFinalPositivo(Case casoInvoluntario) {return casoInvoluntario.Saldo_Final__c > 0;}
        
        private Boolean saldoFinalNegativo(Case casoInvoluntario) {return casoInvoluntario.Saldo_Final__c < 0;}
        
        private List<Id> obterAssinaturasIds(List<SBQQ__Subscription__c> assinaturas){
            List<Id> idsAssinaturas = new List<Id>();
            for(SBQQ__Subscription__c assinatura : assinaturas){
                Id idAssinatura = assinatura.id;
                idsAssinaturas.add(idAssinatura);
            }

            return idsAssinaturas;
        }
        
        private void fecharCasos(List<Case> casosComFaturaPaga){
            List<Case> casosFinalizados = new List<Case>();
            for(Case casoComFaturaPaga : casosComFaturaPaga){
                casoComFaturaPaga.Status = CasePickListsValues.FINALIZADO;
                casosFinalizados.add(casoComFaturaPaga);
            }

            caseRepo.atualizar(casosFinalizados);
        }
        
        private Boolean atingiuLimiteDeFaturasEmAbertoNaVindi(CobrancaVindiCallout.ChargeResponse resposta){
            return resposta.charges.size() >= ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
        }
        
        private List<Case> procurarCasosComFaturaPagaNaVindi(CobrancaVindiCallout.ChargeResponse resposta, List<Case> casosInadimplentes){

        List<Case> casosComFaturaPaga = new List<Case>();
        for(Case caso : casosInadimplentes) {
            Boolean encontrouFaturaDoCaso = false;
           for(CobrancaVindiCallout.Charge charge : resposta.charges) {
                if(caso.Id_Fatura_Vindi__c == String.valueOf(charge.bill.id)) {
                    encontrouFaturaDoCaso = true;
                    break;
                }
            }


            if(!encontrouFaturaDoCaso) {
                casosComFaturaPaga.add(caso);
            }

        }
        return casosComFaturaPaga;
    }
        
        private List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> montarEstruturaDeCalculoDeValoresDeCancelamento(List<SBQQ__Subscription__c> assinaturas, Contrato_Pai__c contratoPai, Case casoCancelemento){
            List<CalculoValoresAssinaturaController.FlowInputs> listaDeValoreCalculados = new List<CalculoValoresAssinaturaController.FlowInputs>();
            List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> listaDeEstruturaCancelemnto = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
            Integer contadorDeAssinaturaAtiva = assinaturas.size();
    
            for(SBQQ__Subscription__c assinatura : assinaturas){
                CalculadoraValoresAssinaturaUseCase.Resultado resultado = calcularMultas(assinatura, (Integer)assinatura.DiariasNaoUtilizadas__c, contadorDeAssinaturaAtiva, contratoPai.Data_Inicio__c );
                EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso param = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
    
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
            System.debug('assinaturaVindiId : ' + assinaturaVindiId);
            String produtoVindiId = assinatura.SBQQ__Product__r.IdVindi__c;
            System.debug('produtoVindiId : ' + produtoVindiId);
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturaVindiId);
            System.debug('response : ' + JSON.serialize(response));
            AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProduto(produtoVindiId);
            System.debug('productItem : ' + JSON.serialize(productItem));
            System.debug('productItem.cycles : ' + productItem.cycles);
            System.debug('assinatura : ' + assinatura);
            System.debug('diasAlterados : ' + diasAlterados);
            System.debug('numAssinaturasAtivas : ' + numAssinaturasAtivas);
            System.debug('dataAtivacaoContratoPai : ' + dataAtivacaoContratoPai);
            CalculadoraValoresAssinaturaUseCase calculadora = new CalculadoraCancelamentoAssinaturaUseCase(assinatura, diasAlterados, productItem.cycles, numAssinaturasAtivas, dataAtivacaoContratoPai);
            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();
            System.debug('resultado : ' + resultado);
            return resultado;
        }        
        
        private Boolean isUltimaAssinaturaAtiva(Integer contadorDeAssinaturaAtiva){
            return contadorDeAssinaturaAtiva == 1;
        }
    }
          
    private Case criarCasoInvoluntario(Account conta){
        ContactRepository contatoRepo = new ContactRepository();
        
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        protocolo.Origem__c = 'Automação';
        protoRepo.cadastrar(protocolo);


        Case casoInvoluntario = new Case();
        Administracao_de_Assuntos__c assunto = assuntoRepo.obterPorIdExterno('AS-0089');
        Contact contatoPrincipal = contatoRepo.obterContatoPrincipalDa(conta);
        casoInvoluntario.AccountId = conta.Id;
        casoInvoluntario.ContactId = contatoPrincipal.Id;
        casoInvoluntario.Protocolo__c = protocolo.id;
        casoInvoluntario.Origin = CasePickListsValues.AUTOMATICO;
        casoInvoluntario.RecordTypeId = ConfiguracaoEmpresaUtils.CANCELAMENTO_DE_ASSINATURA_RT;
        casoInvoluntario.Assunto__c = assunto?.Id;
        casoInvoluntario.Priority = CasePickListsValues.PRIORIDADE_BAIXA;
        casoInvoluntario.Status = CasePickListsValues.FINALIZADO;
        casoInvoluntario.Categoria__c = CasePickListsValues.AUTOMATICO;
        casoInvoluntario.Motivo_do_cancelamento__c = CasePickListsValues.CLIENTE_INADIMPLENTE_EM_4_PARCELAS;
        caseRepo.cadastrar(casoInvoluntario);
        return casoInvoluntario;
    }
    
    private void montarMapas(List<Contrato_Pai__c> contratosInadimplentes) {
        System.debug('Contratos inadimplentes >>>> ' + contratosInadimplentes);
        
        List<Id> contasId = obterAccountIds(contratosInadimplentes);
        System.debug('contasId >>>> ' + contasId);

        this.contaPorIdMap = new Map<Id, Account>(accRepo.obterPorIds(contasId));
        System.debug('contaPorIdMap >>>> ' + this.contaPorIdMap);

        List<Case> casosInadimplentes = caseRepo.obterCasosInadimplentesAbertoPor(contasId);
        System.debug('casosInadimplentes: ' + casosInadimplentes.size());

        this.casosPorContaMap = obterCasosPorConta(casosInadimplentes);
        System.debug('casosPorContaMap >>>> ' + casosPorContaMap);

        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPor(contasId);
        system.debug('Todas assinaturas:' + json.serialize(assinaturas));

        this.assinaturasPorContaMap = obterAssinaturasPorConta(assinaturas);
        System.debug('casosPorContaMap >>>> ' + this.assinaturasPorContaMap);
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
    
    private static List<Id> obterAccountIds(List<Contrato_Pai__c> contratosInadimplentes) {
        List<Id> ids = new List<Id>();
        for(Contrato_Pai__c contrato : contratosInadimplentes) {
            Id contaId = contrato.Conta__c;
            ids.add(contaId);
        }
        return ids;
    }

    private Boolean atingiuLimiteVencimentoPrimeiraCobranca(List<Case> casosInadimplentes){
        return casosInadimplentes[0].Vencimento_da_fatura__c.daysBetween(Date.today()) >= ConfiguracaoEmpresaUtils.obterTempoDoLimiteVencimentoDaFaturaMaisAntiga();
    }   

    private Boolean atingiuLimiteDeCasosDeCobrancaEmAberto(List<Case> casosInadimplentes){
        return casosInadimplentes.size() == ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto();
    }
}
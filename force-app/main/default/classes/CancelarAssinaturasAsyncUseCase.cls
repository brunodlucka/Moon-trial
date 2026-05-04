/**
 * UseCase utilizada para realizar as integrações assincronas Vindi e SAP no processo de cancelamento de assinaturas.
 * Todos os itens de manutenção envolvidos nesse processo são utilizados para trackear/integrar com os sistemas externos. 
 * Caso o saldo final do processo seja negativo, uma fatura avulsa na Vindi é criada.
 * Autor: Leonardo Barão
 * Data: 12/03/2025
 */
public class CancelarAssinaturasAsyncUseCase {

    @future(callout=true) 
    public static void executarAsync(Set<Id> assinaturaIds, Id casoId) {
        new CancelarAssinaturasAsync(assinaturaIds, casoId).executar();
    }

    public class CancelarAssinaturasAsync {
        Set<SObject> listaAtualizacoesSalesforce;

        Decimal saldoFinal = 0;
        Decimal valorPago = 0;
        Decimal totalMulta = 0;
        Decimal totalDiariasUtilizadas = 0;
        Boolean clienteTemPedidoAbertoSAP = false;
    
        Account conta;
        Contrato_Pai__c contratoPai;
        Case casoCancelamento;
        Carta_de_Credito__c cartaDeCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito = new List<Resgate_de_Credito__c>();

        Log log;
        TokenSAP token;
    
        List<SBQQ__Subscription__c> assinaturasAtivas;
        List<Item_de_manutencao__c> itensDeManutencao;
        List<Item_de_manutencao__c> itensDebitosPendentes;
        
        Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap;
        
        Map<Id, Contract> mapContratosFilho = new Map<Id, Contract>();
        Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();

        Map<String, Item_de_manutencao__c> mapAssinaturaItemValorPago = new Map<String, Item_de_manutencao__c>();
        Map<String, Item_de_manutencao__c> mapAssinaturaItemMultaCancelamento = new Map<String, Item_de_manutencao__c>();
        Map<String, Item_de_manutencao__c> mapAssinaturaItemDiariasUtilizadas = new Map<String, Item_de_manutencao__c>();
        Map<String, Item_de_manutencao__c> mapAssinaturaItemDiariasNaoUtilizadas = new Map<String, Item_de_manutencao__c>();
        Map<String, Item_de_manutencao__c> mapAssinaturaItemEstornoDeDiariasUtilizadas = new Map<String, Item_de_manutencao__c>();
        
        List<Item_de_manutencao__c> itensParaAtualizar = new List<Item_de_manutencao__c>();
    
        // repos
        CaseRepository caseRepo;
        ItemDeManutencaoRepository itemDeManutRepo;
        AccountRepository accRepo;
        ContratoPaiRepository contratoPaiRepo;
        SubscriptionRepository subscriptionRepo;
        SObjectRepository sobjectRepo;
    
        // callouts
        FaturaVindiCallout faturaVindiCallout;
        AssinaturaVindiCallout assinaturaVindiCallout;
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
        PedidoSAPCallout pedidoSAPCallout;
        AssinaturaSAPCallout assinaturaSAPCallout;
        CriarCartaDeCreditoSAPCallout creditNotesSAPCallout;
        ParcelaSAPCallout parcelaSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSAPCallout;
        ParcelinhaSAPCallout parcelinhaSAPCallout;
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    
        /* parametros estaticos */
        private final String IDVINDI_MULTA_CANCELAMENTO = ConfiguracaoEmpresaUtils.obterProdutoMultaCancelamentoIdVindi();
        private final String IDVINDI_DIARIAS_UTILIZADAS = ConfiguracaoEmpresaUtils.obterProdutoDiariasUtilizadasIdVindi();
        private final String IDVINDI_CREDITO_VALORPAGO = ConfiguracaoEmpresaUtils.obterProdutoCreditoValorPagoIdVindi();

        public CancelarAssinaturasAsync(Set<Id> assinaturaIds, Id casoId) {
            this.listaAtualizacoesSalesforce = new Set<SObject>();

            this.caseRepo = new CaseRepository();
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.accRepo = new AccountRepository();
            this.contratoPaiRepo = new ContratoPaiRepository();
            this.subscriptionRepo = new SubscriptionRepository();
            this.sobjectRepo = new SObjectRepository();
    
            this.log = new Log();
            
            this.faturaVindiCallout = new FaturaVindiCallout(this.log);
            this.assinaturaVindiCallout = new AssinaturaVindiCallout(this.log);
            this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
            
            this.token = new TokenSAP(this.log);
            this.pedidoSAPCallout = new PedidoSAPCallout(this.log, this.token);
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);
            this.creditNotesSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
            this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
            this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallOut(this.log, this.token);
            this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
            this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);

            this.casoCancelamento = this.caseRepo.obterPorId(casoId);
            this.itensDeManutencao = this.itemDeManutRepo.obterItensDeManutencaoPorCaso(casoId);
            this.itensDebitosPendentes = this.itemDeManutRepo.obterItensDebitosPendentesParaCancelamento(assinaturaIds);
            obterItensDebitoPendentesOutrasAssinaturas(assinaturaIds);
            
            this.conta = this.accRepo.obterPorId(this.casoCancelamento.AccountId);
            this.contratoPai = this.contratoPaiRepo.obterPor(this.casoCancelamento.AccountId);
    
            preencherMapaDeAssinaturaEContratoFilhoPorId(assinaturaIds);
<<<<<<< HEAD
=======

            System.debug('[CancelarAssinaturasAsyncUseCase] > ANTES DO FOR DE IMs > this.itensDeManutencao: ' + this.itensDeManutencao);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    
            for (Item_de_manutencao__c im : this.itensDeManutencao) {
                if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA) {
                    this.totalMulta += im.ValorTotal__c;
                    this.mapAssinaturaItemMultaCancelamento.put(im.Assinatura__r.Name, im);
                } else if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS) {
<<<<<<< HEAD
                    this.totalDiariasUtilizadas += im.ValorTotal__c;
                    this.mapAssinaturaItemDiariasUtilizadas.put(im.Assinatura__r.Name, im);
=======
                    System.debug('[CancelarAssinaturasAsyncUseCase] > Entrou no IF de DIARIAS_UTILIZADAS');
                    this.totalDiariasUtilizadas += im.ValorTotal__c;
                    this.mapAssinaturaItemDiariasUtilizadas.put(im.Assinatura__r.Name, im);
                    System.debug('[CancelarAssinaturasAsyncUseCase] > im: ' + im);
                    System.debug('[CancelarAssinaturasAsyncUseCase] > this.mapAssinaturaItemDiariasUtilizadas: ' + this.mapAssinaturaItemDiariasUtilizadas);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                } else if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_NAO_UTILIZADAS) {
                    this.mapAssinaturaItemDiariasNaoUtilizadas.put(im.Assinatura__r.Name, im);
                } else if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS) {
                    this.valorPago += im.ValorTotal__c;
                    this.mapAssinaturaItemValorPago.put(im.Assinatura__r.Name, im);
                } else if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ESTORNO_DIARIAS_UTILIZADAS) {
                    this.mapAssinaturaItemEstornoDeDiariasUtilizadas.put(im.Assinatura__r.Name, im);
                }
            }

            // recupera carta de credito e resgates de credito para reconciliacao
            if (this.valorPago > 0) {
                this.cartaDeCredito = new CartaDeCreditoRepository().obterCartaDeCreditoPorIdDeCaso(casoId);

                if (this.cartaDeCredito?.Id != null) {
                    this.resgatesDeCredito = new ResgateDeCreditoRepository().obterResgatesDeCreditoParaReconciliacao(this.cartaDeCredito.Id);
                }
            }
    
            this.saldoFinal = this.valorPago - (this.totalMulta + this.totalDiariasUtilizadas);
        }

        public void executar() {
            try {
                realizarOperacoesVindi();
                criacaoEAtualizacaoDosItensNoSAP();
                criacaoDeCreditoEReconciliacaoDosItensNoSAP();
                // cancelarContratoGuardaChuva();
                realizarOperacoesSalesforce();
            } catch (Exception ex) {
                System.debug('Exception CancelAsync >>> ' + ex.getMessage());
                System.debug(ex.getStackTraceString());
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.casoCancelamento.AccountId);
                this.log.salvar();
            }
        }

        private void realizarOperacoesSalesforce() {
            if (this.casoCancelamento.Motivo_do_cancelamento__c == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS && this.valorPago > 0) {
                criarCasoDeReembolso();
            }

            for (Item_de_manutencao__c imVp : this.mapAssinaturaItemValorPago.values()) {
                this.listaAtualizacoesSalesforce.add(imVp);
            }

            for (Item_de_manutencao__c imMulta : this.mapAssinaturaItemMultaCancelamento.values()) {
                this.listaAtualizacoesSalesforce.add(imMulta);
            }

            for (Item_de_manutencao__c imDiariasUtilizadas : this.mapAssinaturaItemDiariasUtilizadas.values()) {
                this.listaAtualizacoesSalesforce.add(imDiariasUtilizadas);
            }

            for (Item_de_manutencao__c imParaAtualizar : this.itensParaAtualizar) {
                this.listaAtualizacoesSalesforce.add(imParaAtualizar);
            }

            List<SObject> listaOrganizada = new List<SObject> (this.listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            this.sobjectRepo.cadastrarAtualizar(listaOrganizada);
        }

        private void criacaoDeCreditoEReconciliacaoDosItensNoSAP() {
            if (this.cartaDeCredito?.Id != null && this.cartaDeCredito.DocEntry_SAP__c == null) {
                CriarCartaDeCreditoSAPUseCase useCaseCarta = new CriarCartaDeCreditoSAPUseCase(this.cartaDeCredito, this.log, this.token);
                useCaseCarta.definirItensDeValoresPagosParaCartaDeCancelamento(this.mapAssinaturaItemValorPago.values());
                useCaseCarta.executar();
                this.listaAtualizacoesSalesforce.add(this.cartaDeCredito);

                // gera as reconciliações dos itens de manutenção com a nota de entrada
                if (!this.resgatesDeCredito.isEmpty() && String.isNotEmpty(this.cartaDeCredito.DocEntry_SAP__c)) {
                    ReconciliacaoSAPCallOut.Reconciliation reconPayload = new ReconciliacaoSAPCallOut.Reconciliation();
                    
                    reconPayload.InternalReconciliationOpenTransRows = new List<ReconciliacaoSAPCallOut.InternalReconciliationOpenTransRow>();
                    reconPayload.ReconDate = String.valueOf(Date.today());
                    reconPayload.CardOrAccount = 'coaCard';

                    Decimal valorUtilizadoCredito = 0;
                    for (Resgate_de_Credito__c resgateCred : this.resgatesDeCredito) {
                        /* recupera o docentry e transnum gerados na integração do item de manutenção por assinatura */
                        String docEntry = '';
                        String transNum = '';
                        if (resgateCred.ItemDeManutencao__r.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA) {
                            docEntry = this.mapAssinaturaItemMultaCancelamento.get(resgateCred.ItemDeManutencao__r.Assinatura__r.Name).DocEntry__c;
                            transNum = this.mapAssinaturaItemMultaCancelamento.get(resgateCred.ItemDeManutencao__r.Assinatura__r.Name).TransNum__c;
                        } else if (resgateCred.ItemDeManutencao__r.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS) {
                            docEntry = this.mapAssinaturaItemDiariasUtilizadas.get(resgateCred.ItemDeManutencao__r.Assinatura__r.Name).DocEntry__c;
                            transNum = this.mapAssinaturaItemDiariasUtilizadas.get(resgateCred.ItemDeManutencao__r.Assinatura__r.Name).TransNum__c;
                        }

                        ReconciliacaoSAPCallOut.InternalReconciliationOpenTransRow itemParcela = new ReconciliacaoSAPCallOut.InternalReconciliationOpenTransRow();
                        itemParcela.ShortName = this.conta.Id_SAP_txt__c ?? this.conta.Id_SAP__c;
                        itemParcela.SrcObjTyp = '13';
                        itemParcela.Selected = 'tYES';
                        itemParcela.SrcObjAbs = Integer.valueOf(docEntry);
                        itemParcela.TransId = Integer.valueOf(transNum);
                        itemParcela.CreditOrDebit = 'codCredit';
                        itemParcela.ReconcileAmount = resgateCred.Valor_resgatado__c;

                        valorUtilizadoCredito += resgateCred.Valor_resgatado__c;

                        reconPayload.InternalReconciliationOpenTransRows.add(itemParcela);
                    }

                    if (valorUtilizadoCredito > 0) {
                        ReconciliacaoSAPCallOut.InternalReconciliationOpenTransRow itemCredito = new ReconciliacaoSAPCallOut.InternalReconciliationOpenTransRow();
                        itemCredito.ShortName = this.conta.Id_SAP_txt__c ?? this.conta.Id_SAP__c;
                        itemCredito.SrcObjTyp = '14';
                        itemCredito.Selected = 'tYES';
                        itemCredito.SrcObjAbs = Integer.valueOf(this.cartaDeCredito.DocEntry_SAP__c);
                        itemCredito.TransId = Integer.valueOf(this.cartaDeCredito.TransNum_SAP__c);
                        itemCredito.CreditOrDebit = 'codDebit';
                        itemCredito.ReconcileAmount = valorUtilizadoCredito;

                        reconPayload.InternalReconciliationOpenTransRows.add(itemCredito);
                    }

                    if (!reconPayload.InternalReconciliationOpenTransRows.isEmpty()) {
                        ReconciliacaoSAPCallOut.ReconciliationResponse responseRecon = this.reconciliacaoSAPCallout.criarReconciliacaoParaCancelamento(reconPayload);

                        // atualiza ReconNum nos resgates de credito
                        if (String.isNotEmpty(responseRecon?.ReconNum)) {
                            for (Resgate_de_Credito__c resgateCred : this.resgatesDeCredito) {
                                resgateCred.ReconNum__c = responseRecon.ReconNum;
                                this.listaAtualizacoesSalesforce.add(resgateCred);
                            }
                        }
                    }
                }
            }
        }
    
        private void realizarOperacoesVindi() {
            if (this.casoCancelamento.Id_Fatura_Vindi__c != null) return; //Garante que clientes que chegaram a passar pela Vindi não sejam cobrados novamente em reprocessamentos.
            criarFaturaAvulsaVindi();
            finalizarDebitosPendentesVindi();
        }
    
        private void criarFaturaAvulsaVindi() {
            if (this.saldoFinal < 0) {
                Map<String, String> formaPagtoDePara = new Map<String, String> {
                    ContratoPaiPickListsValues.CARTAO_CREDITO => CasePickListsValues.FORMA_PAGTO_CARTAO_DE_CREDITO,
                    ContratoPaiPickListsValues.DEBITO_CONTA => CasePickListsValues.FORMA_PAGTO_DEBITO_EM_CONTA,
                    ContratoPaiPickListsValues.BOLETO => CasePickListsValues.FORMA_PAGTO_BOLETO
                };
    
                FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
                bill.customer_id = this.conta.Id_Vindi__c;
    
                if (this.contratoPai.Forma_Pagamento__c == ContratoPaiPickListsValues.CARTAO_CREDITO) {
                    bill.payment_method_code = 'credit_card';
                } else {
                    if (this.contratoPai.Forma_Pagamento__c == ContratoPaiPickListsValues.DEBITO_CONTA)
                        bill.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(this.contratoPai.Banco__c);
                    else
                        bill.payment_method_code = 'bank_slip';
                }
                
                bill.bill_items = new List<FaturaVindiCallout.BillItem>();
                
                for (SBQQ__Subscription__c assinatura : this.assinaturaPorIdMap.values()) {
                    if (this.mapAssinaturaItemMultaCancelamento.containsKey(assinatura.Name)) {
                        FaturaVindiCallout.BillItem billItem = new FaturaVindiCallout.BillItem();
                        billItem.product_id = IDVINDI_MULTA_CANCELAMENTO;
                        billItem.description = assinatura.Name;
                        billItem.amount = this.mapAssinaturaItemMultaCancelamento.get(assinatura.Name).ValorTotal__c.toString();
                        bill.bill_items.add(billItem);
                    }
    
                    if (this.mapAssinaturaItemDiariasUtilizadas.containsKey(assinatura.Name)) {
                        FaturaVindiCallout.BillItem billItem = new FaturaVindiCallout.BillItem();
                        billItem.product_id = IDVINDI_DIARIAS_UTILIZADAS;
                        billItem.description = assinatura.Name;
                        billItem.amount = this.mapAssinaturaItemDiariasUtilizadas.get(assinatura.Name).ValorTotal__c.toString();
                        bill.bill_items.add(billItem);
                    }
    
                    if (this.mapAssinaturaItemValorPago.containsKey(assinatura.Name)) {
                        FaturaVindiCallout.BillItem billItem = new FaturaVindiCallout.BillItem();
                        billItem.product_id = IDVINDI_CREDITO_VALORPAGO;
                        billItem.description = assinatura.Name;
                        billItem.amount = (this.mapAssinaturaItemValorPago.get(assinatura.Name).ValorTotal__c * -1).toString();
                        bill.bill_items.add(billItem);
                    }
                }
    
                FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.cadastrar(bill);
    
                Decimal valorFatura = 0;
                if (billResponse != null && !billResponse.falhaNaChamada()) {
                    for (FaturaVindiCallout.BillItem item : billResponse.bill.bill_items) {
                        valorFatura += Decimal.valueOf(item.amount);
    
                        if (item.product.id == IDVINDI_MULTA_CANCELAMENTO) {
                            this.mapAssinaturaItemMultaCancelamento.get(item.description).IdFaturaVindi__c = billResponse.bill.id;
                            this.mapAssinaturaItemMultaCancelamento.get(item.description).IdVindi__c = item.id;
                        } else if (item.product.id == IDVINDI_DIARIAS_UTILIZADAS) {
                            this.mapAssinaturaItemDiariasUtilizadas.get(item.description).IdFaturaVindi__c = billResponse.bill.id;
                            this.mapAssinaturaItemDiariasUtilizadas.get(item.description).IdVindi__c = item.id;
                        } else if (item.product.id == IDVINDI_CREDITO_VALORPAGO) {
                            this.mapAssinaturaItemValorPago.get(item.description).IdFaturaVindi__c = billResponse.bill.id;
                            this.mapAssinaturaItemValorPago.get(item.description).IdVindi__c = item.id;
                        }
                    }
    
                    this.casoCancelamento.Id_Fatura_Vindi__c = billResponse.bill.id;
                    this.casoCancelamento.Vencimento_da_fatura__c = billResponse.bill.obterDataVencimento();
                    this.casoCancelamento.Valor_da_Fatura__c = valorFatura;
                    this.casoCancelamento.Forma_de_pagamento__c = formaPagtoDePara.get(this.contratoPai.Forma_Pagamento__c);
                    this.listaAtualizacoesSalesforce.add(this.casoCancelamento);
                }
            }
        }
    
        private void finalizarDebitosPendentesVindi() {
            if (estaOcorrendoUmCancelamentoTotal()) { 
                this.assinaturaVindiCallout.deletarAssinatura(this.conta.Id_Assinatura_Vindi__c); 
            } else {
                for (SBQQ__Subscription__c assinaturaCancelada : this.assinaturaPorIdMap.values()) {
                    this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(assinaturaCancelada.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c);
                }
    
                for (Item_de_manutencao__c debitoPendente : this.itensDebitosPendentes) {
                    this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(debitoPendente.IdVindi__c);
                }
            }
        }
    
        private void criacaoEAtualizacaoDosItensNoSAP() {
            try {
                verificaSeClientePossuiPedidoAbertoNoSAP();
    
                for (SBQQ__Subscription__c sub : this.assinaturaPorIdMap.values()) {
                    if (!this.mapContratosFilho.containsKey(sub.SBQQ__Contract__c)) {
                            this.mapContratosFilho.put(sub.SBQQ__Contract__c, sub.SBQQ__Contract__r);
                    } 

                    cancelarDescontoDeArredondamentoParcelao(sub);
                    Boolean pagamentoQuitado = verificaSePagamentoFoiQuitado(sub);
                    
                    if (this.casoCancelamento.Motivo_do_cancelamento__c == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS) {
                        estornarParcelao(sub);
                    } else { // criação dos itens brutos no SAP
                        if (assinaturaPossuiDiariasNaoUtilizadas(sub)) {

                            Item_de_manutencao__c itemDiariasNaoUtilizadas = this.mapAssinaturaItemDiariasNaoUtilizadas.get(sub.Name);

                            if (pagamentoQuitado) {
                                itemDiariasNaoUtilizadas.PagamentoQuitado__c = true;
                                this.itensParaAtualizar.add(itemDiariasNaoUtilizadas);
                            } else {
                                estornarDiarias(sub, itemDiariasNaoUtilizadas);
                            }
                        }
        
                        if (this.totalMulta > 0) {
                            Item_de_manutencao__c itemMulta = this.mapAssinaturaItemMultaCancelamento.get(sub.Name);
                            if (itemMulta != null && itemMulta.DocEntry__c == null) gerarParcelaUnicaParaMulta(sub, itemMulta);                            
                        }
        
                        if (assinaturaPossuiDiariasUtilizadas(sub)) {

                            Item_de_manutencao__c itemEstornoDeDiariasUtilizadas = this.mapAssinaturaItemEstornoDeDiariasUtilizadas.get(sub.Name);

                            if (pagamentoQuitado) {
                                itemEstornoDeDiariasUtilizadas.PagamentoQuitado__c = true;
                                this.itensParaAtualizar.add(itemEstornoDeDiariasUtilizadas);
                            } else {
                                if(itemEstornoDeDiariasUtilizadas != null) estornarDiarias(sub, itemEstornoDeDiariasUtilizadas);                                
                            }

                            gerarParcelaUnicaParaDiariasUtilizadas(sub);
                        }
                    }
                }

                estornarDebitosPendentes();
                
            } catch (Exception ex) {
                System.debug('Exception Cancelamento - realizarOperacoesSAP - ' + ex.getStackTraceString());
                this.log.excecaoSemSalvar(ex);
            }
        }

        private void criarCasoDeReembolso() {
            Case casoReembolso = new Case();
            casoReembolso.AccountId = this.conta.Id;
            casoReembolso.ContactId = new ContactRepository().obterContatoPrincipalDa(this.conta)?.Id;
            casoReembolso.Assunto__c = new AdministracaodeAssuntosRepository().obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.REEMBOLSO_7_DIAS)?.Id;
            casoReembolso.RecordTypeId = CasoTipoDeRegistro.FINANCEIRO;
            casoReembolso.Protocolo__c = this.casoCancelamento.Protocolo__c;
            casoReembolso.Description = 'Valor pago: ' + this.valorPago.toPlainString();
            casoReembolso.Origin = CasePickListsValues.AUTOMATICO;
            casoReembolso.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
            casoReembolso.Status = CasePickListsValues.FINALIZADO;
            casoReembolso.Categoria__c = CasePickListsValues.AUTOMATICO;
            this.listaAtualizacoesSalesforce.add(casoReembolso);
        }
    
        private void verificaSeClientePossuiPedidoAbertoNoSAP() {
            try {
                String idSAP = this.conta.Id_SAP_txt__c ?? this.conta.Id_SAP__c;
                PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(montarFiltro(idSAP));
                this.clienteTemPedidoAbertoSAP = pedidoResponse.clienteTemPedidoAberto();
            } catch (Exception ex) {
                this.clienteTemPedidoAbertoSAP = true;
                this.log.excecaoSemSalvar(ex);
            }
        }

        private Boolean verificaSePagamentoFoiQuitado(SBQQ__Subscription__c sub) {

            Item_de_manutencao__c itemValorPago = this.mapAssinaturaItemValorPago.get(sub.Name);

            Decimal margem = 0.50; // margem de tolerância (50 centavos).
            Decimal valorPago = itemValorPago != null ? itemValorPago.ValorTotal__c : 0;
            Decimal valorLiquido = sub.Valor_Total_Liquido_da_Assinatura__c;

            Decimal diferenca = (valorPago - valorLiquido).abs();

            return diferenca <= margem;
        }
    
        private String montarFiltro(String idClienteSap){
            return '?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\'' + idClienteSap + '\'';
        }
    
        private void cancelarAssinaturaSAP(Contract contratoFilho) {
            try {

                Decimal novaQuantidade = 0;
                Decimal novoPreco = 0;
                Decimal novoPrecoSemDesconto = 0;
        
                List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterDoContratoFilho(contratoFilho.Id);
                List<String> idsCancelados = new List<String>();

                AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contratoFilho.Id_Assinatura_SAP__c);
                AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
                subscriptionStatus.Status = 'asOnHold';
                this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
                
                AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
                List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
                List<SBQQ__Subscription__c> assinaturasCanceladas = this.mapContratoFilhoAssinaturas.get(contratoFilho.Id);

                for (SBQQ__Subscription__c subCancel : assinaturasCanceladas) {
                    idsCancelados.add(subCancel.Id);
                }

                for (SBQQ__Subscription__c sub : assinaturas) {
                    if(!idsCancelados.contains(sub.Id)){
                        novaQuantidade += sub.SBQQ__Quantity__c == 0 ? 1 : sub.SBQQ__Quantity__c;
                        novoPreco += sub.Valor_Total_Liquido_da_Assinatura__c;
                        novoPrecoSemDesconto += sub.Valor_Total_Bruto_da_Assinatura__c;
                    }
                }

                for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                    if (item.ItemNo == assinaturasCanceladas[0].SBQQ__Product__r.IdSAP__c) {

                        if(novoPreco > 0 && novoPrecoSemDesconto > 0 && novaQuantidade > 0){
                            Decimal valorRateado = (novoPreco / novaQuantidade);
                            Decimal valorRateadoSemDesc = (novoPrecoSemDesconto / novaQuantidade);
        
                            listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(novaQuantidade, valorRateado, valorRateadoSemDesc, item));
                        }else {
                            listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(1, 0.0, 0.0, item));
                        }
                        break;
                    }
                }


                subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
                this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionDados);
                
                if(novoPreco > 0 && novoPrecoSemDesconto > 0 && novaQuantidade > 0){
                    subscriptionStatus.Status = 'asApproved';
                }else{
                    subscriptionStatus.Status = 'asTerminated';
                    subscriptionStatus.U_CancMemo = 'Cancelamento a pedido';
                    subscriptionStatus.TerminateDate = String.valueOf(Date.today());
                }
                
                this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
            } catch (Exception ex) {
                System.debug('Exception Cancelamento - cancelarAssinaturaSAP - ' + ex.getStackTraceString());
                this.log.excecaoSemSalvar(ex);
            }
        }
    
        private void estornarDiarias(SBQQ__Subscription__c sub, Item_de_manutencao__c itemDeManutencao) {

            if (itemDeManutencao.DocEntry__c == null) {
                // criar credit notes com o valor liq
                CriarCartaDeCreditoSAPUseCase useCaseCarta = new CriarCartaDeCreditoSAPUseCase(itemDeManutencao, this.log, this.token);
                useCaseCarta.executar();
            }
            
            // reconcilacao no parcelao
            if (itemDeManutencao != null && String.isNotEmpty(itemDeManutencao.DocEntry__c) && itemDeManutencao.ReconNum__c == null) {

                Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = preencheMapaDeParcelinhasParaAtualizar(sub, itemDeManutencao.CiclosUtilizados__c.intValue());

                ComandoReconciliacao comando = new ComandoReconciliacao();
                comando.shortName = itemDeManutencao.Conta__r.Id_SAP_txt__c ?? itemDeManutencao.Conta__r.Id_SAP__c;
                comando.reconcileAmount = itemDeManutencao.ValorProporcional__c;
    
                comando.srcObjAbsCartaDeCredito = Integer.valueOf(itemDeManutencao.DocEntry__c);
                comando.transIdCartaDeCredito = Integer.valueOf(itemDeManutencao.TransNum__c);
                
                comando.srcObjAbsParcelaUnica = Integer.valueOf(sub.SBQQ__QuoteLine__r.DocEntry__c);
                comando.transIdParcelaUnica = Integer.valueOf(sub.SBQQ__QuoteLine__r.TransNum__c);

                ReconciliacaoSAPCallOut.ReconciliationResponse response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, mapParcelinhasParaAtualizar);
                itemDeManutencao.ReconNum__c = response?.ReconNum;
                this.itensParaAtualizar.add(itemDeManutencao);
            }
        }

        private Map<Integer,ParcelaSAPCallout.Parcelinha> preencheMapaDeParcelinhasParaAtualizar(SBQQ__Subscription__c sub, Integer cicloAtual) {
            Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
            ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = this.parcelinhaSAPCallout.obterParcelinhas(sub.SBQQ__QuoteLine__r.DocEntry__c);

            if(cicloAtual > 12){
                //TRATATIVA PARA CASOS ANTIGOS DE CONGELAMENTO, CASOS PÓS RESAP NÃO PASSAM DE 12 CICLOS.
                Integer mesesCongelamento = sub.SBQQ__Contract__r?.Meses_de_congelamento__c != null ? Integer.valueOf(sub.SBQQ__Contract__r.Meses_de_congelamento__c) : 0;
                cicloAtual = cicloAtual - mesesCongelamento;
            }

            if (parcelinhaResponse != null && !parcelinhaResponse.value.isEmpty()) {
                Integer indexParcelinha = 0;

                for (ParcelinhaSAPCallout.Parcelinha parcelinha : parcelinhaResponse.value) {
                    String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                    Date dataVencParcelinha = Date.valueOf(dataPadrao);
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    // parcela unica
                    if (parcelinhaResponse.value.size() == 1 && parcelinhaResponse.value[0].DocTotal == parcelinhaResponse.value[0].InsTotal) {
                        if (saldoParcelinha > 0) {
                            ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                            installment.InstallmentId = '1';
                            installment.Total = saldoParcelinha;

                            mapParcelinhasParaAtualizar.put(1, installment);
                        }
                    } else {
                        if (indexParcelinha >= cicloAtual) {
                            if (saldoParcelinha > 0) {
                                ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                                installment.InstallmentId = (indexParcelinha + 1).toString();
                                installment.Total = saldoParcelinha;
        
                                mapParcelinhasParaAtualizar.put(indexParcelinha + 1, installment);
                            }
                        }
                    }
    
                    indexParcelinha++;
                }
            }

            return mapParcelinhasParaAtualizar;
        }

        private void estornarDebitosPendentes() {
            
            for (Item_de_manutencao__c itemDebito : this.itensDebitosPendentes) {
                ParcelaSAPCallout.Parcela parcelaoItem = this.parcelaSAPCallout.obter(itemDebito.DocEntry__c);

                if (parcelaoItem != null) {
                    Decimal saldo = parcelaoItem.DocTotal - parcelaoItem.PaidToDate;
    
                    // lança um creditNotes para zerar o parcelão do item
                    CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
                    CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();                
    
                    requestSaldoNaoPago.CardCode = itemDebito.Conta__r.Id_SAP_txt__c ?? itemDebito.Conta__r.Id_SAP__c;
                    requestSaldoNaoPago.DocDate = String.valueOf(Date.today());
                    requestSaldoNaoPago.DocDueDate = String.valueOf(Date.today());
                    requestSaldoNaoPago.JournalMemo = 'Fechamento de parcela de débito pendente gerado por cancelamento de assinatura - ' + itemDebito.Assinatura__r.Name;
        
                    if (itemDebito.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA) { // multa nao compensatoria

                        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
                        
                        requestSaldoNaoPago.ControlAccount = formatarControlAccount(codeSAP.MultaNaoCompensatoriaControlAccount__c);
                        itemSaldoNaoPago.ItemCode = '000506';
                    } else { // taxa de prorrogação
                        requestSaldoNaoPago.ControlAccount = formatarControlAccount(itemDebito.Assinatura__r.SBQQ__Product__r.Control_Account__c.toString());
                        itemSaldoNaoPago.ItemCode = '000011';
                    }
                        
                    itemSaldoNaoPago.UnitPrice = saldo;
                    itemSaldoNaoPago.BaseType = '13';
                    itemSaldoNaoPago.BaseEntry = itemDebito.DocEntry__c;
                    itemSaldoNaoPago.BaseLine = '0';
                    itemSaldoNaoPago.FreeText = 'Fechamento de parcela referente ao débito pendente [Cancelamento de assinatura]';
                    requestSaldoNaoPago.DocumentLines.add(itemSaldoNaoPago);
        
                    CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface responseEstorno = this.creditNotesSAPCAllout.criarCreditNotes(requestSaldoNaoPago);
                    if (responseEstorno?.obterDocEntry() != null) {
                        itemDebito.ItemInativadoPorCancelamento__c = true;
                        this.listaAtualizacoesSalesforce.add(itemDebito);
                    }
                }
            }
        }

        private String formatarControlAccount(String controlAccount){

            String controlAccountFormatada;
    
            if (controlAccount != null && controlAccount.length() >= 9) {
                String parte1 = controlAccount.substring(0, 1);
                String parte2 = controlAccount.substring(1, 3);
                String parte3 = controlAccount.substring(3, 5);
                String parte4 = controlAccount.substring(5, 7);
                String parte5 = controlAccount.substring(7, 9);
                
                controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
            }
    
            return controlAccountFormatada;
        }

        private void cancelarDescontoDeArredondamentoParcelao(SBQQ__Subscription__c sub) {
            PagamentosRecebidosSAPCallout.DescontoListResponse descArredondamento = this.pagamentosRecebidosSAPCallout.obterDescontoDeArredondamento(sub.SBQQ__QuoteLine__r.DocEntry__c);
            if (descArredondamento != null && !descArredondamento.value.isEmpty() && String.isNotEmpty(descArredondamento.value[0].DocEntry)) {
                this.pagamentosRecebidosSAPCallout.cancelarPagamentoRecebido(descArredondamento.value[0].DocEntry);
            }
        }
    
        private void estornarParcelao(SBQQ__Subscription__c sub) {
            Item_de_manutencao__c imValorPago = this.mapAssinaturaItemValorPago.get(sub.Name);
            // obtem o parcelão atual para capturar o saldo devedor para estornar
            ParcelaSAPCallout.Parcela parcelaoAtual = this.parcelaSAPCallout.obter(sub.SBQQ__OriginalQuoteLine__r.DocEntry__c);

            Boolean isDesistencia7dias = this.casoCancelamento.Motivo_do_cancelamento__c == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS;
    
            if (parcelaoAtual != null) {
                Decimal saldo = parcelaoAtual.DocTotal - this.valorPago;
    
                // lança um creditNotes para zerar o parcelão atual
                CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
                CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
    
                requestSaldoNaoPago.CardCode = sub.SBQQ__Account__r.Id_SAP_txt__c ?? sub.SBQQ__Account__r.Id_SAP__c;
                requestSaldoNaoPago.ControlAccount = formatarControlAccount(String.valueOf(sub.SBQQ__Product__r.Control_Account__c));
                requestSaldoNaoPago.DocDate = String.valueOf(Date.today());
                requestSaldoNaoPago.DocDueDate = String.valueOf(Date.today());
                requestSaldoNaoPago.JournalMemo = 'Estorno do parcelão atual após desistência dentro dos 7 dias - ' + sub.Name;
    
                itemSaldoNaoPago.UnitPrice = saldo;
                itemSaldoNaoPago.BaseType = '13';
                itemSaldoNaoPago.BaseEntry = sub.SBQQ__OriginalQuoteLine__r.DocEntry__c;
                itemSaldoNaoPago.BaseLine = '0';
                itemSaldoNaoPago.FreeText = 'Estorno do parcelão atual após desistência dentro dos 7 dias.';

                if (isDesistencia7dias) {

                    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
                    ParametrosSAP__mdt usageSAP = ParametrosSAP__mdt.getInstance('Usage');

                    itemSaldoNaoPago.Usage = Integer.valueOf(usageSAP.DesistenciaUsage__c);
                    itemSaldoNaoPago.ItemCode = codeSAP.DesistenciaItemCode__c;
                    itemSaldoNaoPago.CostingCode = codeSAP.DesistenciaCostingCode__c;
                    itemSaldoNaoPago.AgreementNo = sub.SBQQ__Contract__r.ID_Assinatura_SAP__c; 
                }
                
                requestSaldoNaoPago.DocumentLines.add(itemSaldoNaoPago);
    
                this.creditNotesSAPCAllout.criarCreditNotes(requestSaldoNaoPago);
            }
    
            if (imValorPago != null) {
                // lança um creditNotes do valor Pago pelo Cliente.
                CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestSaldoPago = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
                CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoPago = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

                ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
    
                requestSaldoPago.CardCode = sub.SBQQ__Account__r.Id_SAP_txt__c ?? sub.SBQQ__Account__r.Id_SAP__c;
                requestSaldoPago.ControlAccount = formatarControlAccount(String.valueOf(sub.SBQQ__Product__r.Control_Account__c));
                requestSaldoPago.ControlAccount = codeSAP.CartaControlAccount__c;
                requestSaldoPago.DocDate = String.valueOf(Date.today());
                requestSaldoPago.DocDueDate = String.valueOf(Date.today());
                requestSaldoPago.JournalMemo = 'Valor pago pelo cliente e estornado após desistência dentro dos 7 dias - ' + sub.Name;               
    
                itemSaldoPago.UnitPrice = imValorPago.ValorTotal__c;
                itemSaldoPago.FreeText = 'Valor pago pelo cliente e estornado após Desistência dentro dos 7 dias.';
                itemSaldoPago.AgreementNo = sub.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                requestSaldoPago.DocumentLines.add(itemSaldoPago);
    
                this.creditNotesSAPCAllout.criarCreditNotes(requestSaldoPago);
            }
        }
    
        private void gerarParcelaUnicaParaMulta(SBQQ__Subscription__c sub, Item_de_manutencao__c itemMulta) {
            GerarParcelaMultaSAPUseCase.ParametrosEntrada params = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
            params.log = this.log;
            params.token = this.token;
            params.assinatura = sub;
            params.itemMulta = itemMulta;
            new GerarParcelaMultaSAPUseCase(params).iniciar();
        }
    
        private void gerarParcelaUnicaParaDiariasUtilizadas(SBQQ__Subscription__c sub) {
<<<<<<< HEAD
=======

            System.debug('[CancelarAssinaturasAsyncUseCase] > gerarParcelaUnicaParaDiariasUtilizadas > sub: ' + sub);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            GerarParcelaDiariasUtilizadasUseCase.ParametrosEntrada params = new GerarParcelaDiariasUtilizadasUseCase.ParametrosEntrada();
            params.log = this.log;
            params.token = this.token;
            params.assinatura = sub;
            params.itemDiariasUtilizadas = this.mapAssinaturaItemDiariasUtilizadas.get(sub.Name);
<<<<<<< HEAD
=======

            System.debug('[CancelarAssinaturasAsyncUseCase] > gerarParcelaUnicaParaDiariasUtilizadas > this.mapAssinaturaItemDiariasUtilizadas: ' + this.mapAssinaturaItemDiariasUtilizadas);
            System.debug('[CancelarAssinaturasAsyncUseCase] > gerarParcelaUnicaParaDiariasUtilizadas > params: ' + params);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            new GerarParcelaDiariasUtilizadasUseCase(params).iniciar();
        }
    
        private Boolean estaOcorrendoUmCancelamentoTotal() {
            return this.casoCancelamento.Cancelamento_Parcial_ou_Total__c == CasePickListsValues.TOTAL;
        }

        private Boolean assinaturaPossuiDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
            return assinatura.DiariasUtilizadas__c > 0 ;
        }

        private Boolean assinaturaPossuiDiariasNaoUtilizadas(SBQQ__Subscription__c assinatura) {
            return assinatura.DiariasNaoUtilizadas__c > 0;
        }

        private Map<Id, List<SBQQ__Subscription__c>> preencherMapaDeContratoFilhoTodasAssinaturasConta() {
            Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoTodasAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();
            this.assinaturasAtivas = this.subscriptionRepo.obterAssinaturasParaCancelamentoPor(new List<Id> { this.casoCancelamento.AccountId });
    
            for (SBQQ__Subscription__c assinatura : this.assinaturasAtivas) {
                if (mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c) == null) {
                    mapContratoFilhoTodasAssinaturas.put(assinatura.SBQQ__Contract__c, new List<SBQQ__Subscription__c> { assinatura });
                } else {
                    mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c).add(assinatura);
                }
            }
    
            return mapContratoFilhoTodasAssinaturas;
        }
    
        private void preencherMapaDeAssinaturaEContratoFilhoPorId(Set<Id> assinaturaIds) {
            List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPorId(assinaturaIds);
    
            this.assinaturaPorIdMap = new Map<Id, SBQQ__Subscription__c>();
            this.mapContratoFilhoAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();

            for (SBQQ__Subscription__c assinatura : assinaturas) {
                this.assinaturaPorIdMap.put(assinatura.Id, assinatura);

                if (this.mapContratoFilhoAssinaturas.get(assinatura.SBQQ__Contract__c) == null) {
                    this.mapContratoFilhoAssinaturas.put(assinatura.SBQQ__Contract__c, new List<SBQQ__Subscription__c> { assinatura });
                } else {
                    this.mapContratoFilhoAssinaturas.get(assinatura.SBQQ__Contract__c).add(assinatura);
                }
            }
        }

        private void obterItensDebitoPendentesOutrasAssinaturas(Set<Id> assinaturaIds) { 
            Set<Id> assinaturaIdsAnteriores = new Set<Id>();

            for (Id subId : assinaturaIds) {
                Case casoManutencaoBaseadoNaAssinaturaAtual = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(subId);

                while (casoManutencaoBaseadoNaAssinaturaAtual != null) {   
                    if (casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__r.Status__c != SubscriptionPickListsValues.ATIVO) {
                        assinaturaIdsAnteriores.add(casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c);

                        casoManutencaoBaseadoNaAssinaturaAtual = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c);
                    }
                }
            }

            this.itensDebitosPendentes.addAll(this.itemDeManutRepo.obterItensDebitosPendentesParaCancelamento(assinaturaIdsAnteriores));
        }
        
        private void cancelarContratoGuardaChuva() {
        // cancelamento do contrato deve ocorrer após criação da carta de crédito
            if (!this.mapContratosFilho.isEmpty()) {
                if (!this.clienteTemPedidoAbertoSAP) {
                    for (Contract contratoFilho : this.mapContratosFilho.values()) {
                        cancelarAssinaturaSAP(contratoFilho);
                    }

                    // limpa lista para não persistir atualização do contrato filho no SF
                    this.mapContratosFilho.clear();
                } else {
                    for (Id contratoFilhoId : this.mapContratosFilho.keySet()) {
                        this.mapContratosFilho.get(contratoFilhoId).ImpossibilidadeDeCancelamentoSAP__c = true;
                        this.listaAtualizacoesSalesforce.add(this.mapContratosFilho.get(contratoFilhoId));
                    }
                }
            }
        }
    }

    public class ComandoReconciliacao implements ReconciliacaoSAPCallOut.ComandoInterface {
        public Integer srcObjAbsCartaDeCredito {get;set;}
        public Integer srcObjAbsParcelaUnica {get;set;}
        public Integer transIdCartaDeCredito {get;set;}
        public Integer transIdParcelaUnica {get;set;}
        public Decimal reconcileAmount {get;set;}
        public String shortName {get;set;}
        
        public String getShortName() {
            return this.shortName;
        }

        public Integer getSrcObjAbsParcelaUnica() {
            return this.srcObjAbsParcelaUnica;
        }

        public Integer getSrcObjAbsCartaCredito() {
            return this.srcObjAbsCartaDeCredito;
        }

        public Integer getTransIdParcelaUnica() {
            return this.transIdParcelaUnica;
        }

        public Integer getTransIdCartaCredito() {
            return this.transIdCartaDeCredito;
        }

        public Decimal getReconcileAmount() {
            return this.reconcileAmount;
        }
    }
}
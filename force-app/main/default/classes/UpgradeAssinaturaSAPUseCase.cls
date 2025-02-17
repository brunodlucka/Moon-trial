/**
 * UseCase chamada no upgrade de assinatura (ConversaoOportunidadeTipoUpgradeUseCase) para realizar as integrações com o SAP. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF.
 * Processos realizados no SAP:
 * 1 - Criar carta de crédito 
 * 2 - Atualiza contrato guarda-chuva
 * 3 - Estorna parcelão antigo
 * 4 - Insere parcelão do produto atual se houver quantidade
 * 5 - Insere parcelão do novo produto
 * 6 - Reconcilia o crédito gerado nos parcelões criados
 * 7 - Relança os abatimentos no novo parcelão atual (se houver) 
 * Autor: Leonardo Barão
 * Data: 27/03/2024
 */
public class UpgradeAssinaturaSAPUseCase {
    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__Subscription__c assinaturaUpgrade;
    SBQQ__QuoteLine__c quoteLineAtual;
    SBQQ__QuoteLine__c quoteLineUpgrade;
    Item_de_manutencao__c itemDeManutencaoValoresPagos;
    Carta_de_Credito__c cartaDeCredito;
    List<Resgate_de_Credito__c> resgatesDeCredito;

    Log log;
    TokenSAP tokenSAP;

    AssinaturaSAPCallout assinaturaSAPCallout;
    ParcelaSAPCallout parcelaSAPCallout;
    ParcelinhaSAPCallout parcelinhaSAPCallout;
    CriarCartaDeCreditoSAPCallout creditNotesSAPCallout;
    ReconciliacaoSAPCallout reconciliacaoSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;

    ItemDeManutencaoRepository itemDeManutRepo;

    ParcelaSAPCallout.Parcela parcelaoAtual;

    ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = new ParcelinhaSAPCallout.ParcelinhaResponse();
    Map<Integer, ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer, ParcelaSAPCallout.Parcelinha>();

    Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovasProdAtual = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();
    Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovasProdNovo = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();

    Set<Integer> parcelasParaDescontarProdAtual = new Set<Integer>();
    Set<Integer> parcelasParaDescontarProdNovo = new Set<Integer>();

    Decimal ciclosPagos;
    Decimal valorPago;
    Decimal diariasReduzidas;

    List<Item_de_manutencao__c> itensDescontoRetencao = new List<Item_de_manutencao__c>();

    public UpgradeAssinaturaSAPUseCase(SBQQ__Subscription__c assinaturaAtual, 
                                        SBQQ__Subscription__c assinaturaUpgrade,
                                        SBQQ__QuoteLine__c quoteLineAtual,
                                        SBQQ__QuoteLine__c quoteLineUpgrade, 
                                        Item_de_manutencao__c itemDeManutencaoValoresPagos,
                                        Carta_de_Credito__c cartaDeCredito,
                                        List<Resgate_de_Credito__c> resgatesDeCredito,
                                        Log log) {
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaUpgrade = assinaturaUpgrade;
        this.quoteLineAtual = quoteLineAtual;
        this.quoteLineUpgrade = quoteLineUpgrade;
        this.itemDeManutencaoValoresPagos = itemDeManutencaoValoresPagos;
        this.cartaDeCredito = cartaDeCredito;
        this.resgatesDeCredito = resgatesDeCredito;
        this.log = log;
        this.tokenSAP = new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.tokenSAP);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.tokenSAP);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.tokenSAP);
        this.creditNotesSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.tokenSAP);
        this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallout(this.log, this.tokenSAP);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.tokenSAP);
        this.itemDeManutRepo = new ItemDeManutencaoRepository();

        if (temItemDeValoresPagos()) {
            this.ciclosPagos = this.itemDeManutencaoValoresPagos.CiclosTotais__c;
            this.valorPago = this.itemDeManutencaoValoresPagos.ValorTotal__c;
        } else {
            Item_de_manutencao__c imVp = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinaturaAtual.Id);
            this.ciclosPagos = imVp?.CiclosTotais__c ?? 0;
            this.valorPago = imVp?.ValorTotal__c ?? 0;
        }
    }

    public void executar() {
        try {
            criarCartaDeCredito();
            atualizarContratoGuardaChuva();
            preencherParcelinhasParaAtualizar();
            inserirParcelaoProdutoNovo();
            
            if (assinaturaAtualAindaPossuiDiariasContratadas()) {
                ajustarValorTotalParcelinhasFuturas();
                atualizarIncomingPaymentsDescontoRetencao();
            } else {
                estornarParcelaoAntigo();
            }

            reconciliarCreditoNosParceloes();
        } catch (Exception ex) {
            System.debug('Exception UpgradeAssinaturaSAPUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void criarCartaDeCredito() {
        if (this.cartaDeCredito != null) {
            CriarCartaDeCreditoSAPUseCase useCaseCarta = new CriarCartaDeCreditoSAPUseCase(this.cartaDeCredito, this.log, this.tokenSAP);
            useCaseCarta.executar();
        }
    }

    private void atualizarContratoGuardaChuva() {
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.BlanketAgreements_ItemsLines) {
            if (item.ItemNo == this.assinaturaAtual.SBQQ__Product__r.IdSAP__c) {
                Decimal PlannedQuantity = this.assinaturaAtual.SBQQ__Quantity__c == 0 ?
                                            1 : this.assinaturaAtual.SBQQ__Quantity__c;
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
            }
            if (item.ItemNo == this.quoteLineUpgrade.SBQQ__Product__r.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.quoteLineUpgrade.SBQQ__Quantity__c, 
                                                                                                this.quoteLineUpgrade.SBQQ__NetPrice__c, 
                                                                                                this.quoteLineUpgrade.SBQQ__ListPrice__c, 
                                                                                                item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void preencherParcelinhasParaAtualizar() {
        // obtem o parcelão atual para capturar o saldo devedor para estornar
        this.parcelinhaResponse = this.parcelinhaSAPCallout.obterParcelinhas(this.quoteLineAtual.DocEntry__c);

        if (this.parcelinhaResponse != null && !this.parcelinhaResponse.value.isEmpty()) {
            this.diariasReduzidas = this.assinaturaAtual.QuoteLineAnterior__r.SBQQ__Quantity__c - this.assinaturaAtual.SBQQ__Quantity__c;

            Date dataInicioParcelinhasNovoProduto;
            Integer indexParcelinha = 0;

            for (ParcelinhaSAPCallout.Parcelinha parcelinha : this.parcelinhaResponse.value) {
                String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                Date dataVencParcelinha = Date.valueOf(dataPadrao);

                if (indexParcelinha >= this.ciclosPagos) {
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    if (saldoParcelinha > 0 && dataVencParcelinha > Date.today()) {
                        ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                        installment.InstallmentId = (indexParcelinha + 1).toString();
                        installment.Total = this.assinaturaAtual.QuoteLineAnterior__r.Valor_Mensal__c - this.assinaturaAtual.SBQQ__QuoteLine__r.Valor_Mensal__c;

                        this.parcelasParaDescontarProdAtual.add(indexParcelinha + 1);
                        this.mapParcelinhasParaAtualizar.put(indexParcelinha + 1, installment);

                        // preenche a data da primeira parcelinha do produto novo, de acordo com a data possivel do produto atual
                        if (dataInicioParcelinhasNovoProduto == null) dataInicioParcelinhasNovoProduto = dataVencParcelinha;                        
                    }
                }

                indexParcelinha++;
            }

            // preenche o map de parcelinhas do produto novo
            for (Integer i = 0; i < this.quoteLineUpgrade.SBQQ__DefaultSubscriptionTerm__c; i++) {
                ParcelaSAPCallout.ParcelinhaCustom parcelinhaCustom = new ParcelaSAPCallout.ParcelinhaCustom();
                parcelinhaCustom.DueDate = dataInicioParcelinhasNovoProduto.addMonths(i);
                parcelinhaCustom.Total = this.assinaturaUpgrade.Valor_Mensal_da_Assinatura__c;

                this.mapParcelinhasNovasProdNovo.put(i + 1, parcelinhaCustom);
                this.parcelasParaDescontarProdNovo.add(i + 1);
            }            
        }
    }

    private void estornarParcelaoAntigo() {
        // obtem o parcelão atual para capturar o saldo devedor para estornar
        this.parcelaoAtual = this.parcelaSAPCallout.obter(this.assinaturaAtual.QuoteLineAnterior__r.DocEntry__c);

        if (this.parcelaoAtual != null) {
            Decimal valorParaEstorno = this.parcelaoAtual.DocTotal - this.valorPago;

            // lança um creditNotes para estornar o saldo devedor do parcelão atual
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
            CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

            request.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
            request.ControlAccount = String.valueOf(this.assinaturaAtual.SBQQ__Product__r.Control_Account__c);
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());

            item.UnitPrice = valorParaEstorno;
            item.BaseType = '13';
            item.BaseEntry = this.parcelaoAtual.DocEntry;
            item.BaseLine = '0';
            item.FreeText = 'Estorno do parcelão atual após upgrade de plano.';
            request.DocumentLines.add(item);

            this.creditNotesSAPCallout.criarCreditNotes(request);
        }
    }

    private void inserirParcelaoProdutoNovo() {
        ParcelaSAPCallout.Parcela parcelaoAtualResponse = criarNovoParcelao(this.assinaturaUpgrade, this.mapParcelinhasNovasProdNovo);
        if (parcelaoAtualResponse.criada()) {
            this.quoteLineUpgrade.DocEntry__c = parcelaoAtualResponse.DocEntry;
            this.quoteLineUpgrade.DocNum__c = parcelaoAtualResponse.DocNum;
            this.quoteLineUpgrade.TransNum__c = parcelaoAtualResponse.TransNum;
        }
    }

    private ParcelaSAPCallout.Parcela criarNovoParcelao(SBQQ__Subscription__c assinatura, Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhas) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = '1';
        parcela.DocType = 'I';
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = assinatura.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceCode = '-2';
        parcela.SequenceSerial = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(assinatura.SBQQ__Contract__r.ContractNumber, assinatura.SBQQ__Contract__r.StartDate, 
                                            assinatura.SBQQ__Contract__r.EndDate);
        parcela.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = '22';
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = '000000';
        item.Quantity = 1;
        item.Usage = '22';
        item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = '1';
        item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = '1';
        item.CostingCode = '11212200';

        if (mapParcelinhas.size() > 0) {
            parcela.NumberOfInstallments = mapParcelinhas.size();

            List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
    
            for (ParcelaSAPCallout.ParcelinhaCustom pAtual : mapParcelinhas.values()) {
                ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
                parcelinha.DueDate = pAtual.DueDate;
                parcelinha.Total = pAtual.Total;
                parcelinhas.add(parcelinha);
            }            

            item.UnitPrice = assinatura.Valor_Mensal_da_Assinatura__c * mapParcelinhas.size();
            parcela.DocumentInstallments = parcelinhas;
        } else {
            item.UnitPrice = assinatura.Valor_Total_Liquido_da_Assinatura__c;
        } 
        
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };
    
        ParcelaSAPCallout.Parcela parcelaResponse = this.parcelaSAPCallout.criarParcela(parcela);

        return parcelaResponse;
    }    

    private void ajustarValorTotalParcelinhasFuturas() {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

        Decimal totalDesconto = 0;
        for (ParcelaSAPCallout.Parcelinha parcelinha : this.mapParcelinhasParaAtualizar.values()) {
            totalDesconto += parcelinha.Total;
            
            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
            paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
            paymentInvoices.InvoiceType = 'it_Invoice';
            paymentInvoices.SumApplied = parcelinha.Total;
            paymentInvoices.InstallmentId = Integer.valueOf(parcelinha.InstallmentId);
            paymentInvoices.DistributionRule = '11212200';
            listParcelinhas.add(paymentInvoices);
        }

        if (totalDesconto > 0) {
            desconto.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
            desconto.BPLID = 1;
            desconto.DocType  = 'C';
            desconto.DocDate = String.valueOf(Datetime.now());
            desconto.DueDate = String.valueOf(Datetime.now());
            desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
            desconto.CashAccount = '441010002';
            desconto.CashSum = totalDesconto;
            desconto.JournalRemarks = String.format('Abatimento para atualização do valor mensal das parcelinhas futuras no upgrade de {0} diária(s)', new List<String> { this.diariasReduzidas.intValue().toString() });
            desconto.PaymentInvoices = listParcelinhas;
            this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
        }
    }

    private void atualizarIncomingPaymentsDescontoRetencao() {
        List<Item_de_manutencao__c> itensDescRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(this.assinaturaAtual.Id);

        if (!itensDescRetencao.isEmpty()) {
            for (Item_de_manutencao__c iDesconto : itensDescRetencao) {
                PagamentosRecebidosSAPCallout.Desconto descontoRecalculado = new PagamentosRecebidosSAPCallout.Desconto();
                List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();
                Decimal totalDesconto = 0;

                Decimal totalDescontoRestante = iDesconto.ValorTotal__c - iDesconto.ValorUtilizado__c;
                Decimal ciclosRestantes = iDesconto.CiclosRestantes__c ?? iDesconto.CiclosTotais__c;
                Decimal ciclosParaDescontar = ciclosRestantes;

                if (this.parcelasParaDescontarProdAtual.size() >= ciclosRestantes) {
                    Decimal valorDescontoRateado = (totalDescontoRestante / ciclosRestantes).setScale(6, RoundingMode.DOWN);

                    // preenchendo o desconto restante calculado nas parcelinhas futuras
                    for (Integer parcelaInicio : this.parcelasParaDescontarProdAtual) {
                        if (ciclosParaDescontar == 0) break;

                        PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                        paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                        paymentInvoices.InvoiceType = 'it_Invoice';
                        paymentInvoices.SumApplied = valorDescontoRateado;
                        paymentInvoices.InstallmentId = parcelaInicio;
                        paymentInvoices.DistributionRule = '11212200';
                        listParcelinhas.add(paymentInvoices);

                        totalDesconto += valorDescontoRateado;

                        ciclosParaDescontar--;
                    }
                } else {
                    Log__c logEntry = new Log__c();
                    logEntry.Tipo__c = LogTipo.EXCECAO;
                    logEntry.Excecao__c = String.format('O desconto {0} possui mais ciclos restantes do que a quantidade de parcelinhas em aberto', new List<String> { iDesconto.Name });
                    this.log.logs.add(logEntry);

                    continue;
                }

                System.debug('[LB] Debug >>> PaymentInvoice Recalculado >>> ' + JSON.serializePretty(listParcelinhas));
                
                PagamentosRecebidosSAPCallout.Desconto descRetencao = this.pagamentosRecebidosSAPCallout.obterPagamentoRecebido(iDesconto.DocEntry__c);
                
                if (descRetencao != null && !descRetencao.PaymentInvoices.isEmpty()) {
                    // preenchendo o desconto preservado das parcelinhas passadas
                    for (PagamentosRecebidosSAPCallout.PaymentInvoices payInvoice : descRetencao.PaymentInvoices) {
                        if (!this.parcelasParaDescontarProdAtual.contains(payInvoice.InstallmentId)) {
                            totalDesconto += payInvoice.SumApplied;

                            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                            paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                            paymentInvoices.InvoiceType = 'it_Invoice';
                            paymentInvoices.SumApplied = payInvoice.SumApplied;
                            paymentInvoices.InstallmentId = payInvoice.InstallmentId;
                            paymentInvoices.DistributionRule = '11212200';
                            listParcelinhas.add(paymentInvoices);
                        }
                    }
                } else {
                    Log__c logEntry = new Log__c();
                    logEntry.Tipo__c = LogTipo.EXCECAO;
                    logEntry.Excecao__c = String.format('O desconto {0} não foi encontrado no SAP.', new List<String> { iDesconto.Name });
                    this.log.logs.add(logEntry);

                    continue;
                }

                System.debug('[LB] Debug >>> PaymentInvoice Recalculado + Preservado >>> ' + JSON.serializePretty(listParcelinhas));

                Integer statusCodeCancel = this.pagamentosRecebidosSAPCallout.cancelarPagamentoRecebido(iDesconto.DocEntry__c);

                // se o cancelamento do desconto de retenção atual for bem-sucedido, dispara a inserção do desconto atualizado
                if (!listParcelinhas.isEmpty() && statusCodeCancel < 400) {
                    descontoRecalculado.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
                    descontoRecalculado.BPLID = 1;
                    descontoRecalculado.DocType  = 'C';
                    descontoRecalculado.DocDate = String.valueOf(Datetime.now());
                    descontoRecalculado.DueDate = String.valueOf(Datetime.now());
                    descontoRecalculado.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                    descontoRecalculado.CashAccount = '441010002';
                    descontoRecalculado.CashSum = totalDesconto;
                    descontoRecalculado.JournalRemarks = String.format('O desconto de retenção referente ao item {0} foi reaplicado após upgrade de {1} diária(s)', new List<String> {
                        iDesconto.Name,
                        this.diariasReduzidas.intValue().toString()
                    });
                    descontoRecalculado.PaymentInvoices = listParcelinhas;
                    
                    PagamentosRecebidosSAPCallout.Desconto descResp = this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(descontoRecalculado);
                    if (descResp != null) {
                        iDesconto.DocEntry__c = descResp.DocEntry;
                        iDesconto.DocNum__c = descResp.DocNum;
                        iDesconto.TransNum__c = descResp.TransNum;
                        this.itensDescontoRetencao.add(iDesconto);
                    }
                }   
            }
        }
    }

    private void reconciliarCreditoNosParceloes() {
        // verifica se a carta de credito criada tem DocEntry preenchido para reconciliação
        if (this.cartaDeCredito != null && this.resgatesDeCredito != null) {
            if (!this.resgatesDeCredito.isEmpty() && String.isNotEmpty(this.cartaDeCredito.DocEntry_SAP__c)) {
                for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                    ReconciliacaoSAPCallOut.ReconciliationResponse response = criarReconciliacao(resCredito);
                    if (String.isNotEmpty(response?.ReconNum)) 
                        resCredito.ReconNum__c = response.ReconNum;
                }
            }
        }
    }

    private ReconciliacaoSAPCallOut.ReconciliationResponse criarReconciliacao(Resgate_de_Credito__c resgateCredito) {
        String docEntryCC = this.cartaDeCredito.DocEntry_SAP__c;
        String transNumCC = this.cartaDeCredito.TransNum_SAP__c;

        String docEntryParcela;
        String transNumParcela;
        Set<Integer> parcelinhasDesc = new Set<Integer>();

        if (resgateCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL) {
            docEntryParcela = this.quoteLineAtual.DocEntry__c;
            transNumParcela = this.quoteLineAtual.TransNum__c;

            parcelinhasDesc = this.parcelasParaDescontarProdAtual;
        } else if (resgateCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO) {
            docEntryParcela = this.quoteLineUpgrade.DocEntry__c;
            transNumParcela = this.quoteLineUpgrade.TransNum__c;

            parcelinhasDesc = this.parcelasParaDescontarProdNovo;
        }
        
        ComandoReconciliacao comando = new ComandoReconciliacao();
        comando.shortName = resgateCredito.Conta__r.Id_SAP_txt__c ?? resgateCredito.Conta__r.Id_SAP__c;
        comando.reconcileAmount = resgateCredito.Valor_resgatado__c;

        comando.srcObjAbsCartaDeCredito = String.isNotEmpty(docEntryCC) ? Integer.valueOf(docEntryCC) : 0;
        comando.transIdCartaDeCredito = String.isNotEmpty(transNumCC) ? Integer.valueOf(transNumCC) : 0;
        
        comando.srcObjAbsParcelaUnica = String.isNotEmpty(docEntryParcela) ? Integer.valueOf(docEntryParcela) : 0;
        comando.transIdParcelaUnica = String.isNotEmpty(transNumParcela) ? Integer.valueOf(transNumParcela) : 0;

        return this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, parcelinhasDesc);
    }
    
    private Boolean temItemDeValoresPagos() {
        return this.itemDeManutencaoValoresPagos != null;
    }

    private Boolean assinaturaAtualAindaPossuiDiariasContratadas() {
        return this.assinaturaAtual.SBQQ__Quantity__c > 0;
    }

    private String montarComentario(String numeroContrato, Datetime startDate, Datetime endDate) {
        return String.format('Contrato filho {0}. Validade de {1} à {2}', new List<String> {
            numeroContrato,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    public List<Item_de_manutencao__c> obterItensDescontoRetencao() {
        return this.itensDescontoRetencao;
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
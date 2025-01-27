/**
 * UseCase chamada no downgrade de assinatura (AprovarCotacaoDowngradeUseCase) para realizar as criações e atualizações no SAP. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 28/03/2024
 */
public class DowngradeAssinaturaSAPUseCase {
    Log log;
    TokenSAP token;

    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__Subscription__c assinaturaDowngrade;
    SBQQ__QuoteLine__c quoteLineAtual;
    SBQQ__QuoteLine__c quoteLineDowngrade;
    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoValoresPagos;
    Carta_de_Credito__c cartaDeCredito;
    List<Resgate_de_Credito__c> resgatesDeCredito;

    AssinaturaSAPCallout assinaturaSAPCallout;
    ParcelaSAPCallout parcelaSAPCallout;
    CriarCartaDeCreditoSAPCallout creditNotesSAPCallout;
    ReconciliacaoSAPCallout reconciliacaoSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;

    ProductRepository productRepo;
    ItemDeManutencaoRepository itemDeManutRepo;

    ParcelaSAPCallout.Parcela parcelaoAtual;
    Map<String, ParcelaSAPCallout.Parcelinha> mapParcelinhasAtual = new Map<String, ParcelaSAPCallout.Parcelinha>();

    Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovasProdAtual = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();
    Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovasProdNovo = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();

    Set<Integer> parcelasParaDescontarMulta = new Set<Integer>();
    Set<Integer> parcelasParaDescontarProdAtual = new Set<Integer>();
    Set<Integer> parcelasParaDescontarProdNovo = new Set<Integer>();

    public DowngradeAssinaturaSAPUseCase(SBQQ__Subscription__c assinaturaAtual, 
                                            SBQQ__Subscription__c assinaturaDowngrade,
                                            SBQQ__QuoteLine__c quoteLineAtual,
                                            SBQQ__QuoteLine__c quoteLineDowngrade, 
                                            Item_de_manutencao__c itemDeManutencaoMulta,
                                            Item_de_manutencao__c itemDeManutencaoValoresPagos,
                                            Carta_de_Credito__c cartaDeCredito,
                                            List<Resgate_de_Credito__c> resgatesDeCredito,
                                            Log log) {
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaDowngrade = assinaturaDowngrade;
        this.quoteLineAtual = quoteLineAtual;
        this.quoteLineDowngrade = quoteLineDowngrade;
        this.itemDeManutencaoMulta = itemDeManutencaoMulta;
        this.itemDeManutencaoValoresPagos = itemDeManutencaoValoresPagos;
        this.cartaDeCredito = cartaDeCredito;
        this.resgatesDeCredito = resgatesDeCredito == null ? new List<Resgate_de_Credito__c>() : resgatesDeCredito;
        this.log = log;
        this.token =  new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
        this.creditNotesSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
        this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        this.productRepo = new ProductRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
    }

    public void executar() {
        try {
            criarCartaDeCredito();
            atualizarContratoGuardaChuva();
            estornarParcelaoAntigo();
            inserirParcelaoDeMulta();
            inserirParcelaoProdutoAtual();
            inserirParcelaoProdutoNovo();
            reconciliarCreditoNosParceloes();
            relancarDescontosDeAbatimentoParcelaoAtual();
        } catch (Exception ex) {
            System.debug('Exception DowngradeAssinaturaSAPUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void criarCartaDeCredito() {
        if (this.cartaDeCredito != null) {
            CriarCartaDeCreditoSAPUseCase useCaseCarta = new CriarCartaDeCreditoSAPUseCase(this.cartaDeCredito, this.log, this.token);
            useCaseCarta.executar();
        }
    }

    private void atualizarContratoGuardaChuva(){
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);

        Product2 produtoTaxaAdm = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
            if (item.ItemNo == this.assinaturaAtual.SBQQ__Product__r.IdSAP__c) {
                Decimal PlannedQuantity = this.assinaturaAtual.SBQQ__Quantity__c == 0 ? 1 : this.assinaturaAtual.SBQQ__Quantity__c;
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
            } else if (item.ItemNo == this.quoteLineDowngrade.SBQQ__Product__r.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.quoteLineDowngrade.SBQQ__Quantity__c, 
                                                                                                this.quoteLineDowngrade.SBQQ__NetPrice__c,
                                                                                                this.quoteLineDowngrade.SBQQ__ListPrice__c,
                                                                                                item));
            } else if (item.ItemNo == produtoTaxaAdm.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(item.PlannedQuantity, 
                                                                                               this.itemDeManutencaoMulta.ValorTotal__c, 
                                                                                               this.itemDeManutencaoMulta.ValorTotal__c, 
                                                                                               item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;

        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void estornarParcelaoAntigo() {
        // obtem o parcelão atual para capturar o saldo devedor para estornar
        this.parcelaoAtual = this.parcelaSAPCallout.obter(this.assinaturaAtual.SBQQ__QuoteLine__r.DocEntry__c);

        if (this.parcelaoAtual != null) {
            montarMapParcelinhas();
            Decimal valorParaEstorno = this.parcelaoAtual.DocTotal - this.parcelaoAtual.PaidToDate;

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
            item.FreeText = 'Estorno do parcelão atual após downgrade de plano.';
            request.DocumentLines.add(item);

            this.creditNotesSAPCallout.criarCreditNotes(request);
        }
    }

    private void montarMapParcelinhas() {
        Decimal ciclosPagos;
        if (temItemDeValoresPagos()) ciclosPagos = this.itemDeManutencaoValoresPagos.CiclosTotais__c;
        else {
            ciclosPagos = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinaturaAtual.Id)?.CiclosTotais__c ?? 0;
        }

        Date dataInicioParcelinhasNovoProduto;
        Integer indexParcelinha = 0;

        // preenche o map de parcelinhas do produto atual
        for (ParcelaSAPCallout.Parcelinha parcelinha : this.parcelaoAtual.DocumentInstallments) {
            ParcelaSAPCallout.ParcelinhaCustom parcelinhaCustom = new ParcelaSAPCallout.ParcelinhaCustom();

            if (indexParcelinha < ciclosPagos) {
                parcelinhaCustom.DueDate = Date.today();
                parcelinhaCustom.abatimentoTotal = true;
            } else {
                parcelinhaCustom.DueDate = parcelinha.DueDate;
                parcelinhaCustom.abatimentoTotal = false;

                if (parcelinha.DueDate > Date.today()) {
                    this.parcelasParaDescontarProdAtual.add(indexParcelinha + 1);

                    // preenche a data da primeira parcelinha do produto novo, de acordo com a data possivel do produto atual
                    if (dataInicioParcelinhasNovoProduto == null) dataInicioParcelinhasNovoProduto = parcelinha.DueDate;
                }
            }

            parcelinhaCustom.Total = this.assinaturaAtual.Valor_Mensal_da_Assinatura__c;
            this.mapParcelinhasNovasProdAtual.put(indexParcelinha + 1, parcelinhaCustom);

            indexParcelinha++;
        }

        // preenche o map de parcelinhas do produto novo
        for (Integer i = 0; i < this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c; i++) {
            ParcelaSAPCallout.ParcelinhaCustom parcelinhaCustom = new ParcelaSAPCallout.ParcelinhaCustom();
            parcelinhaCustom.DueDate = dataInicioParcelinhasNovoProduto.addMonths(i);
            parcelinhaCustom.Total = this.assinaturaDowngrade.Valor_Mensal_da_Assinatura__c;

            this.mapParcelinhasNovasProdNovo.put(i + 1, parcelinhaCustom);
            this.parcelasParaDescontarProdNovo.add(i + 1);
        }
    }

    private void inserirParcelaoDeMulta() {
        if (temItemDeMulta()) {
            GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosMulta = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
            parametrosMulta.log = this.log;
            parametrosMulta.token = this.token;
            parametrosMulta.itemMulta = this.itemDeManutencaoMulta;
            parametrosMulta.assinatura = this.assinaturaAtual;
            new GerarParcelaMultaSAPUseCase(parametrosMulta).iniciar();

            if (String.isNotEmpty(this.itemDeManutencaoMulta.DocEntry__c)) {
                for (Integer i = 1; i <= this.itemDeManutencaoMulta.CiclosTotais__c; i++)
                    this.parcelasParaDescontarMulta.add(i);
            }
        }
    }

    private void inserirParcelaoProdutoAtual() {
        if (assinaturaAtualAindaPossuiDiariasContratadas()) {
            ParcelaSAPCallout.Parcela parcelaoAtualResponse = criarNovoParcelao(this.assinaturaAtual, this.mapParcelinhasNovasProdAtual);
            if (parcelaoAtualResponse.criada()) {
                this.quoteLineAtual.DocEntry__c = parcelaoAtualResponse.DocEntry;
                this.quoteLineAtual.DocNum__c = parcelaoAtualResponse.DocNum;
                this.quoteLineAtual.TransNum__c = parcelaoAtualResponse.TransNum;
            }
        }
    }

    private void inserirParcelaoProdutoNovo() {
        ParcelaSAPCallout.Parcela parcelaoAtualResponse = criarNovoParcelao(this.assinaturaDowngrade, this.mapParcelinhasNovasProdNovo);
        if (parcelaoAtualResponse.criada()) {
            this.quoteLineDowngrade.DocEntry__c = parcelaoAtualResponse.DocEntry;
            this.quoteLineDowngrade.DocNum__c = parcelaoAtualResponse.DocNum;
            this.quoteLineDowngrade.TransNum__c = parcelaoAtualResponse.TransNum;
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

    private void reconciliarCreditoNosParceloes() {
        // verifica se a carta de credito criada tem DocEntry preenchido para reconciliação
        if (!this.resgatesDeCredito.isEmpty() && String.isNotEmpty(this.cartaDeCredito.DocEntry_SAP__c)) {
            for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                ReconciliacaoSAPCallOut.ReconciliationResponse response = criarReconciliacao(resCredito);
                if (String.isNotEmpty(response?.ReconNum)) 
                    resCredito.ReconNum__c = response.ReconNum;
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
            docEntryParcela = this.quoteLineDowngrade.DocEntry__c;
            transNumParcela = this.quoteLineDowngrade.TransNum__c;

            parcelinhasDesc = this.parcelasParaDescontarProdNovo;
        } else if (resgateCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) {
            docEntryParcela = this.itemDeManutencaoMulta.DocEntry__c;
            transNumParcela = this.itemDeManutencaoMulta.TransNum__c;
            
            parcelinhasDesc = this.parcelasParaDescontarMulta;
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

    private void relancarDescontosDeAbatimentoParcelaoAtual() {
        if (assinaturaAtualAindaPossuiDiariasContratadas()) {
            PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
            List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();
    
            Integer quantidadeParcelinhasAbatidas = 0;
            Decimal totalAbatimento = 0;
    
            for (Integer numParcelinha : this.mapParcelinhasNovasProdAtual.keySet()) {
                ParcelaSAPCallout.ParcelinhaCustom parcelinha = this.mapParcelinhasNovasProdAtual.get(numParcelinha);
    
                if (parcelinha.abatimentoTotal) {
                    quantidadeParcelinhasAbatidas++;  
                    totalAbatimento += parcelinha.Total;
                    
                    PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                    paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                    paymentInvoices.InvoiceType = 'it_Invoice';
                    paymentInvoices.SumApplied = parcelinha.Total;
                    paymentInvoices.InstallmentId = numParcelinha;
                    paymentInvoices.DistributionRule = '11212200';
                    listParcelinhas.add(paymentInvoices);
                } else { break; }
            }
    
            if (totalAbatimento > 0) {
                desconto.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
                desconto.BPLID = 1;
                desconto.DocType  = 'C';
                desconto.DocDate = String.valueOf(Datetime.now());
                desconto.DueDate = String.valueOf(Datetime.now());
                desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                desconto.CashAccount = '441010002';
                desconto.CashSum = totalAbatimento;
                desconto.JournalRemarks = 'Abatimento de parcelinhas já pagas no downgrade da assinatura ' + this.assinaturaAtual.Name;
                desconto.PaymentInvoices = listParcelinhas;
                this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
            }
    
            List<Item_de_manutencao__c> itensDesconto = this.itemDeManutRepo.obterDescontosDaAssinatura(this.assinaturaAtual.Id);
    
            System.debug('JSON itens de desconto e abatimentos para lançar no novo parcelão...');
            System.debug(JSON.serializePretty(itensDesconto));
            
            if (!itensDesconto.isEmpty()) {
                for (Item_de_manutencao__c iDesconto : itensDesconto) {
                    // desconsidera o abatimento mensalidade vinculado a carta de redução, esse é integrado via reconciliação de crédito.
                    if (this.cartaDeCredito?.Id != null && this.cartaDeCredito.Id == iDesconto.CartaDeCredito__c)
                        continue;
    
                    desconto = new PagamentosRecebidosSAPCallout.Desconto();
                    listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();
                    Decimal totalDesconto = iDesconto.ValorTotal__c - iDesconto.ValorUtilizado__c;
                    Decimal ciclos = iDesconto.CiclosRestantes__c ?? iDesconto.CiclosTotais__c;
                    Decimal valorDescontoRateado = 0;
    
                    if (this.mapParcelinhasNovasProdAtual.size() - quantidadeParcelinhasAbatidas >= ciclos) {
                        valorDescontoRateado = (totalDesconto / (this.mapParcelinhasNovasProdAtual.size() - quantidadeParcelinhasAbatidas)).setScale(6, RoundingMode.DOWN);
                        totalDesconto = valorDescontoRateado * (this.mapParcelinhasNovasProdAtual.size() - quantidadeParcelinhasAbatidas);
    
                        for (Integer parcelaInicio = quantidadeParcelinhasAbatidas + 1; parcelaInicio <= this.mapParcelinhasNovasProdAtual.size(); parcelaInicio++) {
                            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                            paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                            paymentInvoices.InvoiceType = 'it_Invoice';
                            paymentInvoices.SumApplied = valorDescontoRateado;
                            paymentInvoices.InstallmentId = parcelaInicio;
                            paymentInvoices.DistributionRule = '11212200';
                            listParcelinhas.add(paymentInvoices);
                        }
                    } else {
                        Log__c logEntry = new Log__c();
                        logEntry.Tipo__c = LogTipo.EXCECAO;
                        logEntry.Excecao__c = String.format('O desconto {0} possui mais ciclos restantes do que a quantidade de parcelinhas em aberto', new List<String> { iDesconto.Name });
                        this.log.logs.add(logEntry);
                    }
    
                    if (valorDescontoRateado > 0) {
                        desconto.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
                        desconto.BPLID = 1;
                        desconto.DocType  = 'C';
                        desconto.DocDate = String.valueOf(Datetime.now());
                        desconto.DueDate = String.valueOf(Datetime.now());
                        desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                        desconto.CashAccount = '441010002';
                        desconto.CashSum = totalDesconto;
                        String tipoItem = iDesconto.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE ? 'abatimento mensal' : 'desconto de retenção'; 
                        desconto.JournalRemarks = montarComentarioDesconto(iDesconto.Name, tipoItem, this.assinaturaAtual.Name);
                        desconto.PaymentInvoices = listParcelinhas;
                        this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
                    }
                }
            }
        }
    }

    private String montarComentarioDesconto(String nomeItem, String tipoItem, String nomeAssinatura) {
        return String.format('O {0} referente ao item {1} foi aplicado nas mensalidades futuras via downgrade da assinatura {2}', new List<String> {
            tipoItem,
            nomeItem,
            nomeAssinatura
        });
    }

    private String montarComentario(String numeroContrato, Datetime startDate, Datetime endDate) {
        return String.format('Contrato filho {0}. Validade de {1} à {2}', new List<String> {
            numeroContrato,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    private Boolean temItemDeMulta() {
        return this.itemDeManutencaoMulta != null;
    }

    private Boolean temItemDeValoresPagos() {
        return this.itemDeManutencaoValoresPagos != null;
    }

    private Boolean assinaturaAtualAindaPossuiDiariasContratadas() {
        return this.assinaturaAtual.SBQQ__Quantity__c > 0;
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
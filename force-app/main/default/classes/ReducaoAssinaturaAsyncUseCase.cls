/**
 * UseCase utilizada para realizar as integrações na Vindi e SAP de forma assincrona quando o processo de redução de diárias for executado.
 * Autor: Leonardo Barão
 * Data: 19/12/2024
 */
public class ReducaoAssinaturaAsyncUseCase {
    public Map<Id, SBQQ__Quote__c> oldRecordMap;
    public List<SBQQ__Quote__c> newRecordList;

    public ReducaoAssinaturaAsyncUseCase(Map<Id, SBQQ__Quote__c> oldRecordMap, List<SBQQ__Quote__c> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (SBQQ__Quote__c quote : this.newRecordList) {
            if (precisaAprovarCotacaoDeReducao(quote)) {
                publicarEventoAprovarCotacao(quote.Id);
                continue;
            }

            if (aprovouCotacaoDeReducao(quote)) {
                executarAsync(quote.Id);
            }
        }
    }

    private Boolean aprovouCotacaoDeReducao(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.APROVADA && 
                quote.SBQQ__Type__c == QuotePickListsValues.REDUCAO &&
                this.oldRecordMap.get(quote.Id).SBQQ__Status__c == QuotePickListsValues.DRAFT;               
    }

    private Boolean precisaAprovarCotacaoDeReducao(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.DRAFT &&
                quote.SBQQ__Type__c == QuotePickListsValues.REDUCAO &&
                quote.SBQQ__NetAmount__c > 0 && !quote.SBQQ__Uncalculated__c;
    }

    private void publicarEventoAprovarCotacao(Id cotacaoId) {
        Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
        event.Cotacao_ID__c = cotacaoId;
        EventBus.publish(event);
    }

    @future(callout=true) 
    public static void executarAsync(Id quoteId) {
        new ReducaoAssinaturaAsync(quoteId).executar();
    }

    public class ReducaoAssinaturaAsync {
<<<<<<< HEAD
=======
        
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        Account conta;
        SBQQ__Subscription__c assinatura;
        SBQQ__QuoteLine__c quoteLineAtual;
        SBQQ__QuoteLine__c quoteLineNova;

        List<Item_de_manutencao__c> itensDescontoRetencao;

        List<Item_de_manutencao__c> itensDeManutencao;
        Item_de_manutencao__c itemDeManutencaoMulta;
        Item_de_manutencao__c itemDeManutencaoValoresPagos;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;
        Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;
        
        Carta_de_Credito__c cartaDeCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito;

        ItemDeManutencaoRepository itemDeManutRepo;
        SubscriptionRepository subRepo;
        QuoteLineRepository quoteLineRepo;
        ResgateDeCreditoRepository resgateDeCredRepo;
        ProductRepository productRepo;
        CartaDeCreditoRepository cartaDeCreditoRepo;
        AccountRepository accRepo;

        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
        AssinaturaSAPCallout assinaturaSAPCallout;
        ParcelaSAPCallout parcelaSAPCallout;
        CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout;
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSAPCallOut;
        ParcelinhaSAPCallout parcelinhaSAPCallout;

        Log log;
        TokenSAP token; 

        Integer ciclosRestantes;
        Decimal diariasReduzidas = 0;

<<<<<<< HEAD
        Decimal ciclosPagos;
        Decimal valorPago;
=======
        Decimal ciclosUtilizados;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = new ParcelinhaSAPCallout.ParcelinhaResponse();
        Map<Integer, ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer, ParcelaSAPCallout.Parcelinha>();

        Map<Integer, ParcelaSAPCallout.Parcelinha> parcelasMultaParaDescontar = new Map<Integer, ParcelaSAPCallout.Parcelinha>();
        Map<Integer, ParcelaSAPCallout.Parcelinha> parcelasParaDescontar = new Map<Integer, ParcelaSAPCallout.Parcelinha>();

        ParcelaSAPCallout.Parcelinha parcelaUnica;

        public ReducaoAssinaturaAsync(Id quoteId) {
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.subRepo = new SubscriptionRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.resgateDeCredRepo = new ResgateDeCreditoRepository();
            this.productRepo = new ProductRepository();
            this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
            this.accRepo = new AccountRepository();

            this.assinatura = this.subRepo.obterPorCotacao(quoteId);
            this.conta = this.accRepo.obterPorId(this.assinatura.SBQQ__Account__c);

            System.debug('[LB] sub retornada: ' + JSON.serializePretty(this.assinatura));
            
            this.quoteLineNova = this.assinatura.SBQQ__QuoteLine__r;
            this.quoteLineAtual = this.assinatura.QuoteLineAnterior__r;

            this.ciclosRestantes = this.quoteLineNova.SBQQ__DefaultSubscriptionTerm__c.intValue();

            // preenche os itens de manutenção vinculados ao caso de downgrade
            List<Item_de_manutencao__c> itensManut = this.itemDeManutRepo.obterItensDeManutencaoPorCaso(this.quoteLineNova.SBQQ__Quote__r.CasoManutencao__c);
            for (Item_de_manutencao__c item : itensManut) {
                if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA) 
                    this.itemDeManutencaoMulta = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS) 
                    this.itemDeManutencaoValoresPagos = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA) 
                    this.itemDeManutencaoAbatimentoMulta = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE)
                    this.itemDeManutencaoAbatimentoMensalidade = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS)
                    this.itemDeManutencaoDiariasReduzidas = item;
            }

            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);
            this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
            this.creditNotesSAPCAllout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
            this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
            this.reconciliacaoSAPCallOut = new ReconciliacaoSAPCallOut(this.log, this.token);
            this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);

            this.itensDescontoRetencao = new List<Item_de_manutencao__c>();
            this.itensDeManutencao = new List<Item_de_manutencao__c>();
            this.resgatesDeCredito = new List<Resgate_de_Credito__c>();

<<<<<<< HEAD
            if (temItemDeValoresPagos()) {
                this.ciclosPagos = this.itemDeManutencaoValoresPagos.CiclosTotais__c;
                this.valorPago = this.itemDeManutencaoValoresPagos.ValorTotal__c;

=======
            this.ciclosUtilizados = this.itemDeManutencaoDiariasReduzidas.CiclosUtilizados__c;

            if (temItemDeValoresPagos()) {
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                // preenche carta de credito e resgates de credito
                if (this.itemDeManutencaoValoresPagos?.CartaDeCredito__c != null) {
                    this.cartaDeCredito = this.cartaDeCreditoRepo.obterPorId(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
                    this.resgatesDeCredito = this.resgateDeCredRepo.obterResgatesDeCreditoParaReconciliacao(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
                }                   
<<<<<<< HEAD
            } else {
                Item_de_manutencao__c imVp = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinatura.Id);
                this.ciclosPagos = imVp?.CiclosTotais__c ?? 0;
                this.valorPago = imVp?.ValorTotal__c ?? 0;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            }
        }

        public void executar() {
            try {
                this.diariasReduzidas = this.itemDeManutencaoDiariasReduzidas.Quantidade__c;

                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            } catch (Exception ex) {
                System.debug('Exception ReducaoAssinaturaAsync >>>>>>');
                System.debug(ex.getMessage());
                System.debug(ex.getStackTraceString());
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.assinatura?.SBQQ__Account__c);
                this.log.salvar();
            }
        }

        private void realizarOperacoesVindi() {
            atualizarQtdProductItem();
            inserirProdutoMultaNaAssinatura();

            if (temItemDeValoresPagos()) {
                new AplicarDescontoAssinaturaVindiUseCase(
                    this.assinatura, 
                    this.log, 
                    this.itemDeManutencaoMulta, 
                    this.itemDeManutencaoAbatimentoMensalidade, 
                    this.itemDeManutencaoAbatimentoMulta
                ).executar();
            }
        }

        private void atualizarQtdProductItem() {
            ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
            productItem.id = this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
            productItem.status = 'active';
            productItem.quantity = this.assinatura.SBQQ__Quantity__c.intValue();
            this.produtoAssinaturaVindiCallout.atualizarQuantidadeProduto(productItem);
        } 

        private void inserirProdutoMultaNaAssinatura() {
            if (temItemDeMulta()) {
                Product2 produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);

                ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
                productItem.product_id = Integer.valueOf(produtoMulta.IdVindi__c);
                productItem.subscription_id = Integer.valueOf(this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);
                productItem.cycles = this.itemDeManutencaoMulta.CiclosTotais__c.intValue();
                productItem.quantity = 1;
                productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
                productItem.pricing_schema.price = this.itemDeManutencaoMulta.Valor__c;
                productItem.pricing_schema.schema_type = 'per_unit';
    
                ProdutoAssinaturaVindiCallout.ProductItemResponse productItemResponse = this.produtoAssinaturaVindiCallout.adicionarProdutoNaAssinatura(productItem);
                this.itemDeManutencaoMulta.IdVindi__c = productItemResponse?.product_item?.id;
            }
        }

        private void realizarOperacoesSAP() {
            criarCreditos();
            atualizarContratoGuardaChuva();
            inserirParcelaoDeMulta();
            atualizarIncomingPaymentsDescontoRetencao();
            preencherParcelinhasParaAtualizar();
            realizarEstornoDasDiariasReduzidas();
            preencherParcelinhasParaAtualizar();
            reconciliarCreditoGerado();            
        }

        private void criarCreditos() {
            CriarCartaDeCreditoSAPUseCase useCaseDS;

            if (this.cartaDeCredito != null) {
                useCaseDS = new CriarCartaDeCreditoSAPUseCase(this.cartaDeCredito, this.log, this.token);
                useCaseDS.executar();
            }

            useCaseDS = new CriarCartaDeCreditoSAPUseCase(this.itemDeManutencaoDiariasReduzidas, this.log, this.token);
            useCaseDS.executar();
        }

        private void atualizarContratoGuardaChuva() {

            Decimal novaQuantidade = 0;
            Decimal novoPreco = 0;
            Decimal novoPrecoSemDesconto = 0;

            List<SBQQ__Subscription__c> assinaturas = this.subRepo.obterDoContratoFilho(this.assinatura.SBQQ__Contract__c);

            for (SBQQ__Subscription__c sub : assinaturas) {
                novaQuantidade += sub.SBQQ__Quantity__c == 0 ? 1 : sub.SBQQ__Quantity__c;
                novoPreco += sub.Valor_Total_Liquido_da_Assinatura__c;
                novoPrecoSemDesconto += sub.Valor_Total_Bruto_da_Assinatura__c;
            }


            String idContratoGuardaChuva = this.assinatura.SBQQ__Contract__r.Id_Assinatura_SAP__c;
            AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(idContratoGuardaChuva);
            AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
            subscriptionStatus.Status = 'asOnHold';
            this.assinaturaSAPCallout.atualizar(idContratoGuardaChuva, subscriptionStatus);

            AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
            List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();

            for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                if (item.ItemNo == this.assinatura.SBQQ__Product__r.IdSAP__c) {

                    Decimal valorRateado = (novoPreco / novaQuantidade);
                    Decimal valorRateadoSemDesc = (novoPrecoSemDesconto / novaQuantidade);

                    listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(novaQuantidade, valorRateado, valorRateadoSemDesc, item));

                } else if (this.itemDeManutencaoMulta != null && item.ItemNo == this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO).IdSAP__c) {
                    listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(1, this.itemDeManutencaoMulta.ValorTotal__c, this.itemDeManutencaoMulta.ValorTotal__c, item));
                }
            }

            subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
            this.assinaturaSAPCallout.atualizar(idContratoGuardaChuva, subscriptionDados);

            subscriptionStatus.Status = 'asApproved';
            this.assinaturaSAPCallout.atualizar(idContratoGuardaChuva, subscriptionStatus);
        }

        private void inserirParcelaoDeMulta() {
            if (temItemDeMulta()) {
                GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosMulta = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
                parametrosMulta.log = this.log;
                parametrosMulta.token = this.token;
                parametrosMulta.itemMulta = this.itemDeManutencaoMulta;
                parametrosMulta.assinatura = this.assinatura;
                new GerarParcelaMultaSAPUseCase(parametrosMulta).iniciar();

                if (temAbatimentoEmMulta() && String.isNotEmpty(this.itemDeManutencaoMulta.DocEntry__c)) {
                    for (Integer i = 1; i <= this.itemDeManutencaoAbatimentoMulta.CiclosTotais__c; i++)
                        this.parcelasMultaParaDescontar.put(i, null);
                }
            }
        }

        private void preencherParcelinhasParaAtualizar() {
            this.parcelaUnica = null;
            this.parcelasParaDescontar.clear();
            this.mapParcelinhasParaAtualizar.clear();

            // obtem o parcelão atual para capturar o saldo devedor para estornar
            this.parcelinhaResponse = this.parcelinhaSAPCallout.obterParcelinhas(this.quoteLineAtual.DocEntry__c);

            if (this.parcelinhaResponse != null && !this.parcelinhaResponse.value.isEmpty()) {
                Integer indexParcelinha = 0;

                for (ParcelinhaSAPCallout.Parcelinha parcelinha : this.parcelinhaResponse.value) {
                    String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                    Date dataVencParcelinha = Date.valueOf(dataPadrao);
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    // parcela unica
                    if (this.parcelinhaResponse.value.size() == 1 && this.parcelinhaResponse.value[0].DocTotal == this.parcelinhaResponse.value[0].InsTotal) {
                        //if (saldoParcelinha > 0 && dataVencParcelinha > Date.today()) {
                        if (saldoParcelinha > 0) {
                            ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                            installment.InstallmentId = (indexParcelinha + 1).toString();
                            installment.Total = saldoParcelinha;

                            this.parcelaUnica = installment;
                        }
                    } else {
<<<<<<< HEAD
                        if (indexParcelinha >= this.ciclosPagos) {
=======
                        if (indexParcelinha >= this.ciclosUtilizados) {
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                            //if (saldoParcelinha > 0 && dataVencParcelinha > Date.today()) {
                            if (saldoParcelinha > 0) {
                                ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                                installment.InstallmentId = (indexParcelinha + 1).toString();
                                installment.Total = saldoParcelinha;
        
                                this.parcelasParaDescontar.put(indexParcelinha + 1, installment);
                                this.mapParcelinhasParaAtualizar.put(indexParcelinha + 1, installment);
                            }
                        }
                    }

                    indexParcelinha++;
                }
            }
        }

        private void atualizarIncomingPaymentsDescontoRetencao() {
            List<Item_de_manutencao__c> itensDescRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(this.assinatura.Id);

            if (!itensDescRetencao.isEmpty()) {
                preencherParcelinhasParaAtualizar();
                
                for (Item_de_manutencao__c iDesconto : itensDescRetencao) {
                    PagamentosRecebidosSAPCallout.Desconto descontoRecalculado = new PagamentosRecebidosSAPCallout.Desconto();
                    List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();
                    Decimal totalDesconto = 0;

                    Decimal totalDescontoRestante = iDesconto.ValorTotal__c - iDesconto.ValorUtilizado__c;
                    Decimal ciclosRestantes = iDesconto.CiclosRestantes__c ?? iDesconto.CiclosTotais__c;
                    Decimal ciclosParaDescontar = ciclosRestantes;

                    if (this.parcelaUnica != null) {
                        PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                        paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                        paymentInvoices.InvoiceType = 'it_Invoice';
                        paymentInvoices.SumApplied = totalDescontoRestante;
                        paymentInvoices.InstallmentId = 1;
                        paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                        listParcelinhas.add(paymentInvoices);

                        totalDesconto += totalDescontoRestante;
                    } else {
                        if (this.parcelasParaDescontar.size() >= ciclosRestantes) {
                            Decimal valorDescontoRateado = (totalDescontoRestante / ciclosRestantes).setScale(6, RoundingMode.DOWN);
        
                            // preenchendo o desconto restante calculado nas parcelinhas futuras
                            for (Integer parcelaInicio : this.parcelasParaDescontar.keySet()) {
                                if (ciclosParaDescontar == 0) break;
    
                                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                                paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                                paymentInvoices.InvoiceType = 'it_Invoice';
                                paymentInvoices.SumApplied = valorDescontoRateado;
                                paymentInvoices.InstallmentId = parcelaInicio;
                                paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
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
                    }

                    System.debug('[LB] Debug >>> PaymentInvoice Recalculado >>> ' + JSON.serializePretty(listParcelinhas));
                    
                    PagamentosRecebidosSAPCallout.Desconto descRetencao = this.pagamentosRecebidosSAPCallout.obterPagamentoRecebido(iDesconto.DocEntry__c);
                    
                    if (descRetencao != null && !descRetencao.PaymentInvoices.isEmpty()) {
                        // preenchendo o desconto preservado das parcelinhas passadas
                        for (PagamentosRecebidosSAPCallout.PaymentInvoices payInvoice : descRetencao.PaymentInvoices) {
                            if (!this.parcelasParaDescontar.containsKey(payInvoice.InstallmentId) || this.parcelaUnica != null) {
                                totalDesconto += payInvoice.SumApplied;

                                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                                paymentInvoices.DocEntry = this.quoteLineAtual.DocEntry__c;
                                paymentInvoices.InvoiceType = 'it_Invoice';
                                paymentInvoices.SumApplied = payInvoice.SumApplied;
                                paymentInvoices.InstallmentId = payInvoice.InstallmentId;
                                paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                                listParcelinhas.add(paymentInvoices);
                            }
                        }
                    } else {
                        Log__c logEntry = new Log__c();
                        logEntry.Tipo__c = LogTipo.EXCECAO;
                        logEntry.Excecao__c = String.format('O desconto não foi encontrado no SAP.', new List<String> { iDesconto.Name });
                        this.log.logs.add(logEntry);

                        continue;
                    }

                    System.debug('[LB] Debug >>> PaymentInvoice Recalculado + Preservado >>> ' + JSON.serializePretty(listParcelinhas));

                    Integer statusCodeCancel = this.pagamentosRecebidosSAPCallout.cancelarPagamentoRecebido(iDesconto.DocEntry__c);

                    // se o cancelamento do desconto de retenção atual for bem-sucedido, dispara a inserção do desconto atualizado
                    if (!listParcelinhas.isEmpty() && statusCodeCancel < 400) {
                        descontoRecalculado.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
                        descontoRecalculado.BPLID = 1;
                        descontoRecalculado.DocType  = 'C';
                        descontoRecalculado.DocDate = String.valueOf(Datetime.now());
                        descontoRecalculado.DueDate = String.valueOf(Datetime.now());
                        descontoRecalculado.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                        descontoRecalculado.CashAccount = codeSAP.DescontoCashAccount__c;
                        descontoRecalculado.CashSum = totalDesconto;
                        descontoRecalculado.JournalRemarks = String.format('Desconto de retenção referente ao item {0} reaplicado após redução de {1} diária(s) - {2}', new List<String> {
                            iDesconto.Name,
                            this.diariasReduzidas.intValue().toString(),
                            this.assinatura.Name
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

        private void realizarEstornoDasDiariasReduzidas() {
            if (this.itemDeManutencaoDiariasReduzidas != null && String.isNotEmpty(this.itemDeManutencaoDiariasReduzidas.DocEntry__c)) {
                ComandoReconciliacao comando = new ComandoReconciliacao();
                comando.shortName = this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP__c;
                comando.reconcileAmount = this.itemDeManutencaoDiariasReduzidas.ValorProporcional__c;
    
                comando.srcObjAbsCartaDeCredito = Integer.valueOf(this.itemDeManutencaoDiariasReduzidas.DocEntry__c);
                comando.transIdCartaDeCredito = Integer.valueOf(this.itemDeManutencaoDiariasReduzidas.TransNum__c);
                
                comando.srcObjAbsParcelaUnica = String.isNotEmpty(this.quoteLineNova.DocEntry__c) ? Integer.valueOf(this.quoteLineNova.DocEntry__c) : 0;
                comando.transIdParcelaUnica = String.isNotEmpty(this.quoteLineNova.TransNum__c) ? Integer.valueOf(this.quoteLineNova.TransNum__c) : 0;
    
                ReconciliacaoSAPCallOut.ReconciliationResponse response;
                
                if (this.parcelaUnica != null) {
                    Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelaUnica = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
                    mapParcelaUnica.put(1, this.parcelaUnica);
                    response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, mapParcelaUnica);
                } else
                    response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, this.mapParcelinhasParaAtualizar);
                
                if (String.isNotEmpty(response?.ReconNum)) 
                    this.itemDeManutencaoDiariasReduzidas.ReconNum__c = response.ReconNum;
            }
        }

        private void reconciliarCreditoGerado() {
            if (!this.resgatesDeCredito.isEmpty() && String.isNotEmpty(this.cartaDeCredito?.DocEntry_SAP__c)) {
                for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                    String docEntryParcela;
                    String transNumParcela;
                    Map<Integer, ParcelaSAPCallout.Parcelinha> parcelinhasDesc = new Map<Integer, ParcelaSAPCallout.Parcelinha>();
        
                    if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE) {
                        docEntryParcela = this.quoteLineNova.DocEntry__c;
                        transNumParcela = this.quoteLineNova.TransNum__c;
        
                        if (this.parcelaUnica != null)
                            parcelinhasDesc.put(1, this.parcelaUnica);
                        else 
                            parcelinhasDesc = this.parcelasParaDescontar;
                    } else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) {
                        docEntryParcela = this.itemDeManutencaoMulta.DocEntry__c;
                        transNumParcela = this.itemDeManutencaoMulta.TransNum__c;
                        
                        parcelinhasDesc = this.parcelasMultaParaDescontar;
                    }

                    if (!parcelinhasDesc.isEmpty()) {
                        ReconciliacaoSAPCallOut.ReconciliationResponse response = criarReconciliacao(resCredito, parcelinhasDesc, docEntryParcela, transNumParcela);
                        if (String.isNotEmpty(response?.ReconNum)) 
                            resCredito.ReconNum__c = response.ReconNum;
                    }
                }
            }
        }

        private ReconciliacaoSAPCallOut.ReconciliationResponse criarReconciliacao(Resgate_de_Credito__c resgateCredito, Map<Integer, ParcelaSAPCallout.Parcelinha> parcelinhasDesc, String docEntryParcela, String transNumParcela) {
            String docEntryCC = this.cartaDeCredito.DocEntry_SAP__c;
            String transNumCC = this.cartaDeCredito.TransNum_SAP__c;
            
            ComandoReconciliacao comando = new ComandoReconciliacao();
            comando.shortName = resgateCredito.Conta__r.Id_SAP_txt__c ?? resgateCredito.Conta__r.Id_SAP__c;
            comando.reconcileAmount = resgateCredito.Valor_resgatado__c;

            comando.srcObjAbsCartaDeCredito = String.isNotEmpty(docEntryCC) ? Integer.valueOf(docEntryCC) : 0;
            comando.transIdCartaDeCredito = String.isNotEmpty(transNumCC) ? Integer.valueOf(transNumCC) : 0;
            
            comando.srcObjAbsParcelaUnica = String.isNotEmpty(docEntryParcela) ? Integer.valueOf(docEntryParcela) : 0;
            comando.transIdParcelaUnica = String.isNotEmpty(transNumParcela) ? Integer.valueOf(transNumParcela) : 0;

            ReconciliacaoSAPCallOut.ReconciliationResponse response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, parcelinhasDesc);
            return response;
        }

        private void realizarOperacoesSalesforce() {
            // atualiza a carta de crédito vinculada com os IDs do SAP
            if (this.cartaDeCredito != null) this.cartaDeCreditoRepo.atualizar(this.cartaDeCredito);

            // atualiza os itens de manutenção com seus respectivos IDs da Vindi e SAP
            if (this.itemDeManutencaoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoMulta);
            if (this.itemDeManutencaoAbatimentoMensalidade != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalidade);
            if (this.itemDeManutencaoAbatimentoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMulta);
            if (this.itemDeManutencaoDiariasReduzidas != null) this.itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);
            if (!this.itensDeManutencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDeManutencao);
            if (!this.itensDescontoRetencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDescontoRetencao);

            // relaciona os resgates de crédito reconciliados com o parcelão da assinatura ou parcelão da multa
            for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE) resCredito.QuoteLine__c = this.quoteLineNova.Id;
                else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) resCredito.ItemDeManutencao__c = this.itemDeManutencaoMulta.Id;
            }
            if (!this.resgatesDeCredito.isEmpty()) this.resgateDeCredRepo.atualizar(this.resgatesDeCredito);
        }

        private Boolean temItemDeMulta() {
            return this.itemDeManutencaoMulta != null;
        }

        private Boolean temAbatimentoEmMulta() {
            return this.itemDeManutencaoAbatimentoMulta != null;
        }

        private Boolean temItemDeValoresPagos() {
            return this.itemDeManutencaoValoresPagos != null;
        }

        private Boolean temCartaDeCreditoVinculada() {
            return this.itemDeManutencaoValoresPagos?.CartaDeCredito__c != null;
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
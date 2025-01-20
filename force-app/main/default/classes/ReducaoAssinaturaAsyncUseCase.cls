/**
 * UseCase utilizada para realizar as integrações na Vindi e SAP de forma assincrona quando o processo de redução de diárias for executado.
 * Autor: Leonardo Barão
 * Data: 19/12/2024
 */
public class ReducaoAssinaturaAsyncUseCase {
    @future(callout=true) 
    public static void executarAsync(Id assinaturaId, Id itemDeManutencaoMultaId, Id itemDeManutencaoValoresPagosId, 
                                        Id itemDeManutencaoAbatimentoMensalidadeId, Id itemDeManutencaoAbatimentoMultaId, 
                                        Id quoteLineAtualId, Integer ciclosRestantes) {
        new ReducaoAssinaturaAsync(assinaturaId, itemDeManutencaoMultaId, itemDeManutencaoValoresPagosId, itemDeManutencaoAbatimentoMensalidadeId, itemDeManutencaoAbatimentoMultaId, quoteLineAtualId, ciclosRestantes).executar();
    }

    public class ReducaoAssinaturaAsync {
        SBQQ__Subscription__c assinatura;

        List<Item_de_manutencao__c> itensDeManutencao;
        List<Resgate_de_Credito__c> resgatesDeCredito;

        Item_de_manutencao__c itemDeManutencaoMulta;
        Item_de_manutencao__c itemDeManutencaoValoresPagos;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;
        
        SBQQ__QuoteLine__c quoteLineAtual;
        SBQQ__QuoteLine__c quoteLineNova;

        Carta_de_Credito__c cartaDeCredito;

        ItemDeManutencaoRepository itemDeManutRepo;
        SubscriptionRepository subRepo;
        QuoteLineRepository quoteLineRepo;
        ResgateDeCreditoRepository resgateDeCredRepo;
        ProductRepository productRepo;
        CartaDeCreditoRepository cartaDeCreditoRepo;

        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
        AssinaturaSAPCallout assinaturaSAPCallout;
        ParcelaSAPCallout parcelaSAPCallout;
        CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout;
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSAPCallOut;

        Log log;
        TokenSAP token; 

        Integer ciclosRestantes;

        ParcelaSAPCallout.Parcela parcelaoAtual;
        Map<String, ParcelaSAPCallout.Parcelinha> mapParcelinhasAtual = new Map<String, ParcelaSAPCallout.Parcelinha>();

        Set<Integer> parcelasMultaParaDescontar = new Set<Integer>();
        Set<Integer> parcelasParaDescontar = new Set<Integer>();

        public ReducaoAssinaturaAsync(Id assinaturaId, Id itemDeManutencaoMultaId, Id itemDeManutencaoValoresPagosId, Id itemDeManutencaoAbatimentoMensalidadeId, Id itemDeManutencaoAbatimentoMultaId, Id quoteLineAtualId, Integer ciclosRestantes) {
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.subRepo = new SubscriptionRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.resgateDeCredRepo = new ResgateDeCreditoRepository();
            this.productRepo = new ProductRepository();
            this.cartaDeCreditoRepo = new CartaDeCreditoRepository();

            this.ciclosRestantes = ciclosRestantes;
            this.assinatura = this.subRepo.obterPorId(assinaturaId);
            this.quoteLineAtual = this.quoteLineRepo.obterPorId(quoteLineAtualId);

            if (itemDeManutencaoMultaId != null)
                this.itemDeManutencaoMulta = this.itemDeManutRepo.obterPorId(itemDeManutencaoMultaId);
            if (itemDeManutencaoValoresPagosId != null)
                this.itemDeManutencaoValoresPagos = this.itemDeManutRepo.obterPorId(itemDeManutencaoValoresPagosId);
            if (itemDeManutencaoAbatimentoMensalidadeId != null)
                this.itemDeManutencaoAbatimentoMensalidade = this.itemDeManutRepo.obterPorId(itemDeManutencaoAbatimentoMensalidadeId);
            if (itemDeManutencaoAbatimentoMultaId != null) 
                this.itemDeManutencaoAbatimentoMulta = this.itemDeManutRepo.obterPorId(itemDeManutencaoAbatimentoMultaId);

            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);
            this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
            this.creditNotesSAPCAllout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
            this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
            this.reconciliacaoSAPCallOut = new ReconciliacaoSAPCallOut(this.log, this.token);

            this.itensDeManutencao = new List<Item_de_manutencao__c>();
            this.resgatesDeCredito = new List<Resgate_de_Credito__c>();
        }

        public void executar() {
            try {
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
            criarCartaDeCredito();
            atualizarContratoGuardaChuva();
            inserirParcelaoDeMulta();
            estornarParcelaoAntigo();
            criarNovoParcelao();
        }

        private void criarCartaDeCredito() {
            if (temCartaDeCreditoVinculada()) {
                CriarCartaDeCreditoSAPUseCase useCaseCarta = new CriarCartaDeCreditoSAPUseCase(this.itemDeManutencaoValoresPagos.CartaDeCredito__c, this.log, this.token);
                useCaseCarta.executar();

                this.cartaDeCredito = useCaseCarta.obterCartaDeCreditoAtualizada();
            }
        }

        private void atualizarContratoGuardaChuva() {
            String idContratoGuardaChuva = this.assinatura.SBQQ__Contract__r.Id_Assinatura_SAP__c;
            AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(idContratoGuardaChuva);
            AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
            subscriptionStatus.Status = 'asOnHold';
            this.assinaturaSAPCallout.atualizar(idContratoGuardaChuva, subscriptionStatus);

            AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
            List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
            for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                if (item.ItemNo == this.assinatura.SBQQ__Product__r.IdSAP__c) {
                    listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(assinatura.SBQQ__Quantity__c, item.UnitPrice, item.U_PriceBefDi, item));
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
                        this.parcelasMultaParaDescontar.add(i);
                }
            }
        }

        private void estornarParcelaoAntigo() {
            // obtem o parcelão atual para capturar o saldo devedor para estornar
            this.parcelaoAtual = this.parcelaSAPCallout.obter(this.quoteLineAtual.DocEntry__c);

            if (this.parcelaoAtual != null) {
                montarMapParcelinhasAtual();
                Decimal valorParaEstorno = this.parcelaoAtual.DocTotal;

                // lança um creditNotes para estornar o saldo devedor do parcelão atual
                CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
                CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

                request.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
                request.ControlAccount = String.valueOf(this.assinatura.SBQQ__Product__r.Control_Account__c);
                request.DocDate = String.valueOf(Date.today());
                request.DocDueDate = String.valueOf(Date.today());

                item.UnitPrice = valorParaEstorno;
                item.BaseType = '13';
                item.BaseEntry = this.quoteLineAtual.DocEntry__c;
                item.BaseLine = '0';
                item.FreeText = 'Estorno do parcelão atual após redução de diárias.';
                request.DocumentLines.add(item);

                this.creditNotesSAPCAllout.criarCreditNotes(request);
            }
        }

        private void montarMapParcelinhasAtual() {
            for (ParcelaSAPCallout.Parcelinha parcelinha : this.parcelaoAtual.DocumentInstallments) {
                this.mapParcelinhasAtual.put(parcelinha.InstallmentId, parcelinha);
                System.debug('DEBUG LB >>> parcelinhas parcelao atual >>>');
                System.debug(JSON.serializePretty(this.mapParcelinhasAtual));
            }
        }

        private void criarNovoParcelao() {
            Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovas = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();

            ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
            parcela.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
            parcela.BPL_IDAssignedToInvoice = '1';
            parcela.DocType = 'I';
            parcela.DocDate = String.valueOf(Date.today());
            parcela.DocDueDate = String.valueOf(this.assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c); 
            parcela.NumAtCard = this.assinatura.SBQQ__Contract__r.ContractNumber;
            parcela.SequenceCode = '-2';
            parcela.SequenceSerial = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            parcela.Comments = montarComentario(this.assinatura.SBQQ__Contract__r.ContractNumber, this.assinatura.SBQQ__Contract__r.StartDate, 
                                                this.assinatura.SBQQ__Contract__r.EndDate);
            parcela.ControlAccount = String.valueOf(this.assinatura.SBQQ__Product__r.Control_Account__c);
    
            ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
            taxExtension.MainUsage = '22';
            parcela.TaxExtension = taxExtension;        
    
            ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
            item.ItemCode = '000000';
            item.Quantity = 1;
            item.Usage = '22';
            item.AgreementNo = this.assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
            item.AgreementRowNumber = '1';
            item.U_Category = this.assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.U_TypeId = '1';
            item.CostingCode = '11212200';
    
            if (this.mapParcelinhasAtual.size() > 0) {
                parcela.NumberOfInstallments = this.mapParcelinhasAtual.size();
                
                Integer indexParcelinha = 0;
                List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
        
                for (ParcelaSAPCallout.Parcelinha pAtual : this.mapParcelinhasAtual.values()) {
                    ParcelaSAPCallout.ParcelinhaCustom parcelinhaCustom = new ParcelaSAPCallout.ParcelinhaCustom();

                    parcelinhaCustom.Total = this.assinatura.Valor_Mensal_da_Assinatura__c;

                    Decimal ciclosPagos;
                    if (temItemDeValoresPagos()) ciclosPagos = this.itemDeManutencaoValoresPagos.CiclosTotais__c;
                    else {
                        ciclosPagos = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinatura.Id)?.CiclosTotais__c ?? 0;
                    }

                    if (indexParcelinha < ciclosPagos) {
                        parcelinhaCustom.DueDate = Date.today();
                        parcelinhaCustom.abatimentoTotal = true;
                    } else {
                        parcelinhaCustom.DueDate = pAtual.DueDate;
                        parcelinhaCustom.abatimentoTotal = false;

                        this.parcelasParaDescontar.add(indexParcelinha + 1);
                    }

                    mapParcelinhasNovas.put(indexParcelinha + 1, parcelinhaCustom);

                    ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
                    parcelinha.DueDate = parcelinhaCustom.DueDate;
                    parcelinha.Total = parcelinhaCustom.Total;
                    parcelinhas.add(parcelinha);
                    
                    indexParcelinha++;
                }            
    
                item.UnitPrice = this.assinatura.Valor_Mensal_da_Assinatura__c * this.mapParcelinhasAtual.size();
                parcela.DocumentInstallments = parcelinhas;
            } else {
                item.UnitPrice = this.assinatura.Valor_Total_Liquido_da_Assinatura__c;
            }

            System.debug('DEBUG LB >>> parcelinhas parcelao novo >>>');
            System.debug(JSON.serializePretty(mapParcelinhasNovas));
    
            parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };
    
            ParcelaSAPCallout.Parcela parcelaResponse = this.parcelaSAPCallout.criarParcela(parcela);
            if (parcelaResponse.criada()) {
                this.quoteLineNova = new SBQQ__QuoteLine__c(
                    Id = this.assinatura.SBQQ__QuoteLine__c,
                    DocEntry__c = parcelaResponse.DocEntry,
                    DocNum__c = parcelaResponse.DocNum,
                    TransNum__c = parcelaResponse.TransNum
                );

                reconciliarCreditoGerado();
                lancarDescontosNovoParcelao(mapParcelinhasNovas);
            }
        }

        private void reconciliarCreditoGerado() {
            if (temCartaDeCreditoVinculada()) {
                this.resgatesDeCredito = this.resgateDeCredRepo.obterResgatesDeCreditoParaReconciliacao(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);

                // verifica se a carta de credito criada tem DocEntry preenchido para reconciliação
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

            if (resgateCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE) {
                docEntryParcela = this.quoteLineNova.DocEntry__c;
                transNumParcela = this.quoteLineNova.TransNum__c;

                parcelinhasDesc = this.parcelasParaDescontar;
            } else if (resgateCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) {
                docEntryParcela = this.itemDeManutencaoMulta.DocEntry__c;
                transNumParcela = this.itemDeManutencaoMulta.TransNum__c;
                
                parcelinhasDesc = this.parcelasMultaParaDescontar;
            }
            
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

        private void lancarDescontosNovoParcelao(Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhas) {
            PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
            List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

            Integer quantidadeParcelinhasAbatidas = 0;
            Decimal totalAbatimento = 0;

            for (Integer numParcelinha : mapParcelinhas.keySet()) {
                ParcelaSAPCallout.ParcelinhaCustom parcelinha = mapParcelinhas.get(numParcelinha);

                if (parcelinha.abatimentoTotal) {
                    quantidadeParcelinhasAbatidas++;  
                    totalAbatimento += parcelinha.Total;
                    
                    PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                    paymentInvoices.DocEntry = this.quoteLineNova.DocEntry__c;
                    paymentInvoices.InvoiceType = 'it_Invoice';
                    paymentInvoices.SumApplied = parcelinha.Total;
                    paymentInvoices.InstallmentId = numParcelinha;
                    paymentInvoices.DistributionRule = '11212200';
                    listParcelinhas.add(paymentInvoices);
                } else { break; }
            }

            if (totalAbatimento > 0) {
                desconto.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
                desconto.BPLID = 1;
                desconto.DocType  = 'C';
                desconto.DocDate = String.valueOf(Datetime.now());
                desconto.DueDate = String.valueOf(Datetime.now());
                desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                desconto.CashAccount = '441010002';
                desconto.CashSum = totalAbatimento;
                desconto.JournalRemarks = 'Abatimento de parcelinhas já pagas na redução de diárias da assinatura ' + assinatura.Name;
                desconto.PaymentInvoices = listParcelinhas;
                this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
            }

            List<Item_de_manutencao__c> itensDesconto = this.itemDeManutRepo.obterDescontosDaAssinatura(this.assinatura.Id);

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

                    if (mapParcelinhas.size() - quantidadeParcelinhasAbatidas >= ciclos) {
                        valorDescontoRateado = (totalDesconto / (mapParcelinhas.size() - quantidadeParcelinhasAbatidas)).setScale(6, RoundingMode.DOWN);
                        totalDesconto = valorDescontoRateado * (mapParcelinhas.size() - quantidadeParcelinhasAbatidas);

                        for (Integer parcelaInicio = quantidadeParcelinhasAbatidas + 1; parcelaInicio <= mapParcelinhas.size(); parcelaInicio++) {
                            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                            paymentInvoices.DocEntry = this.quoteLineNova.DocEntry__c;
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
                        desconto.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
                        desconto.BPLID = 1;
                        desconto.DocType  = 'C';
                        desconto.DocDate = String.valueOf(Datetime.now());
                        desconto.DueDate = String.valueOf(Datetime.now());
                        desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                        desconto.CashAccount = '441010002';
                        desconto.CashSum = totalDesconto;
                        String tipoItem = iDesconto.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE ? 'abatimento mensal' : 'desconto de retenção'; 
                        desconto.JournalRemarks = montarComentarioDesconto(iDesconto.Name, tipoItem, this.assinatura.Name);
                        desconto.PaymentInvoices = listParcelinhas;
                        this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
                    }
                }
            }
        }

        private String montarComentarioDesconto(String nomeItem, String tipoItem, String nomeAssinatura) {
            return String.format('O {0} referente ao item {1} foi aplicado nas mensalidades futuras via redução de diárias da assinatura {2}', new List<String> {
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

        private void realizarOperacoesSalesforce() {
            // atualiza a carta de crédito vinculada com os IDs do SAP
            if (this.cartaDeCredito != null) this.cartaDeCreditoRepo.atualizar(this.cartaDeCredito);

            // atualiza a nova linha de cotação com os IDs do novo parcelão
            if (this.quoteLineNova != null) this.quoteLineRepo.atualizar(this.quoteLineNova);

            // atualiza os itens de manutenção com seus respectivos IDs da Vindi e SAP
            if (this.itemDeManutencaoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoMulta);
            if (this.itemDeManutencaoAbatimentoMensalidade != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalidade);
            if (this.itemDeManutencaoAbatimentoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMulta);
            if (!this.itensDeManutencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDeManutencao);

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
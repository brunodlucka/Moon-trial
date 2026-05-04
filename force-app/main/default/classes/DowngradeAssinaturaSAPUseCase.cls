/**
 * UseCase chamada no downgrade de assinatura (AprovarCotacaoDowngradeUseCase) para realizar as criações e atualizações no SAP. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 28/03/2024
 */
public class DowngradeAssinaturaSAPUseCase {
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
    ParametrosSAP__mdt usageSAP = ParametrosSAP__mdt.getInstance('Usage');

    Log log;
    TokenSAP token;

    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__Subscription__c assinaturaDowngrade;
    SBQQ__QuoteLine__c quoteLineAtual;
    SBQQ__QuoteLine__c quoteLineDowngrade;
    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoValoresPagos;
    Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;
    Carta_de_Credito__c cartaDeCredito;
    List<Resgate_de_Credito__c> resgatesDeCredito;

    AssinaturaSAPCallout assinaturaSAPCallout;
    ParcelaSAPCallout parcelaSAPCallout;
    ParcelinhaSAPCallout parcelinhaSAPCallout;
    CriarCartaDeCreditoSAPCallout creditNotesSAPCallout;
    ReconciliacaoSAPCallout reconciliacaoSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    PeriodoVindiCallout periodoVindiCallout;

    ProductRepository productRepo;
    ItemDeManutencaoRepository itemDeManutRepo;
    SubscriptionRepository subRepo;

    ParcelaSAPCallout.Parcela parcelaoAtual;

    ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = new ParcelinhaSAPCallout.ParcelinhaResponse();
    Map<Integer, ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer, ParcelaSAPCallout.Parcelinha>();

    Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhasNovasProdNovo = new Map<Integer, ParcelaSAPCallout.ParcelinhaCustom>();

    Map<Integer, ParcelaSAPCallout.Parcelinha> parcelasParaDescontarMulta = new Map<Integer, ParcelaSAPCallout.Parcelinha>();
    Map<Integer, ParcelaSAPCallout.Parcelinha> parcelasParaDescontarProdAtual = new Map<Integer, ParcelaSAPCallout.Parcelinha>();
    Map<Integer, ParcelaSAPCallout.Parcelinha> parcelasParaDescontarProdNovo = new Map<Integer, ParcelaSAPCallout.Parcelinha>();

    ParcelaSAPCallout.Parcelinha parcelaUnica;

<<<<<<< HEAD
    Decimal ciclosPagos;
    Decimal valorPago;
=======
    Decimal ciclosUtilizados;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    Decimal diariasReduzidas;
    Date dataInicioParcelinhasNovoProduto;

    List<Item_de_manutencao__c> itensDescontoRetencao = new List<Item_de_manutencao__c>();

    public DowngradeAssinaturaSAPUseCase(SBQQ__Subscription__c assinaturaAtual, 
                                            SBQQ__Subscription__c assinaturaDowngrade,
                                            SBQQ__QuoteLine__c quoteLineAtual,
                                            SBQQ__QuoteLine__c quoteLineDowngrade, 
                                            Item_de_manutencao__c itemDeManutencaoMulta,
                                            Item_de_manutencao__c itemDeManutencaoValoresPagos,
                                            Item_de_manutencao__c itemDeManutencaoDiariasReduzidas,
                                            Carta_de_Credito__c cartaDeCredito,
                                            List<Resgate_de_Credito__c> resgatesDeCredito,
                                            Log log) {
        this.assinaturaAtual = assinaturaAtual;
        this.assinaturaDowngrade = assinaturaDowngrade;
        this.quoteLineAtual = quoteLineAtual;
        this.quoteLineDowngrade = quoteLineDowngrade;
        this.itemDeManutencaoMulta = itemDeManutencaoMulta;
        this.itemDeManutencaoValoresPagos = itemDeManutencaoValoresPagos;
        this.itemDeManutencaoDiariasReduzidas = itemDeManutencaoDiariasReduzidas;
        this.cartaDeCredito = cartaDeCredito;
        this.resgatesDeCredito = resgatesDeCredito == null ? new List<Resgate_de_Credito__c>() : resgatesDeCredito;
        this.log = log;

        this.token =  new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
        this.creditNotesSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
        this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        this.periodoVindiCallout = new PeriodoVindiCallout(this.log);

        this.productRepo = new ProductRepository();
        this.subRepo = new SubscriptionRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();

<<<<<<< HEAD
        if (temItemDeValoresPagos()) {
            this.ciclosPagos = this.itemDeManutencaoValoresPagos.CiclosTotais__c;
            this.valorPago = this.itemDeManutencaoValoresPagos.ValorTotal__c;
        } else {
            Item_de_manutencao__c imVp = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinaturaAtual.Id);
            this.ciclosPagos = imVp?.CiclosTotais__c ?? 0;
            this.valorPago = imVp?.ValorTotal__c ?? 0;
        }
=======
        this.ciclosUtilizados = this.itemDeManutencaoDiariasReduzidas.CiclosUtilizados__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    public void executar() {
        System.debug('Entrei no executar da Downgrade');
        try {
            criarCreditos();
            atualizarContratoGuardaChuva();
            inserirParcelaoDeMulta();
            atualizarIncomingPaymentsDescontoRetencao();
            preencherParcelinhasParaAtualizar();
            preencherParcelinhasParaAtualizarProdutoNovo();
            inserirParcelaoProdutoNovo();
            realizarEstornoDasDiariasReduzidas();
            preencherParcelinhasParaAtualizar();
            reconciliarCreditoNosParceloes();
        } catch (Exception ex) {
            System.debug('Exception DowngradeAssinaturaSAPUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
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

    private void atualizarContratoGuardaChuva(){

        Decimal novaQuantidade = 0;
        Decimal novoPreco = 0;
        Decimal novoPrecoSemDesconto = 0;

        List<SBQQ__Subscription__c> assinaturas = this.subRepo.obterDoContratoFilho(this.assinaturaAtual.SBQQ__Contract__c);

        for (SBQQ__Subscription__c sub : assinaturas) {
            novaQuantidade += sub.SBQQ__Quantity__c == 0 ? 1 : sub.SBQQ__Quantity__c;
            novoPreco += sub.Valor_Total_Liquido_da_Assinatura__c;
            novoPrecoSemDesconto += sub.Valor_Total_Bruto_da_Assinatura__c;
        }

        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);

        Product2 produtoTaxaAdm = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();

        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.BlanketAgreements_ItemsLines) {

            if (item.ItemNo == this.assinaturaAtual.SBQQ__Product__r.IdSAP__c) {

                Decimal valorRateado = (novoPreco / novaQuantidade);
                Decimal valorRateadoSemDesc = (novoPrecoSemDesconto / novaQuantidade);

                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(novaQuantidade, valorRateado, valorRateadoSemDesc, item));
            }
        }

        if(temItemDeMulta()){
            AssinaturaSAPCallout.BlanketAgreementsItemsLine itemMulta = new AssinaturaSAPCallout.BlanketAgreementsItemsLine();
            itemMulta.ItemNo = produtoTaxaAdm.IdSAP__c;

            for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                if (item.ItemNo == itemMulta.ItemNo) {
                    itemMulta = item; // recebe a info que ja existe de multa
                }
            }

            System.debug('Item multa::: ' + itemMulta);
            System.debug('Item de Manutencao Multa::: ' + itemDeManutencaoMulta);

            Decimal valorMultaNovo = itemMulta.UnitPrice != null ? itemMulta.UnitPrice + this.itemDeManutencaoMulta.ValorTotal__c : this.itemDeManutencaoMulta.ValorTotal__c;
            itemMulta.PlannedQuantity = 1;
            itemMulta.ItemGroup = 111;
            itemMulta.UnitPrice = valorMultaNovo;
            itemMulta.U_PriceBefDi = valorMultaNovo;
            itemMulta.FreeText = 'Gerado pelo Salesforce';
            itemMulta.PriceCurrency = 'R$';
            listaItemsLine.add(itemMulta);
        }

        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;

        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void preencherParcelinhasParaAtualizar() {
        this.parcelaUnica = null;
        this.parcelasParaDescontarProdAtual.clear();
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
                    if (saldoParcelinha > 0) {
                        String dataPadraoDoc = parcelinha.DocDate.substring(0, 4) + '-' + parcelinha.DocDate.substring(4, 6) + '-' + parcelinha.DocDate.substring(6);
                        Date dataDoc = Date.valueOf(dataPadraoDoc);
                        Integer difMeses = dataDoc.monthsBetween(Date.today());

                        if (this.dataInicioParcelinhasNovoProduto == null) {
                            if (dataDoc.addMonths(difMeses) < Date.today())
                                this.dataInicioParcelinhasNovoProduto = dataDoc.addMonths(difMeses + 1);
                            else
                                this.dataInicioParcelinhasNovoProduto = dataDoc.addMonths(difMeses);
                        }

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
                        if (saldoParcelinha > 0) {
                            ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                            installment.InstallmentId = (indexParcelinha + 1).toString();
                            installment.Total = saldoParcelinha;
    
                            this.parcelasParaDescontarProdAtual.put(indexParcelinha + 1, null);
                            this.mapParcelinhasParaAtualizar.put(indexParcelinha + 1, installment);
    
                            // preenche a data da primeira parcelinha do produto novo, de acordo com a data possivel do produto atual
                            if (this.dataInicioParcelinhasNovoProduto == null) this.dataInicioParcelinhasNovoProduto = dataVencParcelinha;                        
                        }
                    }
                }

                indexParcelinha++;
            }          
        }
    }

    private void preencherParcelinhasParaAtualizarProdutoNovo() {
        // preenche o map de parcelinhas do produto novo
        Decimal valorMensalNovaAssinaura = this.quoteLineDowngrade.Valor_Mensal__c;

        for (Integer i = 0; i < this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c; i++) {
            ParcelaSAPCallout.ParcelinhaCustom parcelinhaCustom = new ParcelaSAPCallout.ParcelinhaCustom();
            parcelinhaCustom.DueDate = dataInicioParcelinhasNovoProduto.addMonths(i);
            parcelinhaCustom.Total = valorMensalNovaAssinaura;

            this.mapParcelinhasNovasProdNovo.put(i + 1, parcelinhaCustom);
            this.parcelasParaDescontarProdNovo.put(i + 1, null);
        }  
    }

    private void atualizarIncomingPaymentsDescontoRetencao() {
        List<Item_de_manutencao__c> itensDescRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(this.assinaturaAtual.Id);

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
                    paymentInvoices.DistributionRule = '11212200';
                    listParcelinhas.add(paymentInvoices);

                    totalDesconto += totalDescontoRestante;
                } else {
                    if (this.parcelasParaDescontarProdAtual.size() >= ciclosRestantes) {
                        Decimal valorDescontoRateado = (totalDescontoRestante / ciclosRestantes).setScale(6, RoundingMode.DOWN);
    
                        // preenchendo o desconto restante calculado nas parcelinhas futuras
                        for (Integer parcelaInicio : this.parcelasParaDescontarProdAtual.keySet()) {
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
                }

                System.debug('[LB] Debug >>> PaymentInvoice Recalculado >>> ' + JSON.serializePretty(listParcelinhas));
                
                PagamentosRecebidosSAPCallout.Desconto descRetencao = this.pagamentosRecebidosSAPCallout.obterPagamentoRecebido(iDesconto.DocEntry__c);
                
                if (descRetencao != null && !descRetencao.PaymentInvoices.isEmpty()) {
                    // preenchendo o desconto preservado das parcelinhas passadas
                    for (PagamentosRecebidosSAPCallout.PaymentInvoices payInvoice : descRetencao.PaymentInvoices) {
                        if (!this.parcelasParaDescontarProdAtual.containsKey(payInvoice.InstallmentId) || this.parcelaUnica != null) {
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
                if (!listParcelinhas.isEmpty() && statusCodeCancel < 400 && assinaturaAtualAindaPossuiDiariasContratadas()) {
                    descontoRecalculado.CardCode = this.assinaturaAtual.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaAtual.SBQQ__Account__r.Id_SAP__c;
                    descontoRecalculado.BPLID = 1;
                    descontoRecalculado.DocType  = 'C';
                    descontoRecalculado.DocDate = String.valueOf(Datetime.now());
                    descontoRecalculado.DueDate = String.valueOf(Datetime.now());
                    descontoRecalculado.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
                    descontoRecalculado.CashAccount = codeSAP.DescontoCashAccount__c;
                    descontoRecalculado.CashSum = totalDesconto;
                    descontoRecalculado.JournalRemarks = String.format('Desconto de retenção referente ao item {0} reaplicado após redução de {1} diária(s) - {2}', new List<String> {
                        iDesconto.Name,
                        this.itemDeManutencaoDiariasReduzidas.Quantidade__c.intValue().toString(),
                        this.assinaturaAtual.Name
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

    private void inserirParcelaoDeMulta() {
        if (temItemDeMulta()) {
            GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosMulta = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
            parametrosMulta.log = this.log;
            parametrosMulta.token = this.token;
            parametrosMulta.itemMulta = this.itemDeManutencaoMulta;
            parametrosMulta.assinatura = this.assinaturaAtual;
            new GerarParcelaMultaSAPUseCase(parametrosMulta).iniciar();

            if (String.isNotEmpty(this.itemDeManutencaoMulta.DocEntry__c)) {
                for (Integer i = 1; i <= this.itemDeManutencaoMulta.CiclosTotais__c; i++) {
                    this.parcelasParaDescontarMulta.put(i, null);
                }
            }
        }
    }

    private void inserirParcelaoProdutoNovo() {
        ParcelaSAPCallout.Parcela parcelaoAtualResponse = criarNovoParcelao(this.assinaturaDowngrade, this.mapParcelinhasNovasProdNovo);
        if (parcelaoAtualResponse.criada()) {
            System.debug('Parcelão Atual Response::: ' + parcelaoAtualResponse);
            this.quoteLineDowngrade.DocEntry__c = parcelaoAtualResponse.DocEntry;
            this.quoteLineDowngrade.DocNum__c = parcelaoAtualResponse.DocNum;
            this.quoteLineDowngrade.TransNum__c = parcelaoAtualResponse.TransNum;

            lancarDescontoDeArredondamentoParcelao(parcelaoAtualResponse);
        }
    }

    private ParcelaSAPCallout.Parcela criarNovoParcelao(SBQQ__Subscription__c assinatura, Map<Integer, ParcelaSAPCallout.ParcelinhaCustom> mapParcelinhas) {

        Integer ultimoCiclo = this.periodoVindiCallout.obterUltimoCicloPeloIdAssinatura(assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        if(ultimoCiclo == null) ultimoCiclo = 0;

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = assinatura.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceSerial = assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(assinatura.SBQQ__Contract__r.ContractNumber, assinatura.SBQQ__Contract__r.StartDate, 
                                            assinatura.SBQQ__Contract__r.EndDate);
        parcela.ControlAccount = formatarControlAccount(String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c));
        parcela.JournalMemo = String.format('Parcelão - {0} - {1}', new String[] { 
            assinatura.Name,
            assinatura.SBQQ__Product__r.Name
        });
        parcela.U_MON_AssinaturaSF = assinatura.Name;
<<<<<<< HEAD
=======
        parcela.BPL_IDAssignedToInvoice = '1';
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = usageSAP.UsageVendaPadrao__c.intValue().toString();
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = codeSAP.VendaItemCode__c;
        item.Quantity = assinatura.SBQQ__Quantity__c;
        item.Usage = usageSAP.UsageVendaPadrao__c.intValue().toString();
        item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = '1';
        item.CostingCode2 = assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = '1';
        item.CostingCode = codeSAP.VendaCostingCode__c;
        item.UnitPrice = assinatura.SBQQ__NetPrice__c;

        Decimal valorTotalCabecalho = assinatura.SBQQ__Quantity__c * assinatura.SBQQ__NetPrice__c;
        Decimal valorTotalParcelinhas = 0;

        if (mapParcelinhas.size() > 0) {
            List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
            
            Integer cicloDeCobranca = (ultimoCiclo + 1);

            for (ParcelaSAPCallout.ParcelinhaCustom pAtual : mapParcelinhas.values()) {
                ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
                parcelinha.DueDate = pAtual.DueDate;
                parcelinha.Total = pAtual.Total;
                parcelinha.U_MON_CicloCobranca = cicloDeCobranca;
                parcelinhas.add(parcelinha);

                cicloDeCobranca ++;

                valorTotalParcelinhas += pAtual.Total;
            }

            parcela.NumberOfInstallments = mapParcelinhas.size();
            parcela.DocumentInstallments = parcelinhas;

            // ajusta de arredondamento no valor das parcelinhas
            Decimal diferencaIncremento = valorTotalParcelinhas - valorTotalCabecalho;

            if (diferencaIncremento > 0) {
                Integer index = 1;
                while (diferencaIncremento > 0) {
                    Decimal difMin = parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total - obterValorMensalVindi();
    
                    if (diferencaIncremento > difMin) {    
                        parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total -= difMin;  
                        
                        diferencaIncremento -= difMin;
                        index++;
                    } else {
                        parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total -= diferencaIncremento;
                        diferencaIncremento = 0;
                    }
                }
            } else if (diferencaIncremento < 0) {
                parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - 1).Total += diferencaIncremento * -1;
            }
        }
        
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };
    
        ParcelaSAPCallout.Parcela parcelaResponse = this.parcelaSAPCallout.criarParcela(parcela);

        return parcelaResponse;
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

    private void lancarDescontoDeArredondamentoParcelao(ParcelaSAPCallout.Parcela parcela) {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

        Decimal totalDesconto = 0;

        for (ParcelaSAPCallout.Parcelinha parcelinha : parcela.DocumentInstallments) {

            Decimal valorDesc = parcelinha.Total - obterValorMensalVindi();
            totalDesconto += valorDesc;

            if (valorDesc == 0) {
                continue;
            }
            
            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
            paymentInvoices.DocEntry = parcela.DocEntry;
            paymentInvoices.InvoiceType = 'it_Invoice';
            paymentInvoices.SumApplied = valorDesc;
            paymentInvoices.InstallmentId = Integer.valueOf(parcelinha.InstallmentId);
            paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
            listParcelinhas.add(paymentInvoices);
        }

        if (!listParcelinhas.isEmpty() && totalDesconto > 0) {
            desconto.CardCode = this.assinaturaDowngrade.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinaturaDowngrade.SBQQ__Account__r.Id_SAP__c;
            desconto.BPLID = 1;
            desconto.DocType  = 'C';
            desconto.DocDate = String.valueOf(Datetime.now());
            desconto.DueDate = String.valueOf(Datetime.now());
            desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
            desconto.CashAccount = codeSAP.DescontoCashAccount__c;
            desconto.CashSum = totalDesconto;
            if(this.assinaturaDowngrade.SBQQ__QuoteLine__r.DocEntry__c != null){
                desconto.U_MON_IdFatura = 'ARDT-{' + this.assinaturaDowngrade.SBQQ__QuoteLine__r.DocEntry__c + '}';
            }
            desconto.PaymentInvoices = listParcelinhas;
            this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
        }
    }

    private Decimal obterValorMensalVindi() {
        return (this.assinaturaDowngrade.SBQQ__NetPrice__c / this.quoteLineDowngrade.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN) * this.assinaturaDowngrade.SBQQ__Quantity__c;
    }

    private void realizarEstornoDasDiariasReduzidas() {
        if (this.itemDeManutencaoDiariasReduzidas != null && String.isNotEmpty(this.itemDeManutencaoDiariasReduzidas.DocEntry__c)) {
            ComandoReconciliacao comando = new ComandoReconciliacao();
            comando.shortName = this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP__c;
            comando.reconcileAmount = this.itemDeManutencaoDiariasReduzidas.ValorProporcional__c;

            comando.srcObjAbsCartaDeCredito = Integer.valueOf(this.itemDeManutencaoDiariasReduzidas.DocEntry__c);
            comando.transIdCartaDeCredito = Integer.valueOf(this.itemDeManutencaoDiariasReduzidas.TransNum__c);
            
            comando.srcObjAbsParcelaUnica = String.isNotEmpty(this.quoteLineAtual.DocEntry__c) ? Integer.valueOf(this.quoteLineAtual.DocEntry__c) : 0;
            comando.transIdParcelaUnica = String.isNotEmpty(this.quoteLineAtual.TransNum__c) ? Integer.valueOf(this.quoteLineAtual.TransNum__c) : 0;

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

    private void reconciliarCreditoNosParceloes() {
        // verifica se a carta de credito criada tem DocEntry preenchido para reconciliação
        if (!this.resgatesDeCredito.isEmpty() && String.isNotEmpty(this.cartaDeCredito?.DocEntry_SAP__c)) {
            for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                String docEntryParcela;
                String transNumParcela;
                Map<Integer, ParcelaSAPCallout.Parcelinha> parcelinhasDesc = new Map<Integer, ParcelaSAPCallout.Parcelinha>();
        
                if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL) {
                    docEntryParcela = this.quoteLineAtual.DocEntry__c;
                    transNumParcela = this.quoteLineAtual.TransNum__c;

                    if (this.parcelaUnica != null)
                        parcelinhasDesc.put(1, this.parcelaUnica);
                    else 
                        parcelinhasDesc = this.parcelasParaDescontarProdAtual;
                } else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO) {
                    docEntryParcela = this.quoteLineDowngrade.DocEntry__c;
                    transNumParcela = this.quoteLineDowngrade.TransNum__c;
        
                    parcelinhasDesc = this.parcelasParaDescontarProdNovo;
                } else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) {
                    docEntryParcela = this.itemDeManutencaoMulta.DocEntry__c;
                    transNumParcela = this.itemDeManutencaoMulta.TransNum__c;
                    
                    parcelinhasDesc = this.parcelasParaDescontarMulta;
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

        return this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, parcelinhasDesc);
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
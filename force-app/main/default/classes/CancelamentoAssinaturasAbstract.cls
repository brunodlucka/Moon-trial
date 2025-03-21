/**
 * Classe mãe utilizada para realizar os 2 tipos de cancelamentos que existem (voluntário e involuntário). 
 * Autor: Leonardo Barão
 * Data: 07/09/2023
 */
public abstract class CancelamentoAssinaturasAbstract {
    protected List<ParametrosProcesso> parametrosDasAssinaturasEmCancelamento;
    protected Case casoCancelamento;
    protected Id accountId;
    protected Set<SObject> listaAtualizacoesSalesforce;
    protected Log log;
    protected TokenSAP token;
    protected SubscriptionRepository subscriptionRepo;
    protected AssetRepository assetRepo;
    protected AccountRepository accRepo;
    protected CartaDeCreditoRepository cartaCreditoRepo;
    protected ContactRepository contactRepo;
    protected CaseRepository caseRepo;
    protected ContractRepository contractRepo;
    protected ProtocoloRepository protocoloRepo;
    protected AdministracaodeAssuntosRepository assuntoRepo;
    protected ContratoPaiRepository contratoPaiRepo;
    protected QuoteRepository quoteRepo;
    protected QuoteLineRepository quoteLineRepo;
    protected PedidoSAPCallout pedidoSAPCallout;
    protected AssinaturaSAPCallout assinaturaSAPCallout;
    protected AssinaturaVindiCallout assinaturaVindiCallout;
    protected FaturaVindiCallout faturaVindiCallout;
    protected ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    protected Product2 produtoMulta;
    protected ProductRepository productRepo;
    protected SObjectRepository sobjectRepo;
    protected Datetime dataCancelamento;
    protected Decimal valorPago;
    protected Decimal saldoFinal;
    protected Decimal valorTotalDiariasUtilizadas;
    protected Decimal totalMultaNaoCompensatoria;
    protected Decimal totalDebitosPendentes;
    protected Boolean cancelouContratoPai;
    protected Boolean clienteTemPedidoAbertoSAP;
    protected List<SBQQ__Subscription__c> listaAssinaturas;
    protected List<Item_de_manutencao__c> listaItemDeManut;
    protected Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoAssinaturas;
    protected Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap;
    protected List<SBQQ__Subscription__c> assinaturasAtivas;

    CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout;
    ParcelaSAPCallout parcelaSAPCallout;

    public CancelamentoAssinaturasAbstract(List<ParametrosProcesso> parametros, Case casoCancelamento, Id accountId, Log log) {
        this.parametrosDasAssinaturasEmCancelamento = parametros;
        this.casoCancelamento = casoCancelamento;
        this.accountId = accountId;
        this.listaAtualizacoesSalesforce = new Set<SObject>();
        this.log = log;
        this.token = new TokenSAP(this.log);
        this.subscriptionRepo = new SubscriptionRepository();
        this.assetRepo = new AssetRepository();
        this.accRepo = new AccountRepository();
        this.cartaCreditoRepo = new CartaDeCreditoRepository();
        this.contactRepo = new ContactRepository();
        this.caseRepo = new CaseRepository();
        this.contractRepo = new ContractRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.pedidoSAPCallout = new pedidoSAPCallout(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);
        this.assinaturaVindiCallout = new AssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
        this.productRepo = new ProductRepository();
        this.sobjectRepo = new SObjectRepository();
        this.dataCancelamento = DateTime.now();
        this.valorPago = 0;
        this.saldoFinal = 0;
        this.valorTotalDiariasUtilizadas = 0;
        this.totalMultaNaoCompensatoria = 0;
        this.totalDebitosPendentes = 0;
        this.cancelouContratoPai = false;
        this.clienteTemPedidoAbertoSAP = false;
        this.listaAssinaturas = new List<SBQQ__Subscription__c>();
        this.listaItemDeManut = new List<Item_de_manutencao__c>();
        this.mapContratoFilhoAssinaturas = preencherMapaDeContratoFilhoTodasAssinaturasConta();
        this.assinaturaPorIdMap = preencherMapaDeAssinaturaPorId();

        this.creditNotesSAPCAllout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
    }

    public void iniciar() {
        this.produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);

        List<SBQQ__Subscription__c> assinaturas = this.assinaturaPorIdMap.values();
        Map<Id, Contract> contratoPorIdMap = preencherMapaDeContratoPorId(assinaturas); 
        Map<Id, SBQQ__Quote__c> cotacaoPorIdMap = preencherMapaDeCotacaoPorId(contratoPorIdMap.values());
        Map<Id, SBQQ__QuoteLine__c> linhaDeCotacaoPorIdMap = preenhcerMapaDeLinhaDeCotacaoPorId(assinaturas);
        Map<Id, Contrato_Pai__c> contratoPaiPorIdDeContaMap = preencherMapaDeContratoPaiPorIdDeConta(new List<Id> { this.accountId });
        Map<Id, Account> contaPorIdMap = preencherMapaDeContaPorId(new List<Id> { this.accountId } );

        Contrato_Pai__c contratoPai = contratoPaiPorIdDeContaMap.get(this.accountId);
        Account conta = contaPorIdMap.get(this.accountId);

        try {

            atualizarTotaisAssinaturasCanceladas();
            realizarOperacoesVindi(conta, contratoPai);
            verificaSeClientePossuiPedidoAbertoNoSAP(conta);

            String formaPagamento = contratoPai.Forma_Pagamento__c;
    
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                SBQQ__Subscription__c assinatura = assinaturaPorIdMap.get(parametros.subscriptionId);
    
                SBQQ__QuoteLine__c linhaMulta = new SBQQ__QuoteLine__c();
                linhaMulta.SBQQ__Product__c = this.produtoMulta.Id;
    
                Contract contratoFilho = contratoPorIdMap.get(assinatura.SBQQ__Contract__c);
                SBQQ__Quote__c cotacao = cotacaoPorIdMap.get(contratoFilho.SBQQ__Quote__c);
                SBQQ__QuoteLine__c linhaParcela = linhaDeCotacaoPorIdMap.get(assinatura.SBQQ__QuoteLine__c);

                this.listaAssinaturas.add(assinatura);
    
                realizarOperacoesSAP(assinatura, contratoFilho, conta, parametros, linhaParcela, this.casoCancelamento, linhaMulta, formaPagamento);
                System.debug('realizou operacoes SAP para a assinatura: ' + assinatura.Id);
                realizarOperacoesSalesforce(assinatura, contratoFilho, contratoPai, conta, parametros, cotacao, linhaMulta, linhaParcela);
                System.debug('realizou operacoes salesforce para a assinatura: ' + assinatura.Id);
            }
    
            atualizarValoresCasoCancelamento();
            criarCasoDeCancelamento();
            atribuirCasoDeCancelamentoNasAssinaturas();
            atribuirCasoDeCancelamentoNosItensDeManutencao();

            //Cancelamento por Desistencia (dentro dos 7 dias) e com método de pagamento especificos -> não deve gerar carta de crédito. US8604
            if(deveCriarCartaDeCredito(this.parametrosDasAssinaturasEmCancelamento[0].motivoCancelamento, formaPagamento)){
                criarCartaDeCredito();
            }
    
            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            sobjectRepo.cadastrarAtualizar(listaOrganizada);
        } catch (Exception ex) {
            System.debug('ex.getMessage() ---> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() ---> ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.accountId);
            this.log.setCasoId(this.casoCancelamento.Id);
            this.log.salvar();
        }
    }

    private Boolean deveCriarCartaDeCredito(String motivo, String pagamento){
        return !(motivo == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS
                && (pagamento == ContratoPaiPickListsValues.CARTAO_CREDITO || pagamento == ContratoPaiPickListsValues.DEBITO_CONTA || pagamento == ContratoPaiPickListsValues.PIX));
    }

    private void atualizarValoresCasoCancelamento() {
        this.casoCancelamento.Valor_Pago_Assinaturas_Canceladas__c = this.valorPago;
        this.casoCancelamento.Saldo_Final__c = this.saldoFinal;
        this.casoCancelamento.Valor_Total_Diarias_Utilizadas__c = this.valorTotalDiariasUtilizadas;
        this.casoCancelamento.Multa_nao_compensatoria__c = this.totalMultaNaoCompensatoria;
        this.casoCancelamento.Debitos_pendentes__c = this.totalDebitosPendentes;
        this.casoCancelamento.Cancelamento_Parcial_ou_Total__c = estaOcorrendoUmCancelamentoTotal() ? CasePickListsValues.TOTAL : CasePickListsValues.PARCIAL;
        this.casoCancelamento.Tipo_de_cancelamento__c = obterTipoDeCancelamentoDoCaso();
        this.casoCancelamento.Motivo_do_cancelamento__c = this.parametrosDasAssinaturasEmCancelamento[0].motivoCancelamento;
        this.casoCancelamento.Status = CasePickListsValues.FINALIZADO;
    }

    private Protocolo__c criarProtocolo() {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = this.accountId;
        protocolo.Origem__c = 'Automação';
        protocolo.Contato__c = this.casoCancelamento.ContactId;
        this.protocoloRepo.cadastrar(protocolo);
        return protocolo;
    }

    private void criarCasoDeCancelamento() {
        if (this.casoCancelamento.Id == null) { // cancelamento involuntário
            this.casoCancelamento.Protocolo__c = criarProtocolo().Id;
            this.caseRepo.cadastrar(this.casoCancelamento);
        } else { // cancelamento voluntário
            this.listaAtualizacoesSalesforce.add(this.casoCancelamento);
        }
    }

    private void atribuirCasoDeCancelamentoNasAssinaturas() {
        for (SBQQ__Subscription__c assinatura : this.listaAssinaturas) {
            assinatura.Caso_de_cancelamento__c = this.casoCancelamento.Id;
            this.listaAtualizacoesSalesforce.add(assinatura);
        }
    }

    private void atribuirCasoDeCancelamentoNosItensDeManutencao() {
        for (Item_de_manutencao__c item : this.listaItemDeManut) {
            item.Caso__c = this.casoCancelamento.Id;
            this.listaAtualizacoesSalesforce.add(item);
            System.debug('atribuirCasoInvoluntarioNosItensDeManutencao itemDeManutencao: ' + item);
        }
    }

    private void criarCartaDeCredito() {
        if (saldoFinalPositivo()) {
                CartaDeCreditoFactory.Parametros parametroCarta = new CartaDeCreditoFactory.Parametros();

            parametroCarta.caso = this.casoCancelamento;
            parametroCarta.credito = this.saldoFinal;
            parametroCarta.valorPago = this.valorPago;
            parametroCarta.totalMultas = this.totalMultaNaoCompensatoria;
            parametroCarta.valorDiariasUtilizadas = this.valorTotalDiariasUtilizadas;
        
                Carta_de_Credito__c cartaDeCredito = new CartaDeCreditoFactory(parametroCarta).criarCartaDeCreditoParaCancelamento();
            this.cartaCreditoRepo.cadastrar(cartaDeCredito);
            publicarEventoGerarPDFCartaDeCredito(cartaDeCredito.Id);
        }
    }

    private void publicarEventoGerarPDFCartaDeCredito(Id cartaDeCreditoId) {
        Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
        event.Carta_de_credito_ID__c = cartaDeCreditoId;
        EventBus.publish(event);
    }

    protected virtual void realizarOperacoesVindi(Account conta, Contrato_Pai__c contratoPai) {
        if (saldoFinalNegativo()) {
            Map<String, String> formaPagtoDePara = new Map<String, String>{
                ContratoPaiPickListsValues.CARTAO_CREDITO => CasePickListsValues.FORMA_PAGTO_CARTAO_DE_CREDITO,
                ContratoPaiPickListsValues.DEBITO_CONTA => CasePickListsValues.FORMA_PAGTO_DEBITO_EM_CONTA,
                ContratoPaiPickListsValues.BOLETO => CasePickListsValues.FORMA_PAGTO_BOLETO
            };

            FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
            bill.customer_id = conta.Id_Vindi__c;

            if(contratoPai.Forma_Pagamento__c == ContratoPaiPickListsValues.CARTAO_CREDITO)
                bill.payment_method_code = 'credit_card';
            else if(contratoPai.Forma_Pagamento__c == ContratoPaiPickListsValues.DEBITO_CONTA)
                    bill.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(contratoPai.Banco__c);
            else
                    bill.payment_method_code = 'bank_slip';

            bill.bill_items = new List<FaturaVindiCallout.BillItem>();
                FaturaVindiCallout.BillItem billItem = new FaturaVindiCallout.BillItem();
                                            billItem.product_id = produtoMulta.IdVindi__c;
            billItem.amount = String.valueOf(this.saldoFinal * -1);
                bill.bill_items.add(billItem);

            FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.cadastrar(bill);
            casoCancelamento.Id_Fatura_Vindi__c = billResponse.bill.id;
            casoCancelamento.Vencimento_da_fatura__c = billResponse.bill.obterDataVencimento();
            casoCancelamento.Valor_da_Fatura__c = (this.saldoFinal * -1);
            casoCancelamento.Forma_de_pagamento__c = formaPagtoDePara.get(contratoPai.Forma_Pagamento__c);
        }
    }

    private void verificaSeClientePossuiPedidoAbertoNoSAP(Account acc) {
        try {
            String idSAP = acc.Id_SAP_txt__c ?? acc.Id_SAP__c;
            PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(this.montarFiltro(idSAP));
            this.clienteTemPedidoAbertoSAP = pedidoResponse.clienteTemPedidoAberto();
        } catch (Exception ex) {
            this.clienteTemPedidoAbertoSAP = true;
        }
    }

    private String montarFiltro(String idClienteSap){
        return '?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\'' + idClienteSap + '\'';
    }

    private void cancelarAssinaturaSAP(SBQQ__Subscription__c assinatura, contract contratoFilho) {
        try {
            AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contratoFilho.Id_Assinatura_SAP__c);
            AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
            subscriptionStatus.Status = 'asOnHold';
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
            
            AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
            List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
            for(AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()){
                if(item.ItemNo == assinatura.SBQQ__Product__r.IdSAP__c){
                    listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(1, 0.0, 0.0, item));
                    break;
                }
            }
            subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionDados);
            
            subscriptionStatus.Status = 'asTerminated';
            subscriptionStatus.U_CancMemo = 'Cancelamento a pedido';
            subscriptionStatus.TerminateDate = String.valueOf(Date.today());
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
        } catch (Exception ex) {
            System.debug('Exception Cancelamento - cancelarAssinaturaSAP - ' + ex.getStackTraceString());
        }
    }

    private void criarCasoSAP(Account acc, SBQQ__Subscription__c assinatura, Boolean desistencia7Dias){
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = acc.id;
        protocolo.Contato__c = this.contactRepo.obterContatoPrincipalDa(acc).id;
        protocolo.Origem__c = CasePickListsValues.AUTOMACAO;
        this.listaAtualizacoesSalesforce.add(protocolo);

        Case caso = new Case();
        caso.Protocolo__c = protocolo.id;
        caso.AccountId = acc.id;
        caso.Assinatura__c = assinatura.id;
        caso.Assunto__c = desistencia7Dias ? assuntoRepo.obterPorIdExterno('AS-0104').Id : assuntoRepo.obterPorIdExterno('AS-0084').Id;
        caso.Categoria__c = CasePickListsValues.AUTOMATICO;
        caso.Status = CasePickListsValues.NOVO;
        this.listaAtualizacoesSalesforce.add(caso);
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Contract contratoFilho, Contrato_Pai__c contratoPai, Account conta, ParametrosProcesso parametros, SBQQ__Quote__c cotacao, SBQQ__QuoteLine__c linhaMulta, SBQQ__QuoteLine__c linhaParcela) {
        List<SBQQ__Subscription__c> assinaturas = this.mapContratoFilhoAssinaturas.get(contratoFilho.Id);
        
        criarItensDeManutencao(assinatura, parametros, linhaMulta, linhaParcela);
        cancelarAssinatura(assinatura, parametros);
        cancelarAtivos(assinatura);

        if(assinaturaOriundaDeRenovacao(assinatura)){
            expirarAssinaturaProrrogada(assinatura);
        }

        if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
            cancelarContratoFilho(contratoFilho);
        }

        if (!this.cancelouContratoPai && estaOcorrendoUmCancelamentoTotal()) {
            this.cancelouContratoPai = true;
            cancelarContratoPai(contratoPai);
            cancelarConta(conta);
        }
    }
    
    private Boolean assinaturaOriundaDeRenovacao(SBQQ__Subscription__c assinatura ){
        return assinatura.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c  != null; 
    }

    private void expirarAssinaturaProrrogada (SBQQ__Subscription__c assinatura){
        SBQQ__Subscription__c assinaturaProrrogada = new SBQQ__Subscription__c(Id = assinatura.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c, Status__c = SubscriptionPickListsValues.EXPIRADO);
        this.listaAtualizacoesSalesforce.add(assinaturaProrrogada);
        expirarAtivos(assinaturaProrrogada);
    }

    private void expirarAtivos(SBQQ__Subscription__c assinatura) {
        String[] assetsStatus = new String[] {AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL};
        List<Asset> assets = this.assetRepo.obterPor(new String[]{assinatura.Id}, assetsStatus);
        for (Asset asset : assets) {
            asset.Status = AssetPickListsValues.EXPIRADO;
            this.listaAtualizacoesSalesforce.add(asset);
        }
    }

    private void criarItensDeManutencao(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaMulta, SBQQ__QuoteLine__c linhaParcela) {
        Item_de_manutencao__c itemDefault = new Item_de_manutencao__c();
        itemDefault.Assinatura__c = assinatura.Id;
        itemDefault.Conta__c = this.accountId;

        // Item de multa não compensatória
        if (temValorDeMulta(parametros)) {
            Item_de_manutencao__c itemMulta = itemDefault.clone(false, true, false, false);
            itemMulta.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
            itemMulta.Valor__c = parametros.multaNaoCompensatoria;
            itemMulta.DocEntry__c = linhaMulta.DocEntry__c;
            itemMulta.DocNum__c = linhaMulta.DocNum__c;
            itemMulta.TransNum__c = linhaMulta.TransNum__c;
            this.listaItemDeManut.add(itemMulta);
        }

        // Item de diárias utilizadas
        if (assinaturaPossuiDiariasUtilizadas(assinatura)) {
            Item_de_manutencao__c itemDiariasUtilizadas = itemDefault.clone(false, true, false, false);
            itemDiariasUtilizadas.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
            itemDiariasUtilizadas.Valor__c = valorDiariasUtilizadas(assinatura);

            if (parametros.itemDeManutencaoParcelaDiariasUtilizadas != null) {
                itemDiariasUtilizadas.DocEntry__c = parametros.itemDeManutencaoParcelaDiariasUtilizadas.DocEntry__c;
                itemDiariasUtilizadas.DocNum__c   = parametros.itemDeManutencaoParcelaDiariasUtilizadas.DocNum__c;
                itemDiariasUtilizadas.TransNum__c = parametros.itemDeManutencaoParcelaDiariasUtilizadas.TransNum__c;
            }

            this.listaItemDeManut.add(itemDiariasUtilizadas);
        }

        // Item de valores pagos
        if (temValorPago(parametros)) {
            Item_de_manutencao__c itemValoresPagos = itemDefault.clone(false, true, false, false);
            itemValoresPagos.RecordTypeId = ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS;
            itemValoresPagos.Valor__c = parametros.valorPago;
            this.listaItemDeManut.add(itemValoresPagos);
        }

        System.debug('criarItensDeManutencao listaItens: ' + this.listaItemDeManut);
    }

    private void cancelarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {
        for (SBQQ__Subscription__c assinaturaCancelada : this.listaAssinaturas) {
            if (assinaturaCancelada.Id == assinatura.Id) {
                String statusAssinatura = obterStatusAssinaturaCancelada(parametros);
                assinaturaCancelada.Status__c = statusAssinatura;
                assinaturaCancelada.Motivo_do_cancelamento__c = parametros.motivoCancelamento;
                assinaturaCancelada.Data_de_cancelamento__c = DateTime.now();
                assinaturaCancelada.Multa__c = parametros.multaNaoCompensatoria;
                break;
            }
        }
    }

    protected abstract String obterStatusAssinaturaCancelada(ParametrosProcesso parametros);

    protected abstract String obterTipoDeCancelamentoDoCaso();

    private void cancelarAtivos(SBQQ__Subscription__c assinatura) {
        String[] assetsStatus = new String[] {AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL, AssetPickListsValues.EM_CONVERSAO};
        List<Asset> assets = this.assetRepo.obterPor(new String[]{assinatura.Id}, assetsStatus);

        for (Asset asset : assets) {
            asset.Status = AssetPickListsValues.CANCELADO;
            this.listaAtualizacoesSalesforce.add(asset);
        }
    }

    private void cancelarContratoFilho(Contract contratoFilho) {
        if (contratoFilho.Status != ContratoFilhoPickListsValues.CANCELADO) {
            contratoFilho.Status = ContratoFilhoPickListsValues.CANCELADO;
            contratoFilho.Data_de_cancelamento__c = this.dataCancelamento;
            this.listaAtualizacoesSalesforce.add(contratoFilho);
        }
    }

    private void cancelarContratoPai(Contrato_Pai__c contratoPai) {
        if (contratoPai.Status__c != ContratoPaiPickListsValues.CANCELADO) {
            contratoPai.Status__c = ContratoPaiPickListsValues.CANCELADO;
            contratoPai.Data_Encerramento__c = Date.today();
            this.listaAtualizacoesSalesforce.add(contratoPai);
        }
    }

    private void cancelarConta(Account conta) {
        Account contaCancelamento = new Account(Id = conta.Id, Type = conta.Type);
        if (contaCancelamento.Type != AccountPickListsValues.EX_CLIENTE) {
            contaCancelamento.Type = AccountPickListsValues.EX_CLIENTE;
            this.listaAtualizacoesSalesforce.add(contaCancelamento);
        }
    }

    private void realizarOperacoesSAP(SBQQ__Subscription__c assinatura, Contract contratoFilho, Account acc, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaParcela, Case casoCancelamento, SBQQ__QuoteLine__c linhaMulta, String formaPagamento){
        try {
            List<SBQQ__Subscription__c> assinaturas = this.mapContratoFilhoAssinaturas.get(contratoFilho.Id);

            if(parametros.motivoCancelamento == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS){

                estornarParcelao(linhaParcela, assinatura, acc.Id_Vindi__c, formaPagamento);
                
                if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
                    cancelarAssinaturaSAP(assinatura, contratoFilho);    
                }

                criarCasoSAP(acc, assinatura, true);

            }else{
                if (temValorDeMulta(parametros)) {
                gerarParcelaUnicaParaMulta(acc, contratoFilho, assinatura, linhaMulta, parametros);
                }
        
                if (!this.clienteTemPedidoAbertoSAP) {
                    if (assinaturaPossuiDiariasUtilizadas(assinatura)) {
                        gerarParcelaUnicaParaDiariasUtilizadas(acc, assinatura, contratoFilho, new List<SBQQ__QuoteLine__c>{linhaParcela}, casoCancelamento, parametros);
                    }
        
                    if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
                        cancelarAssinaturaSAP(assinatura, contratoFilho);    
                    }
                }
                else {
                    criarCasoSAP(acc, assinatura, false);
                }
            }
           
        } catch (Exception ex) {
            System.debug('Exception Cancelamento - realizarOperacoesSAP - ' + ex.getStackTraceString());
        }
    }

    private void estornarParcelao(SBQQ__QuoteLine__c linhaParcela, SBQQ__Subscription__c assinatura, String idVindi, String formaPagamento) {

        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        Integer usagePadrao = usagesSAP.UsageVendaPadrao__c.intValue();

        // obtem o parcelão atual para capturar o saldo devedor para estornar
        ParcelaSAPCallout.Parcela parcelaoAtual = this.parcelaSAPCallout.obter(linhaParcela.DocEntry__c);

        Decimal valorPago = 0;

        if(formaPagamento == ContratoPaiPickListsValues.PIX){
            FaturaVindiCallout.BillResponse faturasPagas = this.faturaVindiCallout.consultarFaturasPagas(idVindi); //Id_Vindi__c da Conta

            if(faturasPagas != null && !faturasPagas.falhaNaChamada()){
    
                for (FaturaVindiCallout.BillExtension bill : faturasPagas.bills) {
                    for (FaturaVindiCallout.BillItem item : bill.bill_items) {
                        if(item.product_item.id == assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c){
                            valorPago = valorPago + Decimal.ValueOf(item.amount);
                        }
                    }
                }
            }
        }

        if (parcelaoAtual != null) {
            Decimal saldo = parcelaoAtual.DocTotal - valorPago;

            // lança um creditNotes para zerar o parcelão atual
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
            CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoNaoPago = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

            requestSaldoNaoPago.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
            requestSaldoNaoPago.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);
            requestSaldoNaoPago.DocDate = String.valueOf(Date.today());
            requestSaldoNaoPago.DocDueDate = String.valueOf(Date.today());

            itemSaldoNaoPago.UnitPrice = saldo;
            itemSaldoNaoPago.BaseType = '13';
            itemSaldoNaoPago.BaseEntry = linhaParcela.DocEntry__c;
            itemSaldoNaoPago.BaseLine = '0';
            itemSaldoNaoPago.Usage = usagePadrao;
            itemSaldoNaoPago.FreeText = 'Estorno do parcelão atual após Desistência dentro dos 7 dias.';
            requestSaldoNaoPago.DocumentLines.add(itemSaldoNaoPago);

            this.creditNotesSAPCAllout.criarCreditNotes(requestSaldoNaoPago);

            
        }

        if(valorPago > 0){
            // lança um creditNotes do valor Pago pelo Cliente.
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestSaldoPago = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
            CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoPago = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

            requestSaldoPago.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
            requestSaldoPago.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);
            requestSaldoPago.DocDate = String.valueOf(Date.today());
            requestSaldoPago.DocDueDate = String.valueOf(Date.today());

            itemSaldoPago.UnitPrice = valorPago;
            itemSaldoPago.FreeText = 'Valor pago pelo cliente e estornado após Desistência dentro dos 7 dias.';
            itemSaldoPago.Usage = usagePadrao;
            requestSaldoPago.DocumentLines.add(itemSaldoPago);

            this.creditNotesSAPCAllout.criarCreditNotes(requestSaldoPago);
        }
    }

    private Boolean isUltimaAssinaturaDoContratoFilho(List<SBQQ__Subscription__c> assinaturas) {
        Set<Id> assinaturasIds = new Set<Id>();
        for (SBQQ__Subscription__c assinatura : assinaturas) {
            for (SBQQ__Subscription__c assinaturaGlobal : this.listaAssinaturas) {
                if (assinatura.Id == assinaturaGlobal.Id) {
                    assinaturasIds.add(assinatura.Id);
                }
            }
        }
        return assinaturas.size() == assinaturasIds.size();
    }

    private Boolean assinaturaPossuiDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasUtilizadas__c > 0 ;
    }

    private Boolean temValorDeMulta(ParametrosProcesso parametros){
        return parametros.multaNaoCompensatoria > 0;
    }

    private Boolean temValorPago(ParametrosProcesso parametros) {
        return parametros.valorPago > 0;
    }

    private void gerarParcelaUnicaParaMulta(Account conta, Contract contrato, SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta, ParametrosProcesso parametros) {
        //GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosEntradaParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        //parametrosEntradaParcelaSAP.conta = conta;
        //parametrosEntradaParcelaSAP.contrato = contrato;
        //parametrosEntradaParcelaSAP.log = this.log;
        //parametrosEntradaParcelaSAP.token = this.token;
        //parametrosEntradaParcelaSAP.totalMultas = parametros.multaNaoCompensatoria.setScale(2);
        //parametrosEntradaParcelaSAP.linha = linhaMulta;
        //parametrosEntradaParcelaSAP.assinatura = assinatura;
        //parametrosEntradaParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;

        //new GerarParcelaMultaSAPUseCase(parametrosEntradaParcelaSAP).iniciar();
    }

    private void gerarParcelaUnicaParaDiariasUtilizadas (Account acc, SBQQ__Subscription__c assinatura, Contract contratoFilho, List<SBQQ__QuoteLine__c> linhasCotacao, Case casoCancelamento, ParametrosProcesso parametros) {
        GerarParcelaDiariasUtilizadasUseCase.ParametrosEntrada entrada = new GerarParcelaDiariasUtilizadasUseCase.ParametrosEntrada();
        entrada.conta = acc;
        entrada.assinatura = assinatura;
        entrada.contrato = contratoFilho;
        entrada.linhas = linhasCotacao;
        entrada.casoCancelamento = casoCancelamento;
        entrada.saldoFinal = parametros.saldoFinal;
        entrada.log = this.log;
        entrada.token = this.token;

        new GerarParcelaDiariasUtilizadasUseCase(entrada).iniciar();

        parametros.itemDeManutencaoParcelaDiariasUtilizadas = entrada.itemDeManutencao;
    }

    private Map<Id, List<SBQQ__Subscription__c>> preencherMapaDeContratoFilhoTodasAssinaturasConta() {
        Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoTodasAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();
        this.assinaturasAtivas = this.subscriptionRepo.obterAssinaturasParaCancelamentoPor(new List<Id> { accountId });

        for (SBQQ__Subscription__c assinatura : this.assinaturasAtivas) {
            if (mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c) == null) {
                mapContratoFilhoTodasAssinaturas.put(assinatura.SBQQ__Contract__c, new List<SBQQ__Subscription__c> { assinatura });
            } else {
                mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c).add(assinatura);
            }
        }

        return mapContratoFilhoTodasAssinaturas;
    }

    private Set<Id> obterIdsDeAssinaturas() {
        Set<Id> assinaturasIds = new Set<Id>();
        for(ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
            assinaturasIds.add(parametros.subscriptionId);
        }
        return assinaturasIds;
    }

    private Map<Id, SBQQ__Subscription__c> preencherMapaDeAssinaturaPorId() {
        List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPorId(obterIdsDeAssinaturas());

        Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap = new Map<Id, SBQQ__Subscription__c>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            assinaturaPorIdMap.put(assinatura.Id, assinatura);
        }
        return assinaturaPorIdMap;
    }

    private Map<Id,Contract> preencherMapaDeContratoPorId(List<SBQQ__Subscription__c> assinaturas) {
        List<Id> contratosIds = obterIdsDeContratos(assinaturas);
        List<Contract> contratos = this.contractRepo.obterPor(contratosIds);

        Map<Id,Contract> contratoPorIdMap = new Map<Id,Contract>();
        for(Contract contrato : contratos) {
            contratoPorIdMap.put(contrato.Id, contrato);
        }

        return contratoPorIdMap;
    }

    private List<Id> obterIdsDeContratos(List<SBQQ__Subscription__c> assinaturas) {
        List<Id> contratosIds = new List<Id>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            contratosIds.add(assinatura.SBQQ__Contract__c);
        }
        return contratosIds;
    }

    private Map<Id, SBQQ__Quote__c> preencherMapaDeCotacaoPorId(List<Contract> contratos) {
        Set<Id> cotacoesIds = obterCotacoesIds(contratos);
        List<SBQQ__Quote__c> cotacoes = this.quoteRepo.obterPorIds(cotacoesIds);

        Map<Id, SBQQ__Quote__c> cotacaoPorIdMap = new Map<Id, SBQQ__Quote__c>();
        for(SBQQ__Quote__c cotacao : cotacoes) {
            cotacaoPorIdMap.put(cotacao.Id, cotacao);
        }

        return cotacaoPorIdMap;
    }

    private Set<Id> obterCotacoesIds(List<Contract> contratos) {
        Set<Id> cotacoesIds = new Set<Id>();
        for(Contract contrato : contratos) {
            cotacoesIds.add(contrato.SBQQ__Quote__c);
        }
        return cotacoesIds;
    }

    private Map<Id,SBQQ__QuoteLine__c> preenhcerMapaDeLinhaDeCotacaoPorId(List<SBQQ__Subscription__c> assinaturas) {
        Set<Id> linhasDeCotacaoIds = obterIdsDeLinhasDeCotacao(assinaturas);
        List<SBQQ__QuoteLine__c> linhasDeCotacao = this.quoteLineRepo.obterPorIds(linhasDeCotacaoIds);

        Map<Id, SBQQ__QuoteLine__c> linhaDeCotacaoPorIdMap = new Map<Id, SBQQ__QuoteLine__c>();
        for(SBQQ__QuoteLine__c linha : linhasDeCotacao) {
            linhaDeCotacaoPorIdMap.put(linha.Id, linha);
        }

        return linhaDeCotacaoPorIdMap;
    }

    private Set<Id> obterIdsDeLinhasDeCotacao(List<SBQQ__Subscription__c> assinaturas) {
        Set<Id> linhasDeCotacaoIds = new Set<Id>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            linhasDeCotacaoIds.add(assinatura.SBQQ__QuoteLine__c);
        }
        return linhasDeCotacaoIds;
    }

    private Map<Id, Contrato_Pai__c> preencherMapaDeContratoPaiPorIdDeConta(List<Id> contasIds) {
        List<Contrato_Pai__c> contratosPai = this.contratoPaiRepo.obterPor(contasIds);

        Map<Id, Contrato_Pai__c> contratoPaiPorIdDeContaMap = new Map<Id, Contrato_Pai__c>();
        for(Contrato_Pai__c contratoPai : contratosPai) {
            contratoPaiPorIdDeContaMap.put(contratoPai.Conta__c, contratoPai);
        }

        return contratoPaiPorIdDeContaMap;
    }

    private Map<Id, Account> preencherMapaDeContaPorId(List<Id> contasIds) {
        List<Account> contas = this.accRepo.obterPorIds(contasIds);

        Map<Id, Account> contaPorIdMap = new Map<Id, Account>();
        for(Account conta : contas) {
            contaPorIdMap.put(conta.Id, conta);
        }

        return contaPorIdMap;
    }

    protected Boolean estaOcorrendoUmCancelamentoTotal() {
        return this.assinaturaPorIdMap.size() == this.assinaturasAtivas.size();
    }

    private Decimal valorDiariasUtilizadas(SBQQ__Subscription__c assinatura) {return assinatura.DiariasUtilizadas__c * assinatura.SBQQ__NetPrice__c;}
    protected Boolean saldoFinalPositivo(ParametrosProcesso parametros) {return parametros.saldoFinal > 0;}
    protected Boolean saldoFinalNegativo(ParametrosProcesso parametros) {return parametros.saldoFinal < 0;}

    private void atualizarTotaisAssinaturasCanceladas() {
        for (ParametrosProcesso param : this.parametrosDasAssinaturasEmCancelamento) {
            SBQQ__Subscription__c assinatura = this.assinaturaPorIdMap.get(param.subscriptionId);

            this.valorPago += param.valorPago;
            this.saldoFinal += param.saldoFinal;
            this.valorTotalDiariasUtilizadas += valorDiariasUtilizadas(assinatura);
            this.totalMultaNaoCompensatoria += param.multaNaoCompensatoria;
            this.totalDebitosPendentes += param.debitosPendentes;
        }
    }

    protected Boolean saldoFinalPositivo() { return this.saldoFinal > 0; }
    protected Boolean saldoFinalNegativo() { return this.saldoFinal < 0; }

    public class ParametrosProcesso {
        public String subscriptionId;
        public Decimal multaNaoCompensatoria;
        public Decimal valorPago;
        public String motivoCancelamento;
        public Decimal saldoFinal;
        public Decimal debitosPendentes;
        public List<String> idsMultasEmAberto;
        public Item_de_manutencao__c itemDeManutencaoParcelaDiariasUtilizadas;
    }
}
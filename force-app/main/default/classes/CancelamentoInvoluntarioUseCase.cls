public class CancelamentoInvoluntarioUseCase {
    List<ParametrosProcesso> parametrosDasAssinaturasEmCancelamento;
    Case casoInvoluntario;
    Id accountId;
    Set<SObject> listaAtualizacoesSalesforce;
    Log log;
    TokenSAP token;
    SubscriptionRepository subscriptionRepo;
    AssetRepository assetRepo;
    AccountRepository accRepo;
    CartaDeCreditoRepository cartaCreditoRepo;
    ContactRepository contactRepo;
    CaseRepository caseRepo;
    ContractRepository contractRepo;
    ProtocoloRepository protocoloRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    ContratoPaiRepository contratoPaiRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    PedidoSAPCallout pedidoSAPCallout;
    AssinaturaSAPCallout assinaturaSAPCallout;
    AssinaturaVindiCallout assinaturaVindiCallout;
    FaturaVindiCallout faturaVindiCallout;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    Product2 produtoMulta;
    ProductRepository productRepo;
    SObjectRepository sobjectRepo;
    Datetime dataCancelamento;
    Decimal valorPago;
    Decimal saldoFinal;
    Decimal valorTotalDiariasUtilizadas;
    Decimal totalMultaNaoCompensatoria;
    Decimal totalDebitosPendentes;
    Boolean cancelouContratoPai;
    Boolean clienteTemPedidoAbertoSAP;
    List<SBQQ__Subscription__c> listaAssinaturas;
    List<Item_de_manutencao__c> listaItemDeManut;
    Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoAssinaturas;

    public CancelamentoInvoluntarioUseCase(List<ParametrosProcesso> parametros, Case casoInvoluntario, Id accountId, Log log) {
        this.parametrosDasAssinaturasEmCancelamento = parametros;
        this.casoInvoluntario = casoInvoluntario;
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
        this.mapContratoFilhoAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();
    }

    public void iniciar() {
        this.produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);

        Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap = preencherMapaDeAssinaturaPorId();
        List<SBQQ__Subscription__c> assinaturas = assinaturaPorIdMap.values();
        Map<Id, Contract> contratoPorIdMap = preencherMapaDeContratoPorId(assinaturas); 
        Map<Id, SBQQ__Quote__c> cotacaoPorIdMap = preencherMapaDeCotacaoPorId(contratoPorIdMap.values());
        Map<Id, SBQQ__QuoteLine__c> linhaDeCotacaoPorIdMap = preenhcerMapaDeLinhaDeCotacaoPorId(assinaturas);
        Map<Id, Contrato_Pai__c> contratoPaiPorIdDeContaMap = preencherMapaDeContratoPaiPorIdDeConta(new List<Id> { this.accountId });
        Map<Id, Account> contaPorIdMap = preencherMapaDeContaPorId(new List<Id> { this.accountId } );

        Contrato_Pai__c contratoPai = contratoPaiPorIdDeContaMap.get(this.accountId);
        Account conta = contaPorIdMap.get(this.accountId);

        try {
            atualizarTotaisAssinaturasCanceladas(this.parametrosDasAssinaturasEmCancelamento, assinaturaPorIdMap);
            realizarOperacoesVindi(conta, contratoPai);
            verificaSeClientePossuiPedidoAbertoNoSAP(conta);
    
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                SBQQ__Subscription__c assinatura = assinaturaPorIdMap.get(parametros.subscriptionId);
                assinatura.IdVindiFatura__c = this.casoInvoluntario.Id_Fatura_Vindi__c;
    
                SBQQ__QuoteLine__c linhaMulta = new SBQQ__QuoteLine__c();
                linhaMulta.SBQQ__Product__c = this.produtoMulta.Id;
    
                Contract contratoFilho = contratoPorIdMap.get(assinatura.SBQQ__Contract__c);
                SBQQ__Quote__c cotacao = cotacaoPorIdMap.get(contratoFilho.SBQQ__Quote__c);
                SBQQ__QuoteLine__c linhaParcela = linhaDeCotacaoPorIdMap.get(assinatura.SBQQ__QuoteLine__c);

                this.listaAssinaturas.add(assinatura);
    
                realizarOperacoesSAP(assinatura, contratoFilho, conta, parametros, linhaParcela, this.casoInvoluntario, linhaMulta);
                System.debug('realizou operacoes SAP para a assinatura: ' + assinatura.Id);
                realizarOperacoesSalesforce(assinatura, contratoFilho, contratoPai, conta, parametros, cotacao, linhaMulta, linhaParcela);
                System.debug('realizou operacoes salesforce para a assinatura: ' + assinatura.Id);
            }
    
            calcularValoresCasoInvoluntario();
            criarCasoInvoluntario();
            atribuirCasoInvoluntarioNasAssinaturas();
            atribuirCasoInvoluntarioNosItensDeManutencao();
            criarCartaDeCredito();
    
            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            sobjectRepo.cadastrarAtualizar(listaOrganizada);
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.accountId);
            this.log.setCasoId(this.casoInvoluntario.Id);
            this.log.salvar();
        }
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

            // preenche mapa de contrato filho com suas respectivas assinaturas
            if (this.mapContratoFilhoAssinaturas.get(assinatura.SBQQ__Contract__c) == null) {
                this.mapContratoFilhoAssinaturas.put(assinatura.SBQQ__Contract__c, new List<SBQQ__Subscription__c> { assinatura });
            } else {
                this.mapContratoFilhoAssinaturas.get(assinatura.SBQQ__Contract__c).add(assinatura);
            }
        }

        System.debug('preencherMapaDeAssinaturaPorId mapContratoFilhoAssinaturas: ' + this.mapContratoFilhoAssinaturas);

        return assinaturaPorIdMap;
    }

    private List<Id> obterIdsDeContratos(List<SBQQ__Subscription__c> assinaturas) {
        List<Id> contratosIds = new List<Id>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            contratosIds.add(assinatura.SBQQ__Contract__c);
        }
        return contratosIds;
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

    private Set<Id> obterIdsDeLinhasDeCotacao(List<SBQQ__Subscription__c> assinaturas) {
        Set<Id> linhasDeCotacaoIds = new Set<Id>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            linhasDeCotacaoIds.add(assinatura.SBQQ__QuoteLine__c);
        }
        return linhasDeCotacaoIds;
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

    private Set<Id> obterCotacoesIds(List<Contract> contratos) {
        Set<Id> cotacoesIds = new Set<Id>();
        for(Contract contrato : contratos) {
            cotacoesIds.add(contrato.SBQQ__Quote__c);
        }
        return cotacoesIds;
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

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Contract contratoFilho, Contrato_Pai__c contratoPai, Account conta, ParametrosProcesso parametros, SBQQ__Quote__c cotacao, SBQQ__QuoteLine__c linhaMulta, SBQQ__QuoteLine__c linhaParcela) {
        List<SBQQ__Subscription__c> assinaturas = this.mapContratoFilhoAssinaturas.get(contratoFilho.Id);
        
        criarItensDeManutencao(assinatura, parametros, linhaMulta, linhaParcela);
        cancelarAssinatura(assinatura, parametros);
        cancelarAtivos(assinatura);
        definirValoresNaLinhaDeMulta(cotacao, parametros, linhaMulta);

        if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
            cancelarContratoFilho(contratoFilho);
        }

        if (!this.cancelouContratoPai) {
            this.cancelouContratoPai = true;
            cancelarContratoPai(contratoPai);
            cancelarConta(conta);
        }
    }

    private void definirValoresNaLinhaDeMulta(SBQQ__Quote__c cotacao, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaMulta) {
        linhaMulta.SBQQ__NetPrice__c = parametros.multaNaoCompensatoria;
        linhaMulta.SBQQ__Quote__c = cotacao.Id;
        linhaMulta.SBQQ__Quantity__c = 1;
        linhaMulta.SBQQ__Number__c = 2;

        this.listaAtualizacoesSalesforce.add(linhaMulta);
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

    private void cancelarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {
        for (SBQQ__Subscription__c assinaturaCancelada : this.listaAssinaturas) {
            if (assinaturaCancelada.Id == assinatura.Id) {
                String statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;

                if (saldoFinalPositivo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO; } 
                else if (saldoFinalNegativo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO; } 
        
                assinaturaCancelada.Status__c = statusAssinatura;
                assinaturaCancelada.Motivo_do_cancelamento__c = parametros.motivoCancelamento;
                assinaturaCancelada.Data_de_cancelamento__c = DateTime.now();
                assinaturaCancelada.Multa__c = parametros.multaNaoCompensatoria;
                break;
            }
        }
    }

    private void cancelarAtivos(SBQQ__Subscription__c assinatura) {
        String[] assetsStatus = new String[] {AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL, AssetPickListsValues.EM_CONVERSAO};
        List<Asset> assets = this.assetRepo.obterPor(new String[]{assinatura.Id}, assetsStatus);

        for (Asset asset : assets) {
            asset.Status = AssetPickListsValues.CANCELADO;
            this.listaAtualizacoesSalesforce.add(asset);
        }
    }

    private void criarItensDeManutencao(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaMulta, SBQQ__QuoteLine__c linhaParcela) {
        Item_de_manutencao__c itemDefault = new Item_de_manutencao__c();
        itemDefault.Assinatura__c = assinatura.Id;
        itemDefault.Conta__c = this.accountId;

        System.debug('criarItensDeManutencao linhaMulta: ' + linhaMulta);
        System.debug('criarItensDeManutencao linhaParcela: ' + linhaParcela);
        System.debug('criarItensDeManutencao DocNum da parcela: ' + parametros.DocNum_Parcela_Unica_Diaria_Utilizada);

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
            itemDiariasUtilizadas.Valor__c = valorDiariasUtilizadas(assinatura, parametros);
            itemDiariasUtilizadas.DocEntry__c = linhaParcela.DocEntry_Parcela_Unica_Diaria_Utilizada__c;
            itemDiariasUtilizadas.DocNum__c = parametros.DocNum_Parcela_Unica_Diaria_Utilizada;
            itemDiariasUtilizadas.TransNum__c = linhaParcela.TransNum_Parcela_Unica_Diaria_Utilizada__c;
            this.listaItemDeManut.add(itemDiariasUtilizadas);
        }

        // Item de valores pagos
        if (temValorPago(parametros)) {
            Item_de_manutencao__c itemValoresPagos = itemDefault.clone(false, true, false, false);
            itemValoresPagos.RecordTypeId = ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS;
            itemValoresPagos.Valor_primario__c = parametros.valorPago;
            this.listaItemDeManut.add(itemValoresPagos);
        }

        System.debug('criarItensDeManutencao listaItens: ' + this.listaItemDeManut);
    }

    private String obterTipoDeCancelamentoDoCasoInvoluntario() {
        String tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;

        if (saldoFinalPositivo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO; }
        if (saldoFinalNegativo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO; }

        return tipoCancelamento;
    }

    private void calcularValoresCasoInvoluntario() {
        this.casoInvoluntario.Valor_Pago_Assinaturas_Canceladas__c = this.valorPago;
        this.casoInvoluntario.Saldo_Final__c = this.saldoFinal;
        this.casoInvoluntario.Valor_Total_Diarias_Utilizadas__c = this.valorTotalDiariasUtilizadas;
        this.casoInvoluntario.Multa_nao_compensatoria__c = this.totalMultaNaoCompensatoria;
        this.casoInvoluntario.Debitos_pendentes__c = this.totalDebitosPendentes;
        this.casoInvoluntario.Cancelamento_Parcial_ou_Total__c = CasePickListsValues.TOTAL;
        this.casoInvoluntario.Tipo_de_cancelamento__c = obterTipoDeCancelamentoDoCasoInvoluntario();
    }

    private void atribuirCasoInvoluntarioNasAssinaturas() {
        for (SBQQ__Subscription__c assinatura : this.listaAssinaturas) {
            assinatura.Caso_de_cancelamento__c = this.casoInvoluntario.Id;
            this.listaAtualizacoesSalesforce.add(assinatura);
        }
    }

    private void atribuirCasoInvoluntarioNosItensDeManutencao() {
        for (Item_de_manutencao__c item : this.listaItemDeManut) {
            item.Caso__c = this.casoInvoluntario.Id;
            this.listaAtualizacoesSalesforce.add(item);
            System.debug('atribuirCasoInvoluntarioNosItensDeManutencao itemDeManutencao: ' + item);
        }
    }

    private Protocolo__c criarProtocolo() {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = this.accountId;
        protocolo.Origem__c = 'Automação';
        protocolo.Contato__c = this.casoInvoluntario.ContactId;
        this.protocoloRepo.cadastrar(protocolo);
        return protocolo;
    }

    private void criarCasoInvoluntario() {
        this.casoInvoluntario.Protocolo__c = criarProtocolo().Id;
        this.caseRepo.cadastrar(this.casoInvoluntario);
    }

    private void criarCartaDeCredito() {
        if (saldoFinalPositivo()) {
            CartaDeCreditoFactory.ParametrosCartaDeCredito parametroCarta = new CartaDeCreditoFactory.ParametrosCartaDeCredito();

            parametroCarta.caso = this.casoInvoluntario;
            parametroCarta.saldo = this.saldoFinal;
            parametroCarta.valorPago = this.valorPago;
            parametroCarta.totalMultas = this.totalMultaNaoCompensatoria;
            parametroCarta.valorDiariasUtilizadas = this.valorTotalDiariasUtilizadas;
    
            CartaDeCreditoFactory factory = new CartaDeCreditoFactory();
            Carta_de_Credito__c cartaDeCredito = factory.criarCartaDeCreditoParaCancelamentoCredito(parametroCarta);
            this.cartaCreditoRepo.cadastrar(cartaDeCredito);
            publicarEventoGerarPDFCartaDeCredito(cartaDeCredito.Id);
        }
    }

    private void publicarEventoGerarPDFCartaDeCredito(Id cartaDeCreditoId) {
        Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
        event.Carta_de_credito_ID__c = cartaDeCreditoId;
        EventBus.publish(event);
    }

    private void realizarOperacoesVindi(Account conta, Contrato_Pai__c contratoPai) {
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
            casoInvoluntario.Id_Fatura_Vindi__c = billResponse.bill.id;
            casoInvoluntario.Vencimento_da_fatura__c = billResponse.bill.obterDataVencimento();
            casoInvoluntario.Valor_da_Fatura__c = (this.saldoFinal * -1);
            casoInvoluntario.Forma_de_pagamento__c = formaPagtoDePara.get(contratoPai.Forma_Pagamento__c);
        }

        this.assinaturaVindiCallout.deletarAssinatura(conta.Id_Assinatura_Vindi__c);
    }

    private void verificaSeClientePossuiPedidoAbertoNoSAP(Account acc) {
        PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(this.montarFiltro(acc.Id_SAP__c));
        this.clienteTemPedidoAbertoSAP = pedidoResponse.clienteTemPedidoAberto();
    }

    private void realizarOperacoesSAP(SBQQ__Subscription__c assinatura, Contract contratoFilho, Account acc, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaParcela, Case casoCancelamento, SBQQ__QuoteLine__c linhaMulta){
        List<SBQQ__Subscription__c> assinaturas = this.mapContratoFilhoAssinaturas.get(contratoFilho.Id);
        
        if (temValorDeMulta(parametros)) {
            gerarParcelaUnicaParaMulta(acc, contratoFilho, assinatura, linhaMulta, parametros);
        }

        if (!this.clienteTemPedidoAbertoSAP) {
            if (assinaturaPossuiDiariasUtilizadas(assinatura)) {
                gerarParcelaUnicaParaDiariasUtilizadas(acc, assinatura, contratoFilho, new List<SBQQ__QuoteLine__c>{linhaParcela}, casoCancelamento, parametros);
            }

            System.debug('realizarOperacoesSAP isUltimaAssinaturaDoContratoFilho: ' + isUltimaAssinaturaDoContratoFilho(assinaturas));

            if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
                cancelarAssinaturaSAP(assinatura, contratoFilho);    
            }
        }
        else {
            criarCasoSAP(acc, assinatura);
        }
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

        // ponte para recuperar o docNum da parcela de diarias utilizadas para o item de manutenção
        parametros.DocNum_Parcela_Unica_Diaria_Utilizada = entrada.DocNum_Parcela_Unica_Diaria_Utilizada;

        for(SBQQ__QuoteLine__c linha : linhasCotacao) {
            this.listaAtualizacoesSalesforce.add(linha);
        }
    }

    private Boolean temValorDeMulta(ParametrosProcesso parametros){
        return parametros.multaNaoCompensatoria > 0;
    }

    private Boolean temValorPago(ParametrosProcesso parametros) {
        return parametros.valorPago > 0;
    }

    private void gerarParcelaUnicaParaMulta(Account conta, Contract contrato, SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta, ParametrosProcesso parametros) {
        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosEntradaParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametrosEntradaParcelaSAP.conta = conta;
        parametrosEntradaParcelaSAP.contrato = contrato;
        parametrosEntradaParcelaSAP.log = this.log;
        parametrosEntradaParcelaSAP.token = this.token;
        parametrosEntradaParcelaSAP.totalMultas = parametros.multaNaoCompensatoria.setScale(2);
        parametrosEntradaParcelaSAP.linha = linhaMulta;
        parametrosEntradaParcelaSAP.assinatura = assinatura;
        parametrosEntradaParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;

        new GerarParcelaMultaSAPUseCase(parametrosEntradaParcelaSAP).iniciar();
    }

    private Boolean assinaturaPossuiDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasUtilizadas__c > 0 ;
    }
    
    private String montarFiltro(String idClienteSap){
        return '?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\'' + idClienteSap + '\'';
    }

    private void cancelarAssinaturaSAP(SBQQ__Subscription__c assinatura, contract contratoFilho) {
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
    }

    private void criarCasoSAP(Account acc, SBQQ__Subscription__c assinatura){
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = acc.id;
        protocolo.Contato__c = this.contactRepo.obterContatoPrincipalDa(acc).id;
        protocolo.Origem__c = CasePickListsValues.AUTOMACAO;
        this.listaAtualizacoesSalesforce.add(protocolo);

        Case caso = new Case();
        caso.Protocolo__c = protocolo.id;
        caso.AccountId = acc.id;
        caso.Assinatura__c = assinatura.id;
        caso.Assunto__c = assuntoRepo.obterPorIdExterno('AS-0084').Id;
        caso.Categoria__c = CasePickListsValues.AUTOMATICO;
        caso.Status = CasePickListsValues.NOVO;
        this.listaAtualizacoesSalesforce.add(caso);
    }

    private Decimal valorDiariasUtilizadas(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {return parametros.diariasUtilizadas * assinatura.SBQQ__NetPrice__c;}
    private Boolean saldoFinalPositivo(ParametrosProcesso parametros) {return parametros.saldoFinal > 0;}
    private Boolean saldoFinalNegativo(ParametrosProcesso parametros) {return parametros.saldoFinal < 0;}

    private void atualizarTotaisAssinaturasCanceladas(List<ParametrosProcesso> parametros, Map<Id, SBQQ__Subscription__c> mapAssinaturas) {
        for (ParametrosProcesso param : parametros) {
            SBQQ__Subscription__c assinatura = mapAssinaturas.get(param.subscriptionId);

            this.valorPago += param.valorPago;
            this.saldoFinal += param.saldoFinal;
            this.valorTotalDiariasUtilizadas += valorDiariasUtilizadas(assinatura, param);
            this.totalMultaNaoCompensatoria += param.multaNaoCompensatoria;
            this.totalDebitosPendentes += param.debitosPendentes;
        }
    }

    private Boolean saldoFinalPositivo() { return this.saldoFinal > 0; }
    private Boolean saldoFinalNegativo() { return this.saldoFinal < 0; }

    public class ParametrosProcesso {
        public String subscriptionId;
        public String casoId;
        public Integer diariasUtilizadas;
        public Decimal multaNaoCompensatoria;
        public Decimal valorPago;
        public String motivoCancelamento;
        public Decimal saldoFinal;
        public Integer numAssinaturasAtivas;
        public Decimal debitosPendentes;
        public List<String> idsMultasEmAberto;
        public String DocNum_Parcela_Unica_Diaria_Utilizada; // campo utilizado como ponte para capturar o DocNum da parcela gerada de diárias utilizadas
    }
}
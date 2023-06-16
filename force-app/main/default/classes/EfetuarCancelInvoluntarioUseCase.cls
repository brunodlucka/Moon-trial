public class EfetuarCancelInvoluntarioUseCase {
    List<ParametrosProcesso> parametrosDasAssinaturasEmCancelamento;
    Case casoInvoluntario;
    Id accountId;
    Set<SObject> listaAtualizacoesSalesforce;
    Log log;
    TokenSAP token;
    SubscriptionRepository subscriptionRepo;
    AssetRepository assetRepo;
    AccountRepository accRepo;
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
    Decimal totalMultas;
    Decimal valorTotalDiariasUtilizadas;
    Boolean cancelamentoTotal;
    List<SBQQ__Subscription__c> listaAssinaturas;

    public EfetuarCancelInvoluntarioUseCase(List<ParametrosProcesso> parametros, Case casoInvoluntario, Id accountId) {
        this.parametrosDasAssinaturasEmCancelamento = parametros;
        this.casoInvoluntario = casoInvoluntario;
        this.accountId = accountId;
        this.listaAtualizacoesSalesforce = new Set<SObject>();
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.subscriptionRepo = new SubscriptionRepository();
        this.assetRepo = new AssetRepository();
        this.accRepo = new AccountRepository();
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
        this.totalMultas = 0;
        this.cancelamentoTotal = false;
        this.listaAssinaturas = new List<SBQQ__Subscription__c>();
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
            atualizarTotaisAssinaturasCanceladas(this.parametrosDasAssinaturasEmCancelamento);
            realizarOperacoesVindi(conta, contratoPai, assinaturaPorIdMap);
            System.debug('caso involuntario pos vindi: ' + this.casoInvoluntario);
    
            this.valorTotalDiariasUtilizadas = 0;
    
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                SBQQ__Subscription__c assinatura = assinaturaPorIdMap.get(parametros.subscriptionId);
                assinatura.IdVindiFatura__c = this.casoInvoluntario.Id_Fatura_Vindi__c;
    
                this.valorTotalDiariasUtilizadas += valorDiariasUtilizadas(assinatura, parametros);
    
                SBQQ__QuoteLine__c linhaMulta = new SBQQ__QuoteLine__c();
                linhaMulta.SBQQ__Product__c = this.produtoMulta.Id;
    
                Contract contratoFilho = contratoPorIdMap.get(assinatura.SBQQ__Contract__c);
                SBQQ__Quote__c cotacao = cotacaoPorIdMap.get(contratoFilho.SBQQ__Quote__c);
                SBQQ__QuoteLine__c linhaParcela = linhaDeCotacaoPorIdMap.get(assinatura.SBQQ__QuoteLine__c);
    
                realizarOperacoesSAP(assinatura, contratoFilho, conta, parametros, linhaParcela, this.casoInvoluntario, linhaMulta);
                System.debug('realizou operacoes SAP para a assinatura: ' + assinatura.Id);
                realizarOperacoesSalesforce(assinatura, contratoFilho, contratoPai, conta, parametros, cotacao, linhaMulta, linhaParcela);
                System.debug('realizou operacoes salesforce para a assinatura: ' + assinatura.Id);
            }
    
            calcularValoresCasoInvoluntario();
            criarCasoInvoluntario();
            atribuirCasoInvoluntarioNasAssinaturas();
            criarCartaDeCredito();
    
            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            sobjectRepo.cadastrarAtualizar(listaOrganizada);
    
            this.log.setContaId(this.accountId);
            this.log.setCasoId(this.casoInvoluntario.Id);
            this.log.salvar();
        } catch (Exception ex) {
            new Log().excecao(ex, conta);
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
        }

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

    private List<Id> obterIdsDeContas(List<SBQQ__Subscription__c> assinaturas) {
        List<Id> contasIds = new List<Id>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            contasIds.add(assinatura.SBQQ__Account__c);
        }
        return contasIds;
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

    private List<Id> obterIdsDeCasos() {
        List<Id> casosIds = new List<Id>();
        for(ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
            casosIds.add(parametros.casoId);
        }
        return casosIds;
    }

    private Map<Id, Case> preencherMapaDeCasoPorId() {
        List<Case> casos = this.caseRepo.obterPorIds(obterIdsDeCasos());

        Map<Id, Case> casoPorIdMap = new Map<Id, Case>();
        for(Case caso : casos) {
            casoPorIdMap.put(caso.Id, caso);
        }

        return casoPorIdMap;
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Contract contratoFilho, Contrato_Pai__c contratoPai, Account conta, ParametrosProcesso parametros, SBQQ__Quote__c cotacao, SBQQ__QuoteLine__c linhaMulta, SBQQ__QuoteLine__c linhaParcela) {
        List<SBQQ__Subscription__c> assinaturas = subscriptionRepo.obterDoContratoFilho(contratoFilho.Id);

        if (isUltimaAssinaturaDoContratoFilho(assinaturas, assinatura)) {
            cancelarContratoFilho(contratoFilho);
        }

        if (isUltimaAssinaturaDoCliente()) {
            cancelarContratoPai(contratoPai);
            cancelarConta(conta);
        }

        cancelarAssinatura(assinatura, parametros);
        cancelarAtivos(assinatura);

        definirValoresNaLinhaDeMulta(cotacao, parametros, linhaMulta);
    }

    private void definirValoresNaLinhaDeMulta(SBQQ__Quote__c cotacao, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaMulta) {
        linhaMulta.SBQQ__NetPrice__c = parametros.totalMultas();
        linhaMulta.SBQQ__Quote__c = cotacao.Id;
        linhaMulta.SBQQ__Quantity__c = 1;
        linhaMulta.SBQQ__Number__c = 2;

        System.debug('listaAtualizacoesSalesforce definirValoresNaLinhaDeMulta cotacao: ' + cotacao.Id);
        System.debug('listaAtualizacoesSalesforce linhaMulta: ' + linhaMulta);
        this.listaAtualizacoesSalesforce.add(linhaMulta);
    }

    private Boolean isUltimaAssinaturaDoContratoFilho(List<SBQQ__Subscription__c> assinaturas, SBQQ__Subscription__c assinatura) {
        return assinaturas.size() == 1 && assinaturas[0].id == assinatura.Id || assinaturas.size() == this.parametrosDasAssinaturasEmCancelamento.size();
    }

    private void cancelarContratoFilho(Contract contratoFilho) {
        if(contratoFilho.Status == ContratoFilhoPickListsValues.CANCELADO) {
            return;
        }else{
            contratoFilho.Status = ContratoFilhoPickListsValues.CANCELADO;
            contratoFilho.Data_de_cancelamento__c = this.dataCancelamento;
        }
        System.debug('listaAtualizacoesSalesforce cancelarContratoFilho contratoFilho: ' + contratoFilho.Id);
        System.debug('listaAtualizacoesSalesforce contratoFilho: ' + contratoFilho);
        this.listaAtualizacoesSalesforce.add(contratoFilho);
    }

    private void cancelarContratoPai(Contrato_Pai__c contratoPai) {
        if(contratoPai.Status__c == ContratoPaiPickListsValues.CANCELADO) {
            return;
        }else{
            contratoPai.Status__c = ContratoPaiPickListsValues.CANCELADO;
            contratoPai.Data_Encerramento__c = Date.today();
        }
        System.debug('listaAtualizacoesSalesforce cancelarContratoPai contratoPai: ' + contratoPai.Id);
        System.debug('listaAtualizacoesSalesforce contratoPai: ' + contratoPai);
        this.listaAtualizacoesSalesforce.add(contratoPai);
    }

    private void cancelarConta(Account conta) {
        Account contaCancelamento = new Account(Id = conta.Id, Type = conta.Type);
        if(contaCancelamento.Type == AccountPickListsValues.EX_CLIENTE) {
            return;
        }else{
            contaCancelamento.Type = AccountPickListsValues.EX_CLIENTE;
        }
        System.debug('listaAtualizacoesSalesforce cancelarConta contaCancelamento: ' + contaCancelamento.Id);
        System.debug('listaAtualizacoesSalesforce contaCancelamento: ' + contaCancelamento);
        this.listaAtualizacoesSalesforce.add(contaCancelamento);
    }

    private void cancelarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {
        if(saldoFinalPositivo(parametros)) {
            assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_CREDITO;
        } else if(saldoFinalNegativo(parametros)) {
            assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_DEBITO;
        } else {
            assinatura.Status__c = SubscriptionPickListsValues.CANCELAMENTO_QUITADO;
        }
        assinatura.Motivo_do_cancelamento__c = parametros.motivoCancelamento;
        assinatura.Data_de_cancelamento__c = DateTime.now();
        assinatura.Multa__c = (parametros.multaAdesao + parametros.multaPermanenciaMinima + parametros.multaNaoCompensatoria);
        this.listaAssinaturas.add(assinatura);
    }

    private void cancelarAtivos(SBQQ__Subscription__c assinatura) {
        String[] assetsStatus = new String[] {AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL, AssetPickListsValues.EM_CONVERSAO};
        List<Asset> assets = this.assetRepo.obterPor(new String[]{assinatura.Id}, assetsStatus);

        for (Asset asset : assets) {
            asset.Status = AssetPickListsValues.CANCELADO;
            System.debug('listaAtualizacoesSalesforce cancelarAtivos assinatura: ' + assinatura.Id);
            System.debug('listaAtualizacoesSalesforce asset: ' + asset);
            this.listaAtualizacoesSalesforce.add(asset);
        }
    }

    private String obterTipoDeCancelamentoDoCasoInvoluntario() {
        if (saldoFinalPositivo()) { return SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO; }
        if (saldoFinalNegativo()) { return SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO; }

        return SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;
    }

    private void calcularValoresCasoInvoluntario() {
        // valores ja calculados anteriormente
        this.casoInvoluntario.Valor_Pago_Assinaturas_Canceladas__c = this.valorPago;
        this.casoInvoluntario.Saldo_Final__c = this.saldoFinal;
        this.casoInvoluntario.Valor_Total_Diarias_Utilizadas__c = this.valorTotalDiariasUtilizadas;
        this.casoInvoluntario.Cancelamento_Parcial_ou_Total__c = this.cancelamentoTotal ? CasePickListsValues.TOTAL : CasePickListsValues.PARCIAL;
        this.casoInvoluntario.Tipo_de_cancelamento__c = obterTipoDeCancelamentoDoCasoInvoluntario();

        this.casoInvoluntario.Multa_por_permanencia_minima__c = 0;
        this.casoInvoluntario.Multa_nao_compensatoria__c = 0;
        this.casoInvoluntario.Multa_de_Adesao__c = 0;
        this.casoInvoluntario.Debitos_pendentes__c = 0;
        this.casoInvoluntario.Assinaturas_Canceladas__c = '';

        for (SBQQ__Subscription__c assinatura : this.listaAssinaturas) {
            for (ParametrosProcesso parametro : this.parametrosDasAssinaturasEmCancelamento) {
                if (assinatura.Id == parametro.subscriptionId) {
                    this.casoInvoluntario.Multa_por_permanencia_minima__c += parametro.multaPermanenciaMinima;
                    this.casoInvoluntario.Multa_nao_compensatoria__c += parametro.multaNaoCompensatoria;
                    this.casoInvoluntario.Multa_de_Adesao__c += parametro.multaAdesao;
                    this.casoInvoluntario.Debitos_pendentes__c += parametro.debitosPendentes;
                }
            }
        }
    }

    private void atribuirCasoInvoluntarioNasAssinaturas() {
        for (SBQQ__Subscription__c assinatura : this.listaAssinaturas) {
            assinatura.Caso_de_cancelamento__c = this.casoInvoluntario.Id;
            this.listaAtualizacoesSalesforce.add(assinatura);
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
            parametroCarta.totalMultas = this.totalMultas;
            parametroCarta.valorDiariasUtilizadas = this.valorTotalDiariasUtilizadas;
    
            CartaDeCreditoFactory factory = new CartaDeCreditoFactory();
            Carta_de_Credito__c cartaDeCredito = factory.criarCartaDeCreditoParaCancelamentoCredito(parametroCarta);
            this.listaAtualizacoesSalesforce.add(cartaDeCredito);
        }
    }

    private void realizarOperacoesVindi(Account conta, Contrato_Pai__c contratoPai, Map<Id, SBQQ__Subscription__c> mapAssinaturas) {
        if (saldoFinalNegativo()) {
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
            casoInvoluntario.Valor_da_Fatura__c = this.saldoFinal;
        }

        if (isUltimaAssinaturaDoCliente()){
            this.assinaturaVindiCallout.deletarAssinatura(conta.Id_Assinatura_Vindi__c);
        }
        else {
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                SBQQ__Subscription__c assinatura = mapAssinaturas.get(parametros.subscriptionId);

                this.produtoAssinaturaVindiCallout.deletarProdutosNaAssinatura(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                if (assinaturaPossuiMultasEmAberto(parametros)) {
                    deletarMultasNaAssinaturaVindi(parametros);
                }
            }
        }
    }

    private Boolean assinaturaPossuiMultasEmAberto(ParametrosProcesso parametros) {
        return parametros.idsMultasEmAberto != null;
    }

    private void deletarMultasNaAssinaturaVindi(ParametrosProcesso parametros) {
        for(String idMultaEmAberto : parametros.idsMultasEmAberto) {
            this.produtoAssinaturaVindiCallout.deletarProdutosNaAssinatura(idMultaEmAberto);
        }
    }

    private void realizarOperacoesSAP(SBQQ__Subscription__c assinatura, Contract contratoFilho, Account acc, ParametrosProcesso parametros, SBQQ__QuoteLine__c linhaParcela, Case casoCancelamento, SBQQ__QuoteLine__c linhaMulta){
        PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(this.montarFiltro(acc.Id_SAP__c));

        if(temValorDeMulta(parametros)){
            gerarParcelaUnicaParaMulta(contratoFilho, assinatura, linhaMulta, parametros);
        }

        if(!pedidoResponse.clienteTemPedidoAberto()) {
            if(assinaturaPossuiDiariasUtilizadas(assinatura)){
                gerarParcelaUnicaParaDiariasUtilizadas(acc, assinatura, contratoFilho, new List<SBQQ__QuoteLine__c>{linhaParcela}, casoCancelamento, parametros);
            }
            cancelarAssinaturaSAP(assinatura, contratoFilho, parametros);
        }

        else{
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

        for(SBQQ__QuoteLine__c linha : linhasCotacao) {
            System.debug('listaAtualizacoesSalesforce gerarParcelaUnicaParaDiariasUtilizadas linhaCotacao: ' + linha);
            this.listaAtualizacoesSalesforce.add(linha);
        }
    }

    private Boolean temValorDeMulta(ParametrosProcesso parametros){
        return parametros.totalMultas() > 0;
    }

    private void gerarParcelaUnicaParaMulta(Contract contrato, SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta, ParametrosProcesso parametros) {
        Account conta = accRepo.obterPorId(contrato.AccountId);

        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosEntradaParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametrosEntradaParcelaSAP.conta = conta;
        parametrosEntradaParcelaSAP.contrato = contrato;
        parametrosEntradaParcelaSAP.log = this.log;
        parametrosEntradaParcelaSAP.token = this.token;
        parametrosEntradaParcelaSAP.totalMultas = parametros.totalMultas().setScale(2);
        parametrosEntradaParcelaSAP.linha = linhaMulta;
        parametrosEntradaParcelaSAP.assinatura = assinatura;
        parametrosEntradaParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;

        new GerarParcelaMultaSAPUseCase(parametrosEntradaParcelaSAP).iniciar();
    }

    public Boolean realizarOperacoesSAPviaAcaoManual(ParametrosProcesso parametros) {
        Case caso = caseRepo.obterPorId(parametros.casoId);

        SBQQ__Subscription__c assinatura = subscriptionRepo.obterPorId(caso.Assinatura__c);

        Contract contratoFilho = this.contractRepo.obterPor(assinatura.SBQQ__Contract__c);

        SBQQ__QuoteLine__c linhaCotacao = this.quoteLineRepo.obterPorId(assinatura.SBQQ__QuoteLine__c); //implementaçao para gerar Parcela

        Account conta = this.accRepo.obterPorId(caso.AccountId);

        PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(this.montarFiltro(conta.Id_SAP__c));

        if(!pedidoResponse.clienteTemPedidoAberto()) {
            if(assinaturaPossuiDiariasUtilizadas(assinatura)) {
                gerarParcelaUnicaParaDiariasUtilizadas(conta, assinatura, contratoFilho, new List<SBQQ__QuoteLine__c>{linhaCotacao}, caso, parametros);
            }
            this.cancelarAssinaturaSAP(assinatura, contratoFilho, parametros);

            this.quoteLineRepo.atualizar(linhaCotacao);

            return true;
        }

        return false;
    }

    private Boolean assinaturaPossuiDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasUtilizadas__c > 0 ;
    }

    private String montarFiltro(String idClienteSap){
        return '?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\'' + idClienteSap + '\'';
    }

    private void cancelarAssinaturaSAP(SBQQ__Subscription__c assinatura, contract contratoFilho, ParametrosProcesso parametros) {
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
        
        if(isUltimaAssinaturaDoCliente(parametros)){
            subscriptionStatus.Status = 'asTerminated';
            subscriptionStatus.U_CancMemo = 'Cancelamento a pedido';
            subscriptionStatus.TerminateDate = String.valueOf(Date.today());
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
        }
        else{
            subscriptionStatus.Status = 'asApproved';
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
        }
    }

    private void criarCasoSAP(Account acc, SBQQ__Subscription__c assinatura){
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = acc.id;
        protocolo.Contato__c = this.contactRepo.obterContatoPrincipalDa(acc).id;
        protocolo.Origem__c = CasePickListsValues.AUTOMACAO;
        //protocolo.Segmentacao_URA__c = CasePickListsValues.SAC;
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
    private Boolean isUltimaAssinaturaDoCliente(ParametrosProcesso parametros) {return parametros.numAssinaturasAtivas == 1;}

    private void atualizarTotaisAssinaturasCanceladas(List<ParametrosProcesso> parametros) {
        for (ParametrosProcesso param : parametros) {
            this.valorPago += param.valorPago;
            this.saldoFinal += param.saldoFinal;
            this.totalMultas += param.totalMultas();

            if (param.cancelamentoTotalOuParcial == 'Total') {
                this.cancelamentoTotal = true;
            }
        }
    }

    private Boolean saldoFinalPositivo() { return this.saldoFinal > 0; }
    private Boolean saldoFinalNegativo() { return this.saldoFinal < 0; }
    private Boolean isUltimaAssinaturaDoCliente() { return this.cancelamentoTotal; }

    public class ParametrosProcesso {
        public String subscriptionId;
        public String casoId;
        public Integer diariasUtilizadas;
        public Decimal multaNaoCompensatoria;
        public Decimal multaPermanenciaMinima = 0;
        public Decimal valorPago;
        public String motivoCancelamento;
        public Decimal saldoFinal;
        public Integer numAssinaturasAtivas;
        public Decimal multaAdesao = 0;
        public Decimal debitosPendentes;
        public List<String> idsMultasEmAberto;
        public String cancelamentoTotalOuParcial;

        public Decimal totalMultas() {
            return this.multaAdesao + this.multaNaoCompensatoria + this.multaPermanenciaMinima;
        }
    }
}
/**
 * Classe mãe utilizada para realizar os 2 tipos de cancelamentos que existem (voluntário e involuntário). 
 * Autor: Leonardo Barão
 * Data: 07/09/2023
 */
public abstract class CancelamentoAssinaturasAbstract {
    // Set principal que vai armazenar todos os records do SF que serão persistidos na base de dados
    protected Set<SObject> listaAtualizacoesSalesforce; 
    
    /* objetos de entrada */
    protected List<ParametrosProcesso> parametrosDasAssinaturasEmCancelamento;
    protected Case casoCancelamento;
    protected Id accountId;
    protected Log log;

    /* objetos globais */
    Contrato_Pai__c contratoPai;
    Carta_de_Credito__c cartaDeCredito;

    /* repositories */
    protected SubscriptionRepository subscriptionRepo;
    protected AssetRepository assetRepo;
    protected AccountRepository accRepo;
    protected CartaDeCreditoRepository cartaCreditoRepo;
    protected CaseRepository caseRepo;
    protected ProtocoloRepository protocoloRepo;
    protected ContratoPaiRepository contratoPaiRepo;
    protected ItemDeManutencaoRepository itemDeManutRepo;
    protected SObjectRepository sobjectRepo;
    protected ResgateRepository resgateRepo;
    
    /* variaveis globais */
    protected Datetime dataCancelamento;
    protected Boolean cancelouContratoPai;
    protected Decimal creditoParaRateio;
    protected Id protocoloId;

    /* variaveis totalizadoras */
    protected Decimal valorPago;
    protected Decimal saldoFinal;
    protected Decimal valorTotalDiariasUtilizadas;
    protected Decimal totalMultaNaoCompensatoria;
    protected Decimal totalDebitosPendentes;

    /* listas globais */ 
    protected List<SBQQ__Subscription__c> assinaturasAtivas;
    protected List<SBQQ__Subscription__c> listaAssinaturas;
    protected List<Item_de_manutencao__c> listaItemDeManut;
    protected List<Item_de_manutencao__c> listaItemDeManutAbater;
    protected List<SObject> eventList;
    
    /* maps globais */
    protected Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoAssinaturas;
    protected Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap;
<<<<<<< HEAD
=======
    protected Map<Id, Boolean> assinaturaFuturaEstaNaListaMap;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    public CancelamentoAssinaturasAbstract(List<ParametrosProcesso> parametros, Case casoCancelamento, Id accountId, Log log) {
        this.parametrosDasAssinaturasEmCancelamento = parametros;
        this.casoCancelamento = casoCancelamento;
        this.accountId = accountId;
        this.log = log;

        this.listaAtualizacoesSalesforce = new Set<SObject>();
        
        this.subscriptionRepo = new SubscriptionRepository();
        this.assetRepo = new AssetRepository();
        this.accRepo = new AccountRepository();
        this.cartaCreditoRepo = new CartaDeCreditoRepository();
        this.caseRepo = new CaseRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.sobjectRepo = new SObjectRepository();
        this.resgateRepo = new ResgateRepository();
        
        this.dataCancelamento = DateTime.now();
        this.valorPago = 0;
        this.saldoFinal = 0;
        this.valorTotalDiariasUtilizadas = 0;
        this.totalMultaNaoCompensatoria = 0;
        this.totalDebitosPendentes = 0;
        this.cancelouContratoPai = false;
        this.creditoParaRateio = 0;

        this.listaAssinaturas = new List<SBQQ__Subscription__c>();
        this.listaItemDeManut = new List<Item_de_manutencao__c>();
        this.listaItemDeManutAbater = new List<Item_de_manutencao__c>();
        this.eventList = new List<SObject>();

        this.contratoPai = this.contratoPaiRepo.obterPor(accountId);
        this.mapContratoFilhoAssinaturas = preencherMapaDeContratoFilhoTodasAssinaturasConta();
        this.assinaturaPorIdMap = preencherMapaDeAssinaturaPorId();
<<<<<<< HEAD
=======
        this.assinaturaFuturaEstaNaListaMap = new Map<Id, Boolean>();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    public void iniciar() {
        Savepoint sp = Database.setSavepoint();

        try {
            criarCasoDeCancelamento();
            SBQQ__Subscription__c assinatura;
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                if(!parametros.isBonificada){
                    parametros.multaNaoCompensatoria = parametros.multaNaoCompensatoria.setScale(2);
                    parametros.debitosPendentes = parametros.debitosPendentes.setScale(2);

                    CancelamentoAsync__e eventRow = new CancelamentoAsync__e();
                    eventRow.AssinaturaId__c = parametros.subscriptionId;
                    eventRow.CasoId__c = this.casoCancelamento.Id;
                    this.eventList.add(eventRow);

                    assinatura = this.assinaturaPorIdMap.get(parametros.subscriptionId);
                    this.listaAssinaturas.add(assinatura);

                    this.valorPago += parametros.valorPago;
                    this.valorTotalDiariasUtilizadas += valorDiariasUtilizadas(assinatura);
                    this.totalMultaNaoCompensatoria += parametros.multaNaoCompensatoria;
                    this.totalDebitosPendentes += parametros.debitosPendentes;
                }else{
                    assinatura = this.assinaturaPorIdMap.get(parametros.subscriptionId);
                }
                realizarOperacoesSalesforce(assinatura, parametros);
            }
    
            atualizarValoresCasoCancelamento();

            // Cancelamento por Desistencia (dentro dos 7 dias) -> não deve gerar carta de crédito. US8604
            if (deveCriarCartaDeCredito(this.casoCancelamento.Motivo_do_cancelamento__c)) {
                criarCartaDeCredito();
            }

            if (!this.listaItemDeManut.isEmpty()) {
                this.itemDeManutRepo.cadastrar(this.listaItemDeManut);
            }

            if (!this.listaItemDeManutAbater.isEmpty()) {
                this.itemDeManutRepo.cadastrar(this.listaItemDeManutAbater);
            }

            criarResgatesDeCredito();
    
            List<SObject> listaOrganizada = new List<SObject> (this.listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            this.sobjectRepo.cadastrarAtualizar(listaOrganizada);

            lancarEventoDePlataformaCancelAsync();
        } catch (Exception ex) {
            Database.rollback(sp);

            System.debug('Exception Msg CancelamentoAssinaturaAbstract ---> ' + ex.getMessage());
            System.debug('Exception StackTrace CancelamentoAssinaturaAbstract ---> ' + ex.getStackTraceString());
            
            this.log.excecaoSemSalvar(ex);
            this.log.setContaId(this.accountId);
            this.log.salvar();
        }
    }

    private void lancarEventoDePlataformaCancelAsync() {
        if (!this.eventList.isEmpty()) EventBus.publish(this.eventList);
    }

    private void criarItensDeManutencao(SBQQ__Subscription__c sub, ParametrosProcesso param) {
<<<<<<< HEAD
=======

        System.debug('[CancelamentoAssinaturasAbstract] > criarItensDeManutencao');
        System.debug('[CancelamentoAssinaturasAbstract] > sub: ' + sub);
        System.debug('[CancelamentoAssinaturasAbstract] > param: ' + param);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        if (sub.AssinaturaBonificada__c) return;
        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(sub, this.casoCancelamento);
        if (param.valorPago > 0)
            this.listaItemDeManut.add(factoryItem.definirItemValoresPagos(param.valorPago, param.ciclosPagos, null, null));
        if (param.multaNaoCompensatoria + param.debitosPendentes > 0)
            this.listaItemDeManutAbater.add(factoryItem.definirItemDeMultaDeCancelamento(param.multaNaoCompensatoria + param.debitosPendentes));
        if (assinaturaPossuiDiariasUtilizadas(sub)){
<<<<<<< HEAD
            this.listaItemDeManutAbater.add(factoryItem.definirItemDeDiariasUtilizadas(sub.DiariasUtilizadas__c.intValue(), sub.SBQQ__NetPrice__c, param.cicloAtual, param.ciclosTotais));
            Item_de_manutencao__c itemDeEstornoDiariasUtilizadas = factoryItem.definirItemDeEstornoDeDiariasUtilizadas(sub.DiariasUtilizadas__c.intValue(), sub.SBQQ__NetPrice__c, param.cicloAtual, param.ciclosTotais);
=======

            System.debug('[CancelamentoAssinaturasAbstract] > ENTROU NO IF POSSUI DIARIAS UTILIZADAS');

            this.listaItemDeManutAbater.add(factoryItem.definirItemDeDiariasUtilizadas(sub.DiariasUtilizadas__c.intValue(), sub.SBQQ__NetPrice__c, param.cicloAtual, param.ciclosTotais));
            Item_de_manutencao__c itemDeEstornoDiariasUtilizadas = factoryItem.definirItemDeEstornoDeDiariasUtilizadas(sub.DiariasUtilizadas__c.intValue(), sub.SBQQ__NetPrice__c, param.cicloAtual, param.ciclosTotais);

            System.debug('[CancelamentoAssinaturasAbstract] > itemDeEstornoDiariasUtilizadas: ' + itemDeEstornoDiariasUtilizadas);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            if(itemDeEstornoDiariasUtilizadas.ValorTotal__c > 0)
                this.listaItemDeManut.add(itemDeEstornoDiariasUtilizadas);
        }
        if (assinaturaPossuiDiariasNaoUtilizadas(sub))
            this.listaItemDeManut.add(factoryItem.definirItemDeDiariasNaoUtilizadas(sub.DiariasNaoUtilizadas__c.intValue(), sub.SBQQ__NetPrice__c, param.cicloAtual, param.ciclosTotais));
    }

    private Boolean deveCriarCartaDeCredito(String motivo){
        return !(motivo == CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS);
    }

    private void atualizarValoresCasoCancelamento() {
        this.saldoFinal = this.valorPago - (this.valorTotalDiariasUtilizadas - this.totalMultaNaoCompensatoria - this.totalDebitosPendentes);

        this.casoCancelamento.Valor_Pago_Assinaturas_Canceladas__c = this.valorPago;
        this.casoCancelamento.Saldo_Final__c = this.saldoFinal;
        this.casoCancelamento.Valor_Total_Diarias_Utilizadas__c = this.valorTotalDiariasUtilizadas;
        this.casoCancelamento.Multa_nao_compensatoria__c = this.totalMultaNaoCompensatoria;
        this.casoCancelamento.Debitos_pendentes__c = this.totalDebitosPendentes;
        this.casoCancelamento.Cancelamento_Parcial_ou_Total__c = estaOcorrendoUmCancelamentoTotal() ? CasePickListsValues.TOTAL : CasePickListsValues.PARCIAL;
        this.casoCancelamento.Tipo_de_cancelamento__c = obterTipoDeCancelamentoDoCaso();
        this.casoCancelamento.Motivo_do_cancelamento__c = this.parametrosDasAssinaturasEmCancelamento[0].motivoCancelamento;
        this.casoCancelamento.Status = CasePickListsValues.FINALIZADO;
        this.listaAtualizacoesSalesforce.add(this.casoCancelamento);
    }

    private Protocolo__c criarProtocolo() {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = this.accountId;
        protocolo.Origem__c = 'Automação';
        protocolo.Contato__c = this.casoCancelamento.ContactId;
        this.protocoloRepo.cadastrar(protocolo);
        this.protocoloId = protocolo.Id;
        return protocolo;
    }

    private void criarCasoDeCancelamento() {
        if (this.casoCancelamento.Id == null) { // cancelamento involuntário
            this.casoCancelamento.Protocolo__c = criarProtocolo().Id;
            this.caseRepo.cadastrar(this.casoCancelamento);
        }
    }

    private void criarCartaDeCredito() {
        if (this.valorPago > 0) {
            CartaDeCreditoFactory.Parametros parametroCarta = new CartaDeCreditoFactory.Parametros();
            parametroCarta.caso = this.casoCancelamento;
            parametroCarta.credito = this.valorPago;
            this.cartaDeCredito = new CartaDeCreditoFactory(parametroCarta).criarCartaDeCreditoParaCancelamento();
            this.cartaCreditoRepo.cadastrar(this.cartaDeCredito);
            
            // relaciona carta de crédito criada ao item de manutenção de valores pagos
            for (Item_de_manutencao__c im : this.listaItemDeManut) {
                if (im.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS) im.CartaDeCredito__c = this.cartaDeCredito.Id;
            }

            publicarEventoGerarPDFCartaDeCredito(this.cartaDeCredito.Id);
        }
    }

    private void publicarEventoGerarPDFCartaDeCredito(Id cartaDeCreditoId) {
        Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
        event.Carta_de_credito_ID__c = cartaDeCreditoId;
        this.eventList.add(event);
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c sub, ParametrosProcesso parametros) {
        List<SBQQ__Subscription__c> assinaturas = this.mapContratoFilhoAssinaturas.get(sub.SBQQ__Contract__r.Id);

        criarItensDeManutencao(sub, parametros);
        cancelarAssinatura(sub, parametros);
        cancelarOuExpirarAtivos(sub, sub.AssinaturaBonificada__c);

        if (assinaturaOriundaDeRenovacao(sub)) {
            expirarAssinaturaProrrogada(sub);
        }

        if(possuiAssinaturaFutura(sub)){
            cancelarAssinaturaFutura(sub, parametros);
        }


        if (isUltimaAssinaturaDoContratoFilho(assinaturas)) {
            cancelarContratoFilho(sub);
        }

        if (!this.cancelouContratoPai && estaOcorrendoUmCancelamentoTotal()) {
            this.cancelouContratoPai = true;
            cancelarContratoPai();
            cancelarConta(sub);
        }
    }

    private Boolean possuiAssinaturaFutura(SBQQ__Subscription__c sub){
        return sub.AssinaturaFutura__c != null;
    }
    
    private Boolean assinaturaOriundaDeRenovacao(SBQQ__Subscription__c sub){
        return sub.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c != null; 
    }

    private void cancelarAssinaturaFutura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {
<<<<<<< HEAD
=======

        if(this.assinaturaFuturaEstaNaListaMap.containsKey(assinatura.AssinaturaFutura__c)) return;

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        SBQQ__Subscription__c assinaturaFutura = new SBQQ__Subscription__c(
            Id = assinatura.AssinaturaFutura__c, 
            Status__c = SubscriptionPickListsValues.CANCELAMENTO_QUITADO,
            Motivo_do_cancelamento__c = parametros.motivoCancelamento,
            Data_de_cancelamento__c = DateTime.now(),
            Caso_de_cancelamento__c = this.casoCancelamento.Id
        );
        this.listaAtualizacoesSalesforce.add(assinaturaFutura);
<<<<<<< HEAD
=======
        this.assinaturaFuturaEstaNaListaMap.put(assinatura.AssinaturaFutura__c, true);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        cancelarOuExpirarAtivos(assinaturaFutura, false);
        verificarSeExistemAtivosReservados(assinaturaFutura);
    }

    private void verificarSeExistemAtivosReservados(SBQQ__Subscription__c assinatura){
        String[] assetsStatus = new String[] {AssetPickListsValues.RESERVADO};
        List<Asset> assets = this.assetRepo.obterPor(new String[] { assinatura.Id }, assetsStatus);

        if(assets.size() > 0){
            Map<Id,String> resgateMap = new Map<Id,String>();
            for (Asset ativo : assets) {
                if(resgateMap.containsKey(ativo.Resgate__c)) continue;
                String resgate = 'Reserva [' + ativo.Resgate__r.Name + '] - Id [' + ativo.Resgate__c + ']';
                resgateMap.put(ativo.Resgate__c, resgate);
            }
            criarCasoDeCancelamentoDeReserva(assets[0].AccountId, resgateMap);
        }
    }

    public void criarCasoDeCancelamentoDeReserva(Id contaId, Map<Id,String> resgateMap) {

        Id filaId = new FilaRepository().obterFila('Fila Cobrança', 'Case').QueueId;
        Administracao_de_Assuntos__c assunto = new AdministracaodeAssuntosRepository().obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA_INADIMPLENTE);
        Id resgateId = new List<Id>(resgateMap.keySet())[0];
        String descricao = String.join(new List<String>(resgateMap.values()), ' | ');

        Case casoCancelamentoDeReserva = new Case();
             casoCancelamentoDeReserva.Status                  = CasePickListsValues.NOVO;
             casoCancelamentoDeReserva.Origin                  = CasePickListsValues.AUTOMATICO;
             casoCancelamentoDeReserva.Tipo_de_atendimento__c  = CasePickListsValues.ATIVO;
             casoCancelamentoDeReserva.Categoria__c            = CasePickListsValues.AUTOMATICO;
             casoCancelamentoDeReserva.RecordTypeId            = CasoTipoDeRegistro.COBRANCA;
             casoCancelamentoDeReserva.Assunto__c              = assunto.Id;
             casoCancelamentoDeReserva.AccountId               = contaId;
             casoCancelamentoDeReserva.OwnerId                 = filaId;
             casoCancelamentoDeReserva.Resgate__c              = resgateId;
             casoCancelamentoDeReserva.Protocolo__c            = this.protocoloId;
             casoCancelamentoDeReserva.Description             = 'Reserva(s) utilizando ativos de uma Assinatura Futura Cancelada, é necessário as devidas tratativas: ' + descricao;
        
        this.caseRepo.cadastrar(casoCancelamentoDeReserva);
    }

    private void expirarAssinaturaProrrogada(SBQQ__Subscription__c assinatura) {
        SBQQ__Subscription__c assinaturaProrrogada = new SBQQ__Subscription__c(
            Id = assinatura.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c, 
            Status__c = SubscriptionPickListsValues.EXPIRADO
        );
        this.listaAtualizacoesSalesforce.add(assinaturaProrrogada);
        cancelarOuExpirarAtivos(assinaturaProrrogada, true);
    }

    private void cancelarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametros) {
        
        for (SBQQ__Subscription__c assinaturaCancelada : this.listaAssinaturas) {
            if (assinaturaCancelada.Id == assinatura.Id) {
                String statusAssinatura = obterStatusAssinaturaCancelada(parametros);
                assinaturaCancelada.Status__c = statusAssinatura;
                assinaturaCancelada.Motivo_do_cancelamento__c = parametros.motivoCancelamento;
                assinaturaCancelada.Data_de_cancelamento__c = DateTime.now();
                assinaturaCancelada.Multa__c = parametros.multaNaoCompensatoria + parametros.debitosPendentes;
                assinaturaCancelada.Caso_de_cancelamento__c = this.casoCancelamento.Id;
                this.listaAtualizacoesSalesforce.add(assinaturaCancelada);
                break;
            }
        }
    }

    protected abstract String obterStatusAssinaturaCancelada(ParametrosProcesso parametros);

    protected abstract String obterTipoDeCancelamentoDoCaso();

    private void cancelarOuExpirarAtivos(SBQQ__Subscription__c sub, Boolean expirar) {
        String[] assetsStatus = new String[] {
            AssetPickListsValues.DISPONIVEL, 
            AssetPickListsValues.INDISPONIVEL, 
            AssetPickListsValues.EM_PROCESSAMENTO, 
            AssetPickListsValues.EM_CONVERSAO
        };
        List<Asset> assets = this.assetRepo.obterPor(new String[] { sub.Id }, assetsStatus);

        for (Asset asset : assets) {
            asset.Status = expirar ? AssetPickListsValues.EXPIRADO : AssetPickListsValues.CANCELADO;
            this.listaAtualizacoesSalesforce.add(asset);
        }
    }

    private void cancelarContratoFilho(SBQQ__Subscription__c sub) {
        if (sub.SBQQ__Contract__r.Status != ContratoFilhoPickListsValues.CANCELADO) {
            Contract contratoFilho = new Contract(
                Id = sub.SBQQ__Contract__c,
                Status = ContratoFilhoPickListsValues.CANCELADO,
                Data_de_cancelamento__c = this.dataCancelamento
            );
            this.listaAtualizacoesSalesforce.add(contratoFilho);
        }
    }

    private void cancelarContratoPai() {
        if (this.contratoPai.Status__c != ContratoPaiPickListsValues.CANCELADO) {
            this.contratoPai.Status__c = ContratoPaiPickListsValues.CANCELADO;
            this.contratoPai.Data_Encerramento__c = Date.today();
            this.listaAtualizacoesSalesforce.add(this.contratoPai);
        }
    }

    private void cancelarConta(SBQQ__Subscription__c sub) {
        Account contaCancelamento = new Account(Id = this.accountId, Type = sub.SBQQ__Account__r.Type);
        if (contaCancelamento.Type != AccountPickListsValues.EX_CLIENTE) {
            contaCancelamento.Type = AccountPickListsValues.EX_CLIENTE;
            this.listaAtualizacoesSalesforce.add(contaCancelamento);
        }
    }

    private void criarResgatesDeCredito() {
        if (!this.listaItemDeManutAbater.isEmpty() && this.cartaDeCredito?.Id != null) {
            // cria o resgate de consumo de credito para vincular aos resgates de credito
            Resgate__c resgateCancelamento = new Resgate__c();
            resgateCancelamento = new ResgateFactory().criarResgate(this.cartaDeCredito, ResgateTipoDeRegistro.CONSUMO_CREDITO);
            this.resgateRepo.cadastrar(resgateCancelamento);

            this.creditoParaRateio = this.valorPago;

            for (Item_de_manutencao__c itemManut : this.listaItemDeManutAbater) {
                if (this.creditoParaRateio == 0) {
                    itemManut.ValorLiquido__c = itemManut.ValorTotal__c;
                    this.listaAtualizacoesSalesforce.add(itemManut);
                    continue;
                }

                Decimal valorResgatado = 0;
                if (this.creditoParaRateio - itemManut.ValorTotal__c >= 0) {
                    this.creditoParaRateio -= itemManut.ValorTotal__c;
                    valorResgatado = itemManut.ValorTotal__c;
                } else {
                    valorResgatado = this.creditoParaRateio;
                    this.creditoParaRateio = 0;
                }

                Id recordTypeIdRc = itemManut.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA ? ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA_CANCELAMENTO : ResgateDeCreditoTipoDeRegistro.ABATIMENTO_DIARIAS_UTILIZADAS;
                Resgate_de_Credito__c rc = gerarResgateCredito(recordTypeIdRc, this.cartaDeCredito.Id, resgateCancelamento.Id, this.casoCancelamento.AccountId, itemManut.Id, valorResgatado);
                this.listaAtualizacoesSalesforce.add(rc);

                itemManut.ValorLiquido__c = itemManut.ValorTotal__c - valorResgatado;
                this.listaAtualizacoesSalesforce.add(itemManut);
            }
        }
    }

    private Resgate_de_Credito__c gerarResgateCredito(Id tipoDeRegistroId, Id cartaCreditoId, Id resgateId, Id contaId, Id itemDeManutencaoId, Decimal valor) {
        return new Resgate_de_Credito__c(
            RecordTypeId = tipoDeRegistroId,
            Carta_de_credito__c = cartaCreditoId,
            Resgate__c = resgateId,
            Conta__c = contaId,
            ItemDeManutencao__c = itemDeManutencaoId,
            Valor_resgatado__c = valor
        );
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

    private Boolean assinaturaPossuiDiariasNaoUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasNaoUtilizadas__c > 0;
    }

    private Boolean temValorDeMulta(ParametrosProcesso parametros){
        return (parametros.multaNaoCompensatoria + parametros.debitosPendentes) > 0;
    }

    private Boolean temValorPago(ParametrosProcesso parametros) {
        return parametros.valorPago > 0;
    }

    private Map<Id, List<SBQQ__Subscription__c>> preencherMapaDeContratoFilhoTodasAssinaturasConta() {
        Map<Id, List<SBQQ__Subscription__c>> mapContratoFilhoTodasAssinaturas = new Map<Id, List<SBQQ__Subscription__c>>();
        this.assinaturasAtivas = this.subscriptionRepo.obterAssinaturasParaCancelamentoPor(new List<Id> { this.accountId });

        for (SBQQ__Subscription__c assinatura : this.assinaturasAtivas) {
            if (mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c) == null) {
                mapContratoFilhoTodasAssinaturas.put(assinatura.SBQQ__Contract__c, new List<SBQQ__Subscription__c> { assinatura });
            } else {
                mapContratoFilhoTodasAssinaturas.get(assinatura.SBQQ__Contract__c).add(assinatura);
            }
        }

        return mapContratoFilhoTodasAssinaturas;
    }

    private Map<Id, SBQQ__Subscription__c> preencherMapaDeAssinaturaPorId() {
        List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPorId(obterIdsDeAssinaturas());

        Map<Id, SBQQ__Subscription__c> assinaturaPorIdMap = new Map<Id, SBQQ__Subscription__c>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            assinaturaPorIdMap.put(assinatura.Id, assinatura);
        }
        return assinaturaPorIdMap;
    }

    private Set<Id> obterIdsDeAssinaturas() {
        Set<Id> assinaturasIds = new Set<Id>();
        for(ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
            assinaturasIds.add(parametros.subscriptionId);
        }
        return assinaturasIds;
    }

    protected Boolean estaOcorrendoUmCancelamentoTotal() {
        return this.assinaturaPorIdMap.size() == this.assinaturasAtivas.size();
    }

    private Decimal valorDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasUtilizadas__c * assinatura.SBQQ__NetPrice__c;
    }

    public class ParametrosProcesso {
        public String subscriptionId;
        public Decimal multaNaoCompensatoria;
        public Decimal valorPago;
        public Integer ciclosPagos;
        public String motivoCancelamento;
        public Decimal saldoFinal;
        public Decimal debitosPendentes;
        public Integer cicloAtual;
        public Integer ciclosTotais;
        public Boolean isBonificada = false;
    }
}
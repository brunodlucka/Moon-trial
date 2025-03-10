/**
 * UseCase chamada pela trigger de Cotação. 
 * Essa UseCase tem a finalidade de aprovar uma cotação de Downgrade para disparar as integrações com o SAP e Vindi. 
 * No final do processo, os objetos são persistidos no SF.
 * Autor: Leonardo Barão
 * Data: 01/04/2024
 */
public class AprovarCotacaoDowngradeUseCase {
    public Map<Id, SBQQ__Quote__c> oldRecordMap;
    public List<SBQQ__Quote__c> newRecordList;

    QuoteLineRepository quoteLineRepo;

    public AprovarCotacaoDowngradeUseCase(Map<Id, SBQQ__Quote__c> oldRecordMap, List<SBQQ__Quote__c> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
        this.quoteLineRepo = new QuoteLineRepository();
    }

    public void executar() {
        for (SBQQ__Quote__c quote : newRecordList) {
            if (precisaAprovarCotacaoDeDowngrade(quote)) {
                System.debug('Aprovou...');
                publicarEventoAprovarCotacao(quote.Id);
                continue;
            }

            if (aprovouCotacaoDeDowngrade(quote)) {
                realizarDowngradeAsync(quote.Id);
            }
        }
    }

    @future(callout=true)
    public static void realizarDowngradeAsync(Id quoteId) {
        new RealizarDowngrade(quoteId).iniciar();
    }

    private Boolean aprovouCotacaoDeDowngrade(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.APROVADA && 
                quote.SBQQ__Type__c == QuotePickListsValues.DOWNGRADE &&
                this.oldRecordMap.get(quote.Id).SBQQ__Status__c == QuotePickListsValues.DRAFT;               
    }

    private Boolean precisaAprovarCotacaoDeDowngrade(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.DRAFT &&
                quote.SBQQ__Type__c == QuotePickListsValues.DOWNGRADE &&
                quote.SBQQ__NetAmount__c > 0 && !quote.SBQQ__Uncalculated__c;
    }

    private void publicarEventoAprovarCotacao(Id cotacaoId) {
        Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
        event.Cotacao_ID__c = cotacaoId;
        EventBus.publish(event);
    }

    public class RealizarDowngrade {
        Id quoteId;
        Log log;

        SBQQ__Subscription__c assinaturaAtual;
        SBQQ__Subscription__c assinaturaDowngrade;

        SBQQ__QuoteLine__c quoteLineDowngrade;
        SBQQ__QuoteLine__c quoteLineAtual;
        
        Case casoDowngrade;

        List<Item_de_manutencao__c> itensDescontoRetencao;
        List<Item_de_manutencao__c> itensDeManutencao;
        Item_de_manutencao__c itemDeManutencaoMulta;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;
        Item_de_manutencao__c itemDeManutencaoValoresPagos;
        Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;
        
        Carta_de_Credito__c cartaDeCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito;

        CaseRepository caseRepo;
        QuoteLineRepository quoteLineRepo;
        SubscriptionRepository subRepo;
        ItemDeManutencaoRepository itemDeManutRepo;
        CartaDeCreditoRepository cartaDeCreditoRepo;
        ResgateDeCreditoRepository resgateDeCreditoRepo;

        public RealizarDowngrade(Id quoteId) {
            this.quoteId = quoteId;
            this.log = new Log();
            this.caseRepo = new CaseRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.subRepo = new SubscriptionRepository();
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
            this.resgateDeCreditoRepo = new ResgateDeCreditoRepository();
            this.itensDeManutencao = new List<Item_de_manutencao__c>();
        }

        public void iniciar() {
            try {
                obterObjetos();
                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            } catch (Exception e) {
                System.debug('Exception AprovarCotacaoDowngradeUseCase >>> ' + e.getMessage());
                System.debug(e.getStackTraceString());
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.assinaturaAtual.SBQQ__Account__c);
                this.log.salvar();
            }
        }  

        private void obterObjetos() {
            List<SBQQ__QuoteLine__c> quoteLines = this.quoteLineRepo.obterPorCotacao(new List<String> { this.quoteId });

            for (SBQQ__QuoteLine__c qL : quoteLines) {
                if (qL.SBQQ__Number__c == 1) this.quoteLineDowngrade = qL;
                if (qL.SBQQ__Number__c == 2) this.quoteLineAtual = qL;

                if (this.quoteLineAtual != null && this.quoteLineDowngrade != null) { break; }
            }

            this.assinaturaDowngrade = this.subRepo.obterPorCotacao(this.quoteId);
            this.casoDowngrade = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(this.assinaturaDowngrade.Id);
            this.assinaturaAtual = this.subRepo.obterPorId(this.casoDowngrade.Assinatura__c);

            // preenche os itens de manutenção vinculados ao caso de downgrade
            List<Item_de_manutencao__c> itensManut = this.itemDeManutRepo.obterItensDeManutencaoPorCaso(this.casoDowngrade.Id);
            for (Item_de_manutencao__c item : itensManut) {
                if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA) 
                    this.itemDeManutencaoMulta = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS) 
                    this.itemDeManutencaoValoresPagos = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA) 
                    this.itemDeManutencaoAbatimentoMulta = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS)
                    this.itemDeManutencaoDiariasReduzidas = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE) {
                    if (item.Assinatura__c == this.assinaturaAtual.Id) 
                        this.itemDeManutencaoAbatimentoMensalProdutoAtual = item;
                    else if (item.Assinatura__c == this.assinaturaDowngrade.Id) 
                        this.itemDeManutencaoAbatimentoMensalProdutoNovo = item;
                }
            }

            // preenche carta de credito e resgates de credito
            if (this.itemDeManutencaoValoresPagos?.CartaDeCredito__c != null) {
                this.cartaDeCredito = this.cartaDeCreditoRepo.obterPorId(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
                this.resgatesDeCredito = this.resgateDeCreditoRepo.obterResgatesDeCreditoParaReconciliacao(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
            }       
        }

        private void realizarOperacoesVindi() {
            new DowngradeAssinaturaVindiUseCase(
                this.assinaturaAtual,
                this.quoteLineDowngrade,
                this.itemDeManutencaoMulta,
                this.itemDeManutencaoAbatimentoMensalProdutoAtual,
                this.itemDeManutencaoAbatimentoMensalProdutoNovo,
                this.itemDeManutencaoAbatimentoMulta,
                this.log).executar();
        }

        private void realizarOperacoesSAP() {
            DowngradeAssinaturaSAPUseCase useCaseSAP = new DowngradeAssinaturaSAPUseCase(
                this.assinaturaAtual, 
                this.assinaturaDowngrade,
                this.quoteLineAtual, 
                this.quoteLineDowngrade,
                this.itemDeManutencaoMulta,
                this.itemDeManutencaoValoresPagos,
                this.itemDeManutencaoDiariasReduzidas,
                this.cartaDeCredito,
                this.resgatesDeCredito, 
                this.log);
            useCaseSAP.executar();

            this.itensDescontoRetencao = useCaseSAP.obterItensDescontoRetencao();
        }

        private void realizarOperacoesSalesforce() {
            cancelarDiariasAssinaturaAtual();
            persistirAtualizacaoObjetos();
        }

        private void cancelarDiariasAssinaturaAtual() {
            if (this.casoDowngrade.DiariasAlteradas__c > 0) {
                AssetRepository assetRepo = new AssetRepository();
                List<Asset> ativosParaCancelamento = new List<Asset>();
                List<Asset> ativosDaAssinatura = assetRepo.obterDisponiveisEIndisponiveisPorAssinatura(this.assinaturaAtual.Id);

                for (Integer i = 0; i < this.casoDowngrade.DiariasAlteradas__c; i++) {
                    Asset ativo = new Asset();
                    ativo.Id = ativosDaAssinatura[i].Id;
                    ativo.Status = AssetPickListsValues.CANCELADO_POR_DOWNGRADE;
                    ativo.Manutencao_temporaria__c = this.assinaturaAtual.SBQQ__RenewalQuantity__c > 0 ? true : false;
                    ativosParaCancelamento.add(ativo);
                }

                if (!ativosParaCancelamento.isEmpty()) {
                    assetRepo.atualizar(ativosParaCancelamento);
                }
            }
        }

        private void persistirAtualizacaoObjetos() {
            // atualiza a carta de crédito e os resgates e crédito que foram integrados
            if (this.cartaDeCredito != null) {
                this.cartaDeCreditoRepo.atualizar(this.cartaDeCredito);

                if (this.resgatesDeCredito != null && !this.resgatesDeCredito.isEmpty()) {
                    for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                        if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL) resCredito.QuoteLine__c = this.quoteLineAtual.Id;
                        else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO) resCredito.QuoteLine__c = this.quoteLineDowngrade.Id;
                        else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA) resCredito.ItemDeManutencao__c = this.itemDeManutencaoMulta.Id;
                    }

                    this.resgateDeCreditoRepo.atualizar(this.resgatesDeCredito);
                }
            }

            // atualiza as linhas de cotação com os IDs dos novos parcelões
            List<SBQQ__QuoteLine__c> linhasUpdate = new List<SBQQ__QuoteLine__c>();
            linhasUpdate.add(this.quoteLineDowngrade);
            this.quoteLineRepo.atualizar(linhasUpdate);

            // atualiza os itens de manutenção com seus respectivos IDs da Vindi e SAP
            if (this.itemDeManutencaoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoMulta);
            if (this.itemDeManutencaoAbatimentoMensalProdutoAtual != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalProdutoAtual);
            if (this.itemDeManutencaoAbatimentoMensalProdutoNovo != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalProdutoNovo);
            if (this.itemDeManutencaoAbatimentoMulta != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMulta);
            if (this.itemDeManutencaoDiariasReduzidas != null) this.itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);
            if (!this.itensDeManutencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDeManutencao);
            if (!this.itensDescontoRetencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDescontoRetencao);
        }
    }
}
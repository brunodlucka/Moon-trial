/**
 * UseCase para realizar as integrações com Vindi e SAP de forma assincrona (evento de plataforma UpgradeAsync).
 * No final das integrações os objetos no SF são persistidos com seus respectivos IDs.
 * Autor: Leonardo Barão
 * Data: 03/02/2025
 */
public class FinalizarUpgradePlanoUseCase {

    @future(callout=true) 
    public static void executarAsync(Id assinaturaAtualId, Id assinaturaNovaId, Id casoId) {
        new FinalizarUpgradePlano(assinaturaAtualId, assinaturaNovaId, casoId).executar();
    }

    public class FinalizarUpgradePlano {
        SBQQ__Subscription__c assinaturaAtual;
        SBQQ__Subscription__c assinaturaNova;
        SBQQ__QuoteLine__c quoteLineAtual;
        SBQQ__QuoteLine__c quoteLineUpgrade;
        Case casoUpgrade;
        
        List<Item_de_manutencao__c> itensDescontoRetencao;
        List<Item_de_manutencao__c> itensDeManutencao;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalAtual;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalNovo;
        Item_de_manutencao__c itemDeManutencaoValoresPagos;
        Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;

        Carta_de_Credito__c cartaDeCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito;

        Log log;

        CaseRepository caseRepo;
        ItemDeManutencaoRepository itemDeManutRepo;
        CartaDeCreditoRepository cartaCreditoRepo;
        ResgateDeCreditoRepository resgateCreditoRepo;
        QuoteLineRepository quoteLineRepo;
        SubscriptionRepository subRepo;

        public FinalizarUpgradePlano(Id assinaturaAtualId, Id assinaturaNovaId, Id casoId) {
            this.log = new Log();
            this.caseRepo = new CaseRepository();
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.cartaCreditoRepo = new CartaDeCreditoRepository();
            this.resgateCreditoRepo = new ResgateDeCreditoRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.subRepo = new SubscriptionRepository();

            this.assinaturaAtual = this.subRepo.obterPorId(assinaturaAtualId);
            this.assinaturaNova = this.subRepo.obterPorId(assinaturaNovaId);
            this.casoUpgrade = this.caseRepo.obterPorId(casoId);
            this.quoteLineAtual = this.assinaturaAtual.SBQQ__QuoteLine__r;
            this.quoteLineUpgrade = this.assinaturaNova.SBQQ__QuoteLine__r;

            this.itensDeManutencao = new List<Item_de_manutencao__c>();

            // preenche os itens de manutenção vinculados ao caso de upgrade
            List<Item_de_manutencao__c> itensManut = this.itemDeManutRepo.obterItensDeManutencaoPorCaso(casoId);
            for (Item_de_manutencao__c item : itensManut) {
                if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS) 
                    this.itemDeManutencaoValoresPagos = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS)
                    this.itemDeManutencaoDiariasReduzidas = item;
                else if (item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE) {
                    if (item.Assinatura__c == this.assinaturaAtual.Id) 
                        this.itemDeManutencaoAbatimentoMensalAtual = item;
                    else if (item.Assinatura__c == this.assinaturaNova.Id) 
                        this.itemDeManutencaoAbatimentoMensalNovo = item;
                }
            }

            // preenche carta de credito e resgates de credito
            if (this.itemDeManutencaoValoresPagos?.CartaDeCredito__c != null) {
                this.cartaDeCredito = this.cartaCreditoRepo.obterPorId(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
                this.resgatesDeCredito = this.resgateCreditoRepo.obterResgatesDeCreditoParaReconciliacao(this.itemDeManutencaoValoresPagos.CartaDeCredito__c);
            }      
        }

        public void executar() {
            try {
                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            } catch (Exception ex) {
                System.debug('Exception >>> FinalizarUpgradePlanoUseCase >>> ' + ex.getMessage());
                System.debug(ex.getStackTraceString());
            } finally {
                this.log.setContaId(this.assinaturaNova.SBQQ__Account__c);
                this.log.salvar();
            }
        }

        private void realizarOperacoesVindi() {
            new UpgradeAssinaturaVindiUseCase(this.assinaturaAtual, this.quoteLineUpgrade, 
                                              this.itemDeManutencaoAbatimentoMensalAtual, 
                                              this.itemDeManutencaoAbatimentoMensalNovo, this.log).executar();
        }

        private void realizarOperacoesSAP() {
            UpgradeAssinaturaSAPUseCase useCaseSAP = new UpgradeAssinaturaSAPUseCase(
                this.assinaturaAtual, 
                this.assinaturaNova, 
                this.quoteLineAtual, 
                this.quoteLineUpgrade, 
                this.itemDeManutencaoValoresPagos, 
                this.itemDeManutencaoDiariasReduzidas,
                this.cartaDeCredito, 
                this.resgatesDeCredito, 
                this.log);
            useCaseSAP.executar();

            this.itensDescontoRetencao = useCaseSAP.obterItensDescontoRetencao();
        }

        private void realizarOperacoesSalesforce() {
            // atualiza a carta de crédito e os resgates e crédito que foram integrados
            if (this.cartaDeCredito != null) {
                this.cartaCreditoRepo.atualizar(this.cartaDeCredito);

                if (this.resgatesDeCredito != null && !this.resgatesDeCredito.isEmpty()) {
                    for (Resgate_de_Credito__c resCredito : this.resgatesDeCredito) {
                        if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL) resCredito.QuoteLine__c = this.quoteLineAtual.Id;
                        else if (resCredito.RecordTypeId == ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO) resCredito.QuoteLine__c = this.quoteLineUpgrade.Id;
                    }

                    this.resgateCreditoRepo.atualizar(this.resgatesDeCredito);
                }
            }

            // atualiza as linhas de cotação com os IDs dos novos parcelões
            List<SBQQ__QuoteLine__c> linhasUpdate = new List<SBQQ__QuoteLine__c>();
            linhasUpdate.add(this.quoteLineUpgrade);
            this.quoteLineRepo.atualizar(linhasUpdate);

            // atualiza os itens de manutenção de abatimento
            if (this.itemDeManutencaoAbatimentoMensalAtual != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalAtual);
            if (this.itemDeManutencaoAbatimentoMensalNovo != null) this.itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalNovo);
            if (this.itemDeManutencaoDiariasReduzidas != null) this.itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);
            if (!this.itensDeManutencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDeManutencao);
            if (!this.itensDescontoRetencao.isEmpty()) this.itemDeManutRepo.atualizar(this.itensDescontoRetencao);
        }
    }
}
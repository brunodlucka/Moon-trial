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
        /** Como o item principal do novo plano é inserido por último no flow de Downgrade, 
            * é verificado se a cotação possui linha de cotação com Number = 1 e se o valor dele (ListTotal) já está calculado  */
        AggregateResult resultCount = this.quoteLineRepo.obterQuantidadeDeItemPrincipal(quote.Id);
        Integer totalLinhaProduto = (Integer) resultCount.get('totalLinhaProduto');

        return quote.SBQQ__Status__c == QuotePickListsValues.DRAFT &&
                quote.SBQQ__Type__c == QuotePickListsValues.DOWNGRADE &&
                quote.SBQQ__NetAmount__c > 0 &&
                quote.SBQQ__Uncalculated__c == false &&
                totalLinhaProduto == 1;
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
        SBQQ__QuoteLine__c quoteLineMulta;
        Case casoDowngrade;

        CaseRepository caseRepo;
        QuoteLineRepository quoteLineRepo;
        SubscriptionRepository subRepo;

        public RealizarDowngrade(Id quoteId) {
            this.quoteId = quoteId;
            this.log = new Log();
            this.caseRepo = new CaseRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.subRepo = new SubscriptionRepository();
        }

        public void iniciar() {
            try {
                obterObjetos();
                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            } catch (Exception e) {
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.assinaturaAtual.SBQQ__Account__c);
                this.log.salvar();
            }
        }  

        private void obterObjetos() {
            List<SBQQ__QuoteLine__c> quoteLines = this.quoteLineRepo.obterPorCotacao(new List<String> { this.quoteId });

            for (SBQQ__QuoteLine__c qL : quoteLines) {
                if (qL.SBQQ__Product__r.ProductCode == ConfiguracaoEmpresaUtils.PRODUTO_MULTA) {
                    this.quoteLineMulta = qL;
                } else {
                    this.quoteLineDowngrade = qL;
                }

                if (this.quoteLineMulta != null && this.quoteLineDowngrade != null) { break; }
            }

            this.assinaturaDowngrade = this.subRepo.obterPorCotacao(this.quoteId);
            this.casoDowngrade = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(this.assinaturaDowngrade.Id);
            this.assinaturaAtual = this.subRepo.obterPorId(this.casoDowngrade.Assinatura__c);
        }

        private void realizarOperacoesVindi() {
            new DowngradeAssinaturaVindiUseCase(this.assinaturaAtual, this.quoteLineDowngrade, this.quoteLineMulta, this.casoDowngrade, this.log).executar();
        }

        private void realizarOperacoesSAP() {
            new DowngradeAssinaturaSAPUseCase(this.assinaturaAtual, this.quoteLineDowngrade, this.quoteLineMulta, this.casoDowngrade, this.log).executar();
        }

        private void realizarOperacoesSalesforce() {
            cancelarDiariasAssinaturaAtual();
            persistirAtualizacaoQuoteLines();
            persistirAtualizacaoAssinaturaAtual();
            lancarEventoDeAtribuicaoDeCredito();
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

        private void persistirAtualizacaoQuoteLines() {
            List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();

            SBQQ__QuoteLine__c qLDowngrade = new SBQQ__QuoteLine__c();
            qLDowngrade.Id = this.quoteLineDowngrade.Id;
            qLDowngrade.DocEntry__c = this.quoteLineDowngrade.DocEntry__c;
            qLDowngrade.DocNum__c = this.quoteLineDowngrade.DocNum__c;
            qLDowngrade.TransNum__c = this.quoteLineDowngrade.TransNum__c;
            qLDowngrade.IdVindiItemAssinatura__c = this.quoteLineDowngrade.IdVindiItemAssinatura__c;
            quoteLines.add(qLDowngrade);

            if (possuiQuoteLineDeMulta()) {
                SBQQ__QuoteLine__c qLMulta = new SBQQ__QuoteLine__c();
                qLMulta.Id = this.quoteLineMulta.Id;
                qLMulta.DocEntry__c = this.quoteLineMulta.DocEntry__c;
                qLMulta.DocNum__c = this.quoteLineMulta.DocNum__c;
                qLMulta.TransNum__c = this.quoteLineMulta.TransNum__c;
                qLMulta.IdVindiItemAssinatura__c = this.quoteLineMulta.IdVindiItemAssinatura__c;
                quoteLines.add(qLMulta);
            }

            this.quoteLineRepo.atualizar(quoteLines);
        }

        private void persistirAtualizacaoAssinaturaAtual() {
            if (possuiQuoteLineDeMulta()) {
                SBQQ__Subscription__c subAtual = new SBQQ__Subscription__c();
                subAtual.Id = this.assinaturaAtual.Id;
                subAtual.Id_Multa_Vindi__c = this.assinaturaAtual.Id_Multa_Vindi__c;
                this.subRepo.atualizar(subAtual);
            }
        }

        private void lancarEventoDeAtribuicaoDeCredito() {
            Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
            event.CasoId__c = this.casoDowngrade.Id;
            event.Preco_Lista__c = this.quoteLineDowngrade.SBQQ__ListPrice__c;
            event.Quantidade__c = this.quoteLineDowngrade.SBQQ__Quantity__c;
            event.Credito__c = this.casoDowngrade.Credito__c;
            event.Ciclos_Restantes__c = this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c;
            event.Reducao__c = false;
            
            EventBus.publish(event);    
        }

        private Boolean possuiQuoteLineDeMulta() {
            return this.quoteLineMulta != null;
        }
    }
}
/**
 * Classe utilizada para aplicação de desconto adicional em uma assinatura.
 * Essa classe tem a finalidade em atualizar o campo DescontoAdicionalProvisao__c da assinatura com base nos itens de manutenção de desconto de retenção.
 * Essa classe tem a finalidade em atualizar o campo ValorDeAbatimentoTotal__c da assinatura com base nos itens de manutenção de abatimento mensalidade.
 * Após atualizar a assinatura, os ativos que estiverem disponíveis terão seu preço liquido atualizado com base no recalculo do desconto. 
 * Autor: Leonardo Barão
 * Data: 11/12/2024
 */
public class AplicarDescontoAssinaturaUseCase {
    public Map<Id, Item_de_manutencao__c> oldRecordMap;
    public List<Item_de_manutencao__c> newRecordList;

    public AplicarDescontoAssinaturaUseCase(Map<Id, Item_de_manutencao__c> oldRecordMap, List<Item_de_manutencao__c> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        
        Set<Id> assinaturasFiltradasIds = new Set<Id>();

        for (Item_de_manutencao__c itemManut : this.newRecordList) {
            if (atendeRequisitoDeAplicacao(itemManut)) {
                assinaturasFiltradasIds.add(itemManut.Assinatura__c);
                // realizarAplicacaoDesconto(itemManut.Assinatura__c);
            }
        }

        if (!assinaturasFiltradasIds.isEmpty()) {
            realizarAplicacaoDesconto(assinaturasFiltradasIds);
        }
    }

    private Boolean atendeRequisitoDeAplicacao(Item_de_manutencao__c itemManut) {
        // apenas itens de manutenção do tipo de desconto são considerados para execução de classe
        return (itemManut.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE || 
                itemManut.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) && 
                this.oldRecordMap?.get(itemManut.Id)?.ValorTotal__c != itemManut.ValorTotal__c;
    }

    public void realizarAplicacaoDesconto(Id assinaturaId) {
        new AplicarDescontoAssinatura(assinaturaId).iniciar();
    }

    public void realizarAplicacaoDesconto(Set<Id> assinaturasFiltradasIds) {
        new AplicarDescontoAssinatura(assinaturasFiltradasIds).iniciar();
    }

    public class AplicarDescontoAssinatura {
        SBQQ__Subscription__c assinatura;
        Set<Id> assinaturasFiltradasIds;
        List<SBQQ__Subscription__c> listaDeAssinaturasFiltradas;
        Map<Id, Map<String, Decimal>> mapaDeValoresPorAssinatura;
        List<SBQQ__Subscription__c> assinaturasParaAtualizar;
        List<Asset> ativosParaAtualizar;

        AssetRepository assetRepo;
        SubscriptionRepository subRepo;
        ItemDeManutencaoRepository itemManutRepo;

        // Decimal valorTotalDesconto;

        public AplicarDescontoAssinatura(Id assinaturaId) {
            this.itemManutRepo = new ItemDeManutencaoRepository();
            this.assetRepo = new AssetRepository();
            this.subRepo = new SubscriptionRepository();
            this.assinatura = this.subRepo.obterAssinaturasComDiariasVigentes(new Set<Id> { assinaturaId })[0];
            this.ativosParaAtualizar = new List<Asset>();
        }

        public AplicarDescontoAssinatura(Set<Id> assinaturasFiltradasIds) {
            this.itemManutRepo = new ItemDeManutencaoRepository();
            this.assetRepo = new AssetRepository();
            this.subRepo = new SubscriptionRepository();
            this.assinaturasFiltradasIds = assinaturasFiltradasIds;
            this.listaDeAssinaturasFiltradas = this.subRepo.obterAssinaturasComDiariasVigentes(assinaturasFiltradasIds);
            this.mapaDeValoresPorAssinatura = montarMapaDeValoresPorAssinatura();
            this.assinaturasParaAtualizar = new List<SBQQ__Subscription__c>();
            this.ativosParaAtualizar = new List<Asset>();
        }

        public void iniciar() {
            Log log = new Log();

            try {
                realizarOperacoesSalesforce();
            } catch (Exception ex) {
                System.debug('AplicarDescontoAssinaturaUseCase Exception >> ' + 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
                log.setContaId(this.assinatura?.SBQQ__Account__c);
                log.salvar();
            }
        }

        private void realizarOperacoesSalesforce() {
            Savepoint sp = Database.setSavepoint();
            try {
                for (SBQQ__Subscription__c assinatura : listaDeAssinaturasFiltradas) {
                    atualizarDescontoAdicionalProvisaoAssinatura(assinatura);
                    atualizarValorLiquidoDiariasDisponiveis(assinatura);                    
                }

                if (assinaturasParaAtualizar.size() > 0) {
                    subRepo.atualizar(assinaturasParaAtualizar);
                }

                if (ativosParaAtualizar.size() > 0) {
                    assetRepo.atualizar(ativosParaAtualizar);
                }
            } catch (Exception ex) {
                System.debug('AplicarDescontoAssinaturaUseCase Exception >> ' + 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
                Database.rollback(sp);
                throw ex;
            }
        }

        private void atualizarDescontoAdicionalProvisaoAssinatura(SBQQ__Subscription__c assinatura) {
            // Decimal valorDescontoRetencao = 0;
            // Decimal valorAbatimento = 0;

            // AggregateResult[] aggResult = this.itemManutRepo.obterValorTotalDescontoAdicionalAssinatura(this.assinatura.Id);
            // for (AggregateResult agg : aggResult) {
            //     if (agg.get('tipoRegistro') == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) 
            //         valorDescontoRetencao = (Decimal) agg.get('valorTotal');
            //     else if (agg.get('tipoRegistro') == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE)
            //         valorAbatimento = (Decimal) agg.get('valorTotal');
            // }
            
            // System.debug('[LB] Valor liq assinatura total: ' + this.assinatura.Valor_Total_Liquido_da_Assinatura__c);
            // System.debug('[LB] Valor total dos descontos de retenção: ' + valorDescontoRetencao);
            // System.debug('[LB] Valor total de abatimentos: ' + valorAbatimento);

            
            assinatura.DescontoAdicionalProvisao__c = mapaDeValoresPorAssinatura.get(assinatura.Id).get('valorDescontoRetencao');
            assinatura.ValorDeAbatimentoTotal__c = mapaDeValoresPorAssinatura.get(assinatura.Id).get('valorAbatimento');
            assinaturasParaAtualizar.add(assinatura);


            // this.valorTotalDesconto = valorDescontoRetencao;

            // this.assinatura.DescontoAdicionalProvisao__c = valorDescontoRetencao;
            // this.assinatura.ValorDeAbatimentoTotal__c = valorAbatimento;
            // this.subRepo.atualizar(assinaturasParaAtualizar);
        }

        private Map<Id, Map<String, Decimal>> montarMapaDeValoresPorAssinatura() {

            Map<Id, Map<String, Decimal>> mapaDeValoresPorAssinatura = new Map<Id, Map<String, Decimal>>();

            AggregateResult[] aggResult = this.itemManutRepo.obterValorTotalDescontoAdicionalAssinatura(this.assinaturasFiltradasIds);

            for (AggregateResult agg : aggResult) {

                Decimal valorTotalDesconto = 0;
                Decimal valorDescontoRetencao = 0;
                Decimal valorAbatimento = 0;

                Id assinaturaId = (Id) agg.get('Assinatura__c');

                if (agg.get('tipoRegistro') == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) {

                    valorDescontoRetencao = (Decimal) agg.get('valorTotal');

                    if (!mapaDeValoresPorAssinatura.containsKey(assinaturaId)) {

                        mapaDeValoresPorAssinatura.put(
                            assinaturaId, 
                            new Map<String, Decimal> {'valorDescontoRetencao' => valorDescontoRetencao}
                        );
                    } else {
                        mapaDeValoresPorAssinatura.get(assinaturaId).put('valorDescontoRetencao', valorDescontoRetencao);
                    }

                } else if (agg.get('tipoRegistro') == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE) {

                    valorAbatimento = (Decimal) agg.get('valorTotal');

                    if (!mapaDeValoresPorAssinatura.containsKey(assinaturaId)) {

                        mapaDeValoresPorAssinatura.put(
                            assinaturaId, 
                            new Map<String, Decimal> {'valorAbatimento' => valorAbatimento}
                        );
                    } else {
                        mapaDeValoresPorAssinatura.get(assinaturaId).put('valorAbatimento', valorAbatimento);
                    }
                }
            }

            return mapaDeValoresPorAssinatura;
        }

        private void atualizarValorLiquidoDiariasDisponiveis(SBQQ__Subscription__c assinatura) {

            Decimal valorJaUtilizadoPelasDiarias = 0;
            Integer quantidadeAtivosParaRateio = 0;
            Decimal valorTotalDesconto = mapaDeValoresPorAssinatura.get(assinatura.Id).get('valorDescontoRetencao');

            List<Asset> ativosParaRateio = new List<Asset>();

            for (Asset ativo : assinatura.SBQQ__CoveredAssets__r) {
                if (ativo.Status == AssetPickListsValues.DISPONIVEL || ativo.Status == AssetPickListsValues.INDISPONIVEL || 
                        ativo.Status == AssetPickListsValues.EM_PROCESSAMENTO) {
                    quantidadeAtivosParaRateio++;
                    ativosParaRateio.add(ativo);
                } else {
                    valorJaUtilizadoPelasDiarias += ativo.ValorLiquidoDiaria__c ?? ativo.ValorBrutoDiaria__c;
                }
            }

            if (quantidadeAtivosParaRateio > 0) {
                System.debug('[LB] Valor ja utilizado pelas diarias nao disponiveis: ' + valorJaUtilizadoPelasDiarias);
                System.debug('[LB] Quantidade de ativos disponiveis para rateio: ' + quantidadeAtivosParaRateio);
    
                Decimal valorParaRateio = assinatura.Valor_Total_Liquido_da_Assinatura__c - valorTotalDesconto - valorJaUtilizadoPelasDiarias;
                Decimal valorLiquidoDoAtivoDisponivel = 0;
                if (valorParaRateio > 0)
                    valorLiquidoDoAtivoDisponivel = valorParaRateio / quantidadeAtivosParaRateio;
    
                System.debug('[LB] Valor final para rateio: ' + valorParaRateio);
                System.debug('[LB] Valor liquido da diaria rateada: ' + valorLiquidoDoAtivoDisponivel);
    
                for (Asset ativo : ativosParaRateio) {
                    ativo.ValorLiquidoDiaria__c = valorLiquidoDoAtivoDisponivel;
                    ativosParaAtualizar.add(ativo);
                }
            }
        }
    }
}
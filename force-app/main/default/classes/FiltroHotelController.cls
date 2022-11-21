public without sharing class FiltroHotelController {

    @AuraEnabled
    public static Resposta obter(String id) {
        Resposta resposta = new Resposta();

        try {
            Boolean estaNaComunidade = Site.getSiteId() != null;

            SubscriptionRepository subscriptionRepo = new SubscriptionRepository();
            List<SBQQ__Subscription__c> assinaturasAtivas;

            if(estaNaComunidade) {
                assinaturasAtivas = subscriptionRepo.obterPorAccountId(new UserRepository().obterUsuarioLogado().AccountId);
            }
            else {
                assinaturasAtivas = subscriptionRepo.obterPorAccountId(new CaseRepository().obterPorId(id).AccountId);
            }

            resposta.mapear(assinaturasAtivas, new ProductRepository().obterProdutosMontreal());

            } catch (Exception ex) {
                new Log().excecao(ex);
            }

        return resposta;
    }

    public class Resposta {
        @AuraEnabled public List<AssinaturaDTO> assinaturas;
        @AuraEnabled public List<ProdutoDTO> produtos;
        @AuraEnabled public List<RegimeDeAlimentacaoDTO> regimesDeAlimentacao;

        public Resposta() {
            this.assinaturas = new List<AssinaturaDTO>();
            this.produtos = new List<ProdutoDTO>();
            this.regimesDeAlimentacao = new List<RegimeDeAlimentacaoDTO>();
        }

        public void mapear(List<SBQQ__Subscription__c> assinaturasAtivas, List<Product2> produtosMontreal) {
            mapearAssinaturas(assinaturasAtivas);
            mapearProdutos(produtosMontreal);
            mapearRegimesDeAlimentacao();
        }

        private void mapearAssinaturas(List<SBQQ__Subscription__c> assinaturasAtivas) {

            for (SBQQ__Subscription__c assinaturaAtiva : assinaturasAtivas) {
                AssinaturaDTO assinatura = new AssinaturaDTO();
                assinatura.nome = assinaturaAtiva.Name;
                assinatura.nomeDoProduto = assinaturaAtiva.SBQQ__ProductName__c;

                this.assinaturas.add(assinatura);
            }
        }

        private void mapearProdutos(List<Product2> produtosMontreal) {
            if (produtosMontreal.isEmpty()) {
                throw new ProdutosNaoCadastradosException('Não existe nenhum produto cadastrado');
            }

            Integer ultimaOrdem = 0;

            for(Product2 produtoMontreal : produtosMontreal) {
                ProdutoDTO produto = new ProdutoDTO();
                produto.nome = produtoMontreal.Name;
                produto.codigo = produtoMontreal.ProductCode;
                produto.ordemDeClassificacao = Integer.valueOf(produtoMontreal.SBQQ__SortOrder__c);

                ultimaOrdem +=1;
                this.produtos.add(produto);
            }

            this.produtos.add(montarProdutoFlex(ultimaOrdem));
        }

        private ProdutoDTO montarProdutoFlex(Integer ultimaOrdem) {
            ProdutoDTO produto = new ProdutoDTO();
            produto.nome = 'Flex';
            produto.codigo = 'FLEX';
            produto.ordemDeClassificacao = ultimaOrdem + 1;

            return produto;
        }

        private void mapearRegimesDeAlimentacao() {
            List<RegimeAlimentacao__mdt> todosOsRegimes = RegimeAlimentacao__mdt.getAll().values();

            for(RegimeAlimentacao__mdt regimeMdt : todosOsRegimes) {
                RegimeDeAlimentacaoDTO regime = new RegimeDeAlimentacaoDTO();
                regime.nome = regimeMdt.Label;
                regime.codigo = Integer.valueOf(regimeMdt.CodigoXnet__c);

                this.regimesDeAlimentacao.add(regime);
            }
        }
    }

    public class AssinaturaDTO {
        @AuraEnabled public String nome;
        @AuraEnabled public String nomeDoProduto;
    }

    public class ProdutoDTO {
        @AuraEnabled public String nome;
        @AuraEnabled public String codigo;
        @AuraEnabled public Integer ordemDeClassificacao;
    }

    public class RegimeDeAlimentacaoDTO {
        @AuraEnabled public String nome;
        @AuraEnabled public Integer codigo;
    }

    private class ProdutosNaoCadastradosException extends Exception {}
}
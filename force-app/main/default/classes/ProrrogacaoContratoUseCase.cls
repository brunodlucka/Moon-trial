public class ProrrogacaoContratoUseCase {

    ParametrosProcesso parametros; 

    public ProrrogacaoContratoUseCase(ParametrosProcesso parametros) {
        this.parametros = parametros; 
    }

    public void executar() {
       System.enqueueJob(new RealizarProrrogacao(this.parametros));
    }

    public class ParametrosProcesso {
        public Integer assinaturaIdVindi;
        public Integer mesesProrrogados;
        public Decimal valor;
        public String idAssinatura;
        public Id casoId;
    }

    public class RealizarProrrogacao implements Queueable, Database.AllowsCallouts{

        private Integer assinaturaIdVindi;
        private Integer mesesProrrogados;
        private Decimal valor;
        private String idAssinatura;
        private SubscriptionRepository subRepo;
        private AssetRepository assetRepo;
        private ProductRepository productRepo;
        private CaseRepository caseRepo; 
        private List<Asset> assetsProrrogacao;
        private SBQQ__Subscription__c assinaturaProrrogacao;
        private Contract contratoFilhoProrrogacao;
        private Product2 produtoProrrogacao;
        private Id casoId;
        private Case casoProrrogacao; 

        public RealizarProrrogacao(ParametrosProcesso parametros) {
            this.assinaturaIdVindi = parametros.assinaturaIdVindi;
            this.mesesProrrogados = parametros.mesesProrrogados;
            this.valor = parametros.valor;
            this.idAssinatura = parametros.idAssinatura;
            this.casoId = parametros.casoId; 
            this.subRepo = new SubscriptionRepository();
            this.assetRepo = new AssetRepository();
            this.productRepo = new ProductRepository();
            this.caseRepo = new CaseRepository();
            
        }

        private void obterObjetos(){
            List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL};
            this.assinaturaProrrogacao = subRepo.obterPorId(idAssinatura);
            this.assetsProrrogacao = assetRepo.obterPor(new List<String>{idAssinatura}, assetStatus);
            this.produtoProrrogacao = productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_PRORROGACAO);
            this.casoProrrogacao = caseRepo.obterPorId(casoId);
        }

        public void execute(QueueableContext context) {
            try{
                obterObjetos();
                realizarOperacoesVindi();
                realizarOperacoesSalesforce();
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }

        private void realizarOperacoesVindi(){
            inserirProdutoTaxaProrrogacaoNaVindi();
        }

        private void realizarOperacoesSalesforce(){
            atualizarAssinaturaProrrogada();
            atualizarAtivosProrrogados();
            finalizarCaso();
        }

        private void atualizarAssinaturaProrrogada(){
            assinaturaProrrogacao.Quant_total_de_prorrogacoes__c = assinaturaProrrogacao.Quant_total_de_prorrogacoes__c == null ? 1 : assinaturaProrrogacao.Quant_total_de_prorrogacoes__c + 1;
            assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c = assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c == null ? 
                                                                        mesesProrrogados : assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c + mesesProrrogados; 
            subRepo.atualizar(assinaturaProrrogacao);
        }

        private void atualizarAtivosProrrogados(){
            for(Asset itemAsset : assetsProrrogacao){
                if(itemAsset.Name.startsWith('Diária')){
                    itemAsset.Data_Validade_Fim__c = itemAsset.Data_Validade_Fim__c.addMonths(mesesProrrogados);
                    itemAsset.Quant_de_prorrogacoes__c = itemAsset.Quant_de_prorrogacoes__c == null ? 1 : itemAsset.Quant_de_prorrogacoes__c + 1;
                    itemAsset.Quant_de_meses_prorrogados__c = itemAsset.Quant_de_meses_prorrogados__c == null ? mesesProrrogados : itemAsset.Quant_de_meses_prorrogados__c + mesesProrrogados;
                }
            }
            assetRepo.atualizar(assetsProrrogacao);
        }

        private void inserirProdutoTaxaProrrogacaoNaVindi(){
            ProdutoAssinaturaVindiCallout.ProductItem productItem = montarProductItem(this.assinaturaIdVindi, this.mesesProrrogados, this.valor);
            ProdutoAssinaturaVindiCallout produtoAssinaturaVindCallout = new ProdutoAssinaturaVindiCallout();
            produtoAssinaturaVindCallout.adicionarProdutoNaAssinatura(productItem);
        }

        private ProdutoAssinaturaVindiCallout.ProductItem montarProductItem(Integer assinaturaIdVindi, Integer mesesProrrogados, Decimal valor){
            ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();

            productItem.product_id = Integer.valueOf(produtoProrrogacao.idVindi__c);
            productItem.subscription_id = assinaturaIdVindi;
            productItem.cycles = mesesProrrogados;
            productItem.quantity = 1;

            productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.pricing_schema.price = valor;
            productItem.pricing_schema.schema_type = 'per_unit';

            return productItem;
        }

        private void finalizarCaso(){
            this.casoProrrogacao.Status = CasePickListsValues.FINALIZADO; 
            this.casoProrrogacao.Valor__c = this.valor;
            this.casoProrrogacao.Quant_de_meses_prorrogados__c = this.mesesProrrogados;
            this.casoProrrogacao.Assinatura__c = this.assinaturaProrrogacao.Id;
            this.caseRepo.atualizar(this.casoProrrogacao);
        }
    }
}
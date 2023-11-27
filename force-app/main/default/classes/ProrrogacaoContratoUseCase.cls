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
        public Decimal valorMensal;
        public Decimal valorTotal;
        public String idAssinatura;
        public Id casoId;
    }

    public class RealizarProrrogacao implements Queueable, Database.AllowsCallouts{

        private Integer assinaturaIdVindi;
        private Integer mesesProrrogados;
        private Decimal valorMensal;
        private Decimal valorTotal;
        private String idAssinatura;
        private SubscriptionRepository subRepo;
        private AssetRepository assetRepo;
        private ProductRepository productRepo;
        private CaseRepository caseRepo; 
        private ItemDeManutencaoRepository itemDeManutRepo;
        private List<Asset> assetsProrrogacao;
        private SBQQ__Subscription__c assinaturaProrrogacao;
        private Contract contratoFilhoProrrogacao;
        private Product2 produtoProrrogacao;
        private Id casoId;
        private Case casoProrrogacao; 
        private Item_de_manutencao__c itemDeManutencao;
        private String idProductItemVindi;
        private Log log;

        public RealizarProrrogacao(ParametrosProcesso parametros) {
            this.assinaturaIdVindi = parametros.assinaturaIdVindi;
            this.mesesProrrogados = parametros.mesesProrrogados;
            this.valorMensal = parametros.valorMensal;
            this.valorTotal = parametros.valorTotal;
            this.idAssinatura = parametros.idAssinatura;
            this.casoId = parametros.casoId; 
            this.subRepo = new SubscriptionRepository();
            this.assetRepo = new AssetRepository();
            this.productRepo = new ProductRepository();
            this.caseRepo = new CaseRepository();
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.log = new Log();
        }

        private void obterObjetos(){
            this.assinaturaProrrogacao = subRepo.obterPorId(idAssinatura);

            List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
            this.assetsProrrogacao = assetRepo.obterPor(new List<String>{idAssinatura}, assetStatus);
            this.produtoProrrogacao = productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_PRORROGACAO);
            this.casoProrrogacao = caseRepo.obterPorId(casoId);
        }

        public void execute(QueueableContext context) {
            try{
                obterObjetos();
                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            } catch (Exception e) {
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.casoProrrogacao.AccountId);
                this.log.setCasoId(this.casoProrrogacao.Id);
                this.log.salvar();
            }
        }

        private void realizarOperacoesSAP() {
            gerarParcelaTaxaDeProrrogacaoSAP();
        }

        private void gerarParcelaTaxaDeProrrogacaoSAP() {
            GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada parametros = new GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada();
            parametros.log = this.log;
            parametros.assinatura = this.assinaturaProrrogacao;
            parametros.itemDeManutencao = this.itemDeManutencao;
            parametros.mesesProrrogados = obterQuantidadeDeMesesProrrogados();
            parametros.casoProrrogacao = this.casoProrrogacao;
            new GerarParcelaTaxaProrrogacaoSAPUseCase(parametros).iniciar();
        }

        private Integer obterQuantidadeDeMesesProrrogados() {
            return Integer.valueOf(this.assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c == null ? 
            this.mesesProrrogados : this.assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c + this.mesesProrrogados); 
        }

        private void realizarOperacoesVindi(){
            inserirProdutoTaxaProrrogacaoNaVindi();
        }

        private void realizarOperacoesSalesforce(){
            atualizarAssinaturaProrrogada();
            atualizarAtivosProrrogados();
            salvarItemDeManutencaoTaxaDeProrrogacao();
            finalizarCaso();
        }

        private void atualizarAssinaturaProrrogada(){
            assinaturaProrrogacao.Quant_total_de_prorrogacoes__c = assinaturaProrrogacao.Quant_total_de_prorrogacoes__c == null ? 1 : assinaturaProrrogacao.Quant_total_de_prorrogacoes__c + 1;
            assinaturaProrrogacao.Quant_total_de_meses_prorrogados__c = obterQuantidadeDeMesesProrrogados();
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
            ProdutoAssinaturaVindiCallout.ProductItem productItem = montarProductItem(this.assinaturaIdVindi, this.mesesProrrogados, this.valorMensal);
            ProdutoAssinaturaVindiCallout produtoAssinaturaVindCallout = new ProdutoAssinaturaVindiCallout(this.log);
            ProdutoAssinaturaVindiCallout.ProductItemResponse response = produtoAssinaturaVindCallout.adicionarProdutoNaAssinatura(productItem);
            this.idProductItemVindi = response.product_item.id;

            popularItemDeManutencaoTaxaDeProrrogacao();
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
            this.casoProrrogacao.Valor__c = this.valorTotal;
            this.casoProrrogacao.Quant_de_meses_prorrogados__c = this.mesesProrrogados;
            this.casoProrrogacao.Assinatura__c = this.assinaturaProrrogacao.Id;
            this.caseRepo.atualizar(this.casoProrrogacao);
        }

        private void popularItemDeManutencaoTaxaDeProrrogacao() {
            this.itemDeManutencao = new Item_de_manutencao__c();
            this.itemDeManutencao.Caso__c = this.casoProrrogacao.Id;
            this.itemDeManutencao.Conta__c = this.casoProrrogacao.AccountId;
            this.itemDeManutencao.Assinatura__c = this.assinaturaProrrogacao.Id;
            this.itemDeManutencao.Valor__c = this.valorTotal;
            this.itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
            this.itemDeManutencao.IdProductItemVindi__c = this.idProductItemVindi;
        }

        private void salvarItemDeManutencaoTaxaDeProrrogacao() {
            this.itemDeManutRepo.cadastrar(this.itemDeManutencao);
        }
    }
}
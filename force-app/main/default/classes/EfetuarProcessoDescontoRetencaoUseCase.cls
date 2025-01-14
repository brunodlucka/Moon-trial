public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.debug('EfetuarProcessoDescontoRetencaoUseCase');
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto extends EfetuarDescontoAssinaturaAbstract implements Queueable, Database.AllowsCallouts {
        ParametrosProcesso parametroProcesso;

        public GerarDesconto(ParametrosProcesso parametroProcesso) {
            super(parametroProcesso.idAssinatura, parametroProcesso.idCaso, parametroProcesso.ciclosDescontados);
            this.parametroProcesso = parametroProcesso;

            this.valorMensalDesconto = this.assinatura.Valor_Total_Liquido_da_Assinatura__c / this.assinatura.SBQQ__QuoteLine__r.CiclosDePagamento__c * (this.parametroProcesso.descontoAplicado / 100);
            this.valorTotalDesconto = this.valorMensalDesconto * this.ciclosDescontados;
            
            this.itemDeManutencao = this.factoryItemManut.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, this.ciclosDescontados, this.valorTotalDesconto, this.parametroProcesso.descontoAplicado, this.valorTotalDesconto / this.ciclosDescontados);
        }

        public void execute(QueueableContext context) {
            executar();
        }

        protected override void atualizarCaso() { }

        protected override DescontoAssinaturaVindiCallout.Discount montarPayloadDescontoVindi() {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(this.parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(this.ciclosDescontados);
            return desconto;
        }
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosDescontados;
        public Integer cycles;
        public String idCaso;
        public Decimal valorTotalDesconto;
    }
}
public virtual class CalculadoraValoresAssinaturaUseCase {
    protected Fatura fatura;
    protected Integer diariasAlteradas;
    protected FaturaVindiCallout faturaCallOut;
    protected SBQQ__Subscription__c assinatura;
    protected Decimal valorDescontoPermanenciaMinima;
    protected SubscriptionRepository subscriptionRepo;
    protected Resultado resultado {get; protected set;}
    protected faturaVindiCallout.BillResponse billResponse;
    protected AssinaturaVindiCallout.ProductItem productItem;
    protected Boolean isentarMultaAdesao {get; protected set;}
    protected Boolean isentarMultaNaoCompensatoria {get; protected set;}
    protected Boolean isentarMultaPermanenciaMinima {get; protected set;}
    private final Decimal percentualMultaNaoCompensatoria = ConfiguracaoEmpresaUtils.obterPercentualMultaNaoCompensatoria();

    protected CaseRepository caseRepo;
    protected Case casoMigracao;

    public void checarCasoDeMigracaoNovosPlanos() {
        this.caseRepo = new CaseRepository();
        this.casoMigracao = this.caseRepo.obterCasoRelacionadoMigracaoNovosPlanos(this.assinatura.Id);
    }
    
    public void isentarMultaNaoCompensatoria() {
        this.isentarMultaNaoCompensatoria = true;
    }

    public void isentarMultaPermanenciaMinima() {
        this.isentarMultaPermanenciaMinima = true;
    }

    public void isentarMultaAdesao() {
        this.isentarMultaAdesao = true;
    }

    protected void calcularValorTotalFaturasEmAberto(){

        String idClienteVindi = this.assinatura?.SBQQ__Account__r?.Id_Vindi__c;
        
        this.billResponse = this.faturaCallOut.consultarFaturasEmAberto(idClienteVindi);
        
        Decimal valorTotalFaturasEmAberto = 0.00;
        
        for (faturaVindiCallout.BillExtension billExtension : billResponse.bills){
            valorTotalFaturasEmAberto += Decimal.valueOf(billExtension.amount);
        }

        this.resultado.valorTotalFaturasEmAberto = valorTotalFaturasEmAberto;

    }

    public virtual Resultado calcular() { return null;}

    public virtual void calcularCancelamento() { }

    protected void calcularMultaNaoCompensatoria() {
        this.resultado.multaNaoCompensatoria = valorDiaria() * this.diariasAlteradas * this.percentualMultaNaoCompensatoria;
    }

    protected virtual void calcularMultaDePermanenciaMinima(Decimal desconto) {
        this.valorDescontoPermanenciaMinima = desconto == null ? 0 : desconto;
        this.resultado.multaPermanenciaMinima =  (this.valorDescontoPermanenciaMinima * this.diariasAlteradas / this.resultado.totalCiclos)*(this.resultado.totalCiclos - this.resultado.cicloAtual);
    }

    protected virtual void calcularCredito() {
        this.resultado.credito = valorDiaria() * this.diariasAlteradas * this.resultado.cicloAtual / this.resultado.totalCiclos;
    }

    protected Decimal obterValorUnitarioVindi() {
        return (this.assinatura.SBQQ__NetPrice__c / this.assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN) * this.assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c;
    }

    protected virtual void calcularNovaMensalidadeTotal() {}

    protected void calcularValorTotal(){
        Decimal descontoTotal = this.productItem.calcularDescontoTotalAssinatura();
        Decimal valorMensalDiaria = valorMensalDiaria();
        Integer ciclosRestantes = this.productItem.cycles - this.productItem.uses;
        this.resultado.valorTotal = diariasContratadas() * valorMensalDiaria * ciclosRestantes - descontoTotal;
    }

    protected void calcularValorMensal(){
        Decimal descontoMensal = this.productItem.calcularDescontoMensalAssinatura();
        Decimal valorMensalDiaria = this.productItem.pricing_schema.price;
        this.resultado.valorMensal = (diariasContratadas() * valorMensalDiaria) - descontoMensal;
    }

    protected Decimal valorMensalDiaria(){
        return this.productItem.pricing_schema.price;
    }
    protected void calcularNovoValorTotal() {
        this.resultado.novoValorTotal = this.resultado.novaMensalidade * (this.resultado.totalCiclos - this.resultado.cicloAtual);
    }

    protected FaturaVindiCallout.BillResponse consultarFaturas() {
        String DATA_ANTERIOR_CARGA_LEGADO = '01/01/2023'; 
        /* alterado para o primeiro dia do ano para manter uma margem de segurança,
        já que a migração durou alguns dias e poderiam existir clientes com a data de criação 
        antes da data que estava definida anteriormente na constante (14/01/2023) */
        String dataEmissao = cancelamentoDeLegado() ? DATA_ANTERIOR_CARGA_LEGADO : this.assinatura.CreatedDate.format('dd/MM/yyyy');
        String assinaturaVindiId = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { assinaturaVindiId });
        
        if (String.isNotEmpty(dataEmissao)) { 
            consultaUrl += String.format('+AND+created_at%3E={0}', new String[] { dataEmissao }); 
        }
        
        return this.faturaCallOut.consultarFaturasVindi(consultaUrl);
    }

    protected void verificarPagamentoDaAssinatura(FaturaVindiCallout.BillResponse billResponse) {
        for(FaturaVindiCallout.Bill bill : billResponse.bills) {
            for(FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                if(produtoExistente(billItem, this.assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c) ||
                    (String.isNotEmpty(obterIdVindiItemAssinaturaMigrada()) && produtoExistente(billItem, obterIdVindiItemAssinaturaMigrada()))) {
                    incrementarCiclosPagos(billItem);
                    this.fatura.valorPago += Decimal.valueOf(billItem.amount);
                }
            }
        }
    }

    private void setSaldoDevedor() {
        Decimal valorLiquidoAssinatura = this.casoMigracao?.Assinatura__r?.Valor_Total_Liquido_da_Assinatura__c ?? this.assinatura.Valor_Total_Liquido_da_Assinatura__c;
        this.resultado.saldoDevedor = valorLiquidoAssinatura - this.fatura.valorPago;
    }

    protected void calcularSaldoDevedor() {
        verificarPagamentoDaAssinatura(consultarFaturas());
        setSaldoDevedor();
    }

    private void incrementarCiclosPagos(FaturaVindiCallout.BillItem billItem) {
        if(billItem.discount == null) {
            this.fatura.ciclosPagos++;
        }
    }

    protected Boolean produtoExistente(FaturaVindiCallout.BillItem billItem, String idItemQuoteLine) {
        return billItem.product_item.id == idItemQuoteLine;
    }

    protected String obterIdVindiItemAssinaturaMigrada() {
        return this.casoMigracao?.Assinatura__r?.SBQQ__QuoteLine__r?.IdVindiItemAssinatura__c;
    }

    private Boolean cancelamentoDeLegado() { return this.assinatura.SBQQ__OriginalQuoteLine__r?.Ciclos_totais_Legado__c != null;}
    protected Decimal valorDiaria() {return this.assinatura.SBQQ__NetPrice__c;}
    protected Decimal valorDiariaMensal() {return valorDiaria() / 12;}
    
    protected Decimal diariasContratadas() {
        return this.casoMigracao?.Assinatura__r?.SBQQ__Quantity__c ?? this.assinatura.SBQQ__Quantity__c;
    }

    protected void atualizaCicloAtualETotalMigracao(SBQQ__Subscription__c assinatura, Integer cicloAtualVindi) {
        Integer cicloCongelado = assinatura.SBQQ__Contract__r?.Meses_de_congelamento__c == null ? 0 : Integer.valueOf(assinatura.SBQQ__Contract__r.Meses_de_congelamento__c);

        // verifica se é uma assinatura migrada, se for atualiza o ciclo atual e total de ciclos
        if (assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c != null) {
            Integer cicloCriadoVindi = assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c == null ? 0 : Integer.valueOf(assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c);
            Integer cicloPassadoLegado = assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c == null ? 0 : Integer.valueOf(assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c);
            Integer cicloTotalLegado = Integer.valueOf(assinatura.SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c);
            
            this.resultado.totalCiclos = cicloTotalLegado;
            this.resultado.cicloAtual = cicloPassadoLegado + cicloAtualVindi - cicloCriadoVindi - cicloCongelado;
        // se nao for uma assinatura migrada subtrai o ciclo congelado se houver
        } 
        // else {
        //     this.resultado.totalCiclos = this.resultado.totalCiclos - cicloCongelado;
        //     this.resultado.cicloAtual = this.resultado.cicloAtual - cicloCongelado;
        // }
    }      

    public class Resultado {

        public Decimal multaNaoCompensatoriaIsentada { get; set; }
        public Decimal multaNaoCompensatoria {get;set;}
        public Decimal multaPermanenciaMinima {get;set;}
        public Decimal credito {get;set;}
        public Decimal valorTotal {get;set;}
        public Decimal valorMensal {get;set;}
        public Decimal novaMensalidade {get;set;}
        public Decimal novoValorTotal {get;set;}
        public Integer totalCiclos {get; set;}
        public Integer cicloAtual {get; set;}
        public Decimal valorTotalFaturasEmAberto {get; set;}
        public Decimal totalCreditoRestante { get;set; }
        public Decimal totalDebitoRestante { get;set; }
        public Decimal novaMensalidadeBruto { get;set; }
        
        //específico downgrade e upgrade
        public Decimal novaMensalidadePlanoAtual {get;set;}
        //específico downgrade e upgrade
        
        //específico downgrade
        public Decimal mensalidadePlanoDowngrade {get;set;}
        //específico downgrade
        
        //específico upgrade
        public Decimal mensalidadePlanoUpgrade {get;set;}
        //específico upgrade

        // específico cancelamento
        public Decimal valorPago {get; set;}
        public Decimal ciclosPagos {get; set;}
        public Decimal saldoFinal {get; set;}
        public Integer numAssinaturasAtivas {get; set;}
        public Decimal multaAdesao {get; set;}
        public Decimal debitosPendentes {get; set;}
        public Decimal saldoDevedor {get; set;}
        public List<String> idsMultasEmAberto {get; set;}
        public Decimal valorDiariasNaoUtilizadas { get; set; }
        // específico cancelamento

        public Resultado(Integer totalCiclos, Integer cicloAtual) {
            this.totalCiclos = totalCiclos;
            this.cicloAtual = cicloAtual;
        }
    }

    public class Fatura {
        public Integer ciclosPagos = 0;
        public Decimal valorPago = 0;
        public List<String> idsMultasEmAberto = new List<String>();
        public Decimal valorMultas = 0;
        public Decimal multasPagas = 0;
    }
}
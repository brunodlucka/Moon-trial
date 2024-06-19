/**
 * Classe utilizada para aplicação de desconto em uma assinatura na Vindi, com base nas faturas em aberto do cliente. 
 * Autor: Leonardo Barão
 * Data: 23/08/2023
 */
public class AplicarDescontoAssinaturaVindiUseCase {
    Log log;

    SBQQ__Subscription__c assinatura;
    Integer novaQuantidadeDiarias;
    Integer ciclosRestantes;

    Map<String, FaturaVindiCallout.BillExtension> mapFaturasEmAberto;
    Map<String, Decimal> mapFaturasValoresReais;
    Map<String, Decimal> mapFaturasValoresAbatidos;
    Map<String, String> mapFaturasCanceladas;
    List<OrdenarFatura> listOrdenarFatura;

    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    FaturaVindiCallout faturaVindiCallout;
    EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso;

    public AplicarDescontoAssinaturaVindiUseCase(SBQQ__Subscription__c assinatura, Log log, EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso) {
        this.parametroProcesso = parametroProcesso;
        this.log = log;
        this.assinatura = assinatura;
        this.novaQuantidadeDiarias = parametroProcesso.novaQuantidadeDiarias();
        this.ciclosRestantes = parametroProcesso.ciclosRestantes();
        this.mapFaturasEmAberto = new Map<String, FaturaVindiCallout.BillExtension>();
        this.mapFaturasValoresReais = new Map<String, Decimal>();
        this.mapFaturasValoresAbatidos = new Map<String, Decimal>();
        this.mapFaturasCanceladas = new Map<String, String>();
        this.listOrdenarFatura = new List<OrdenarFatura>();

        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
    }

    public void executar() {
        try {
            String customerVindiId = this.assinatura.SBQQ__Account__r?.Id_Vindi__c;

            if (String.isEmpty(customerVindiId)) { throw new GenericException('A conta não possui Id Vindi para realizar essa operação'); }
            
            obterFaturasEmAbertoVindi(customerVindiId);

            if ((possuiCredito() && possuiFaturasEmAberto())) {
                consumirCreditoParaAbatimentoDeFaturas();
                cancelarFaturasAbatidasVindi();
                aplicarDescontoNasFaturasAbatidas();
            }
            
            // aplicar desconto nas parcelas futuras caso ainda tenha crédito
            if (possuiCredito()) {
                String productItemId = this.assinatura.SBQQ__OriginalQuoteLine__r?.IdVindiItemAssinatura__c;

                if (String.isEmpty(productItemId)) { 
                    String exceptionMessage = 'A linha de cotação original da assinatura [{0}] não possui o Id Vindi';
                    throw new GenericException(String.format(exceptionMessage, new List<String> { this.assinatura.Name }));
                }

                Decimal amount = calcularValorDesconto();
                aplicarDescontoVindi(productItemId, amount, this.ciclosRestantes);
                
                this.parametroProcesso.valorDescontoMensalidade = amount * this.ciclosRestantes;
            }
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.assinatura.SBQQ__Account__c);
        }
    }

    private void obterFaturasEmAbertoVindi(String customerVindiId) {
        FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.consultarFaturasEmAberto(customerVindiId);

        if (billResponse == null || billResponse.bills.isEmpty()) { return; }

        for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
            OrdenarFatura ordenarFatura = new OrdenarFatura(bill);
            this.listOrdenarFatura.add(ordenarFatura);

            Decimal valorRealFatura = bill.obterValorRealFatura();

            if (valorRealFatura > 0) {
                this.mapFaturasEmAberto.put(bill.id, bill);
                this.mapFaturasValoresReais.put(bill.id, valorRealFatura);
            }
        }

    }

    private void cancelarFaturasAbatidasVindi() {
        for (String billId : this.mapFaturasValoresAbatidos.keySet()) {
            FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.excluirFatura(billId);
            
            if (String.isNotEmpty(billResponse?.bill?.period?.id)) { this.mapFaturasCanceladas.put(billId, billResponse.bill.period.id); }
        }
    }

    private void aplicarDescontoVindi(String productItemId, Decimal valorDesconto, Integer ciclos) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueOf(productItemId);
        desconto.discount_type = valorDesconto == null ? 'percentage' : 'amount';
        desconto.percentage = valorDesconto == null ? '100' : null;
        desconto.amount = valorDesconto != null ? valorDesconto : null;
        desconto.cycles = ciclos;
        this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }

    private void reemitirFaturasAbatidasVindi(String periodId) { 
        this.faturaVindiCallout.emitirFaturaNoPeriodo(periodId);
    }

    private void consumirCreditoParaAbatimentoDeFaturas() {
        this.listOrdenarFatura.sort();

        this.parametroProcesso.valorAbatimentoFaturas = 0;

        for (OrdenarFatura fatura : this.listOrdenarFatura) {
            Decimal valorRealFatura = this.mapFaturasValoresReais.get(fatura.billExtension.Id);
            Decimal valorAbatido = this.parametroProcesso.credito - valorRealFatura <= 0 ? this.parametroProcesso.credito : valorRealFatura;
            this.parametroProcesso.credito -= valorAbatido;

            if (valorAbatido > 0) { 
                this.mapFaturasValoresAbatidos.put(fatura.billExtension.Id, valorAbatido);
                this.parametroProcesso.valorAbatimentoFaturas += valorAbatido; 
            }
            
            if (this.parametroProcesso.credito == 0) { break; }
        }
    }

    private void aplicarDescontoNasFaturasAbatidas() { 
        Integer ciclos = 1; // ciclos padrão utilizado para abatimento full e parcial de faturas

        for (String billId : this.mapFaturasValoresAbatidos.keySet()) {
            String faturaCancelada = this.mapFaturasCanceladas.get(billId); // bill period id retornado do cancelamento da fatura da Vindi, precisa desse valor para realizar a aplicação do desconto e reemitir a fatura.
            Set<String> productItemIds = obterProductItemIds(billId); // product item ids retornados da fatura na consulta de faturas em aberto da Vindi
            Boolean faturaLiquidada = faturaSeraLiquidada(billId);

            if (String.isNotEmpty(faturaCancelada)) {
                // abatimento total - desconto de 100%
                if (faturaLiquidada) {
                    for (String productItemId : productItemIds) {
                        aplicarDescontoVindi(productItemId, null, ciclos);
                    }
                    
                    reemitirFaturasAbatidasVindi(faturaCancelada);
                    continue;
                }

                // abatimento parcial - desconto monetário
                for (String productItemId : productItemIds) {
                    Decimal amount = this.mapFaturasValoresAbatidos.get(billId) / productItemIds.size();
                    aplicarDescontoVindi(productItemId, amount, ciclos);
                }

                reemitirFaturasAbatidasVindi(faturaCancelada);
            }
        }
    }

    private Boolean possuiCredito() {
        return this.parametroProcesso.credito > 0;
    }

    private Boolean possuiFaturasEmAberto() {
        return this.mapFaturasEmAberto.size() > 0;
    }

    private Boolean faturaSeraLiquidada(String billId) {
        return this.mapFaturasValoresReais.get(billId) == this.mapFaturasValoresAbatidos.get(billId);
    }

    private Boolean existeAlgumaFaturaAbatidaParcialmente() {
        for (String billId : this.mapFaturasValoresAbatidos.keySet()) {
            if (!faturaSeraLiquidada(billId)) {
                return true;
            }
        }

        return false;
    }

    private Set<String> obterProductItemIds(String billId) {
        Set<String> productItemIds = new Set<String>();
        for (FaturaVindiCallout.BillItem billItem : this.mapFaturasEmAberto.get(billId).bill_items) {
            productItemIds.add(billItem.product_item.id);
        }
        return productItemIds;
    }

    @TestVisible
    private Decimal obterValorCredito() {
        return this.parametroProcesso.credito;
    }

    // valor de desconto para as faturas futuras (caso sobre crédito para abatimento das faturas em aberto)
    private Decimal calcularValorDesconto() {

        if ((this.assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c / 12) * (this.novaQuantidadeDiarias) > (this.parametroProcesso.credito / this.ciclosRestantes)) {
            return this.parametroProcesso.credito / this.ciclosRestantes;
        }

        return (this.assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c / 12) * this.novaQuantidadeDiarias;
    }

    public class OrdenarFatura implements Comparable { 
        public FaturaVindiCallout.BillExtension billExtension;

        public OrdenarFatura(FaturaVindiCallout.BillExtension billExtension) {
            this.billExtension = billExtension;
        }
        
        public Integer compareTo(Object compareTo) {
            OrdenarFatura compareFatura = (OrdenarFatura) compareTo;
    
            if (this.billExtension.due_at > compareFatura.billExtension.due_at) { return 2; }

            if (this.billExtension.due_at == compareFatura.billExtension.due_at) {
                if (this.billExtension.period.cycle > compareFatura.billExtension.period.cycle) { return 1; }
                return 0;
            }
    
            return -1;       
        }
    }
}
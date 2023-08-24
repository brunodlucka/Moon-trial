/**
 * Classe utilizada para aplicação de desconto em uma assinatura na Vindi, com base nas faturas em aberto do cliente. 
 * Autor: Leonardo Barão
 * Data: 23/08/2023
 */
public class AplicarDescontoAssinaturaVindiUseCase {
    Log log;

    SBQQ__Subscription__c assinatura;

    Decimal credito;
    Integer novaQuantidadeDiarias;
    Integer ciclosRestantes;

    Map<String, FaturaVindiCallout.BillExtension> mapFaturasEmAberto;
    Map<String, Decimal> mapFaturasValoresReais;
    Map<String, Decimal> mapFaturasValoresAbatidos;
    Map<String, String> mapFaturasCanceladas;

    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    FaturaVindiCallout faturaVindiCallout;

    public AplicarDescontoAssinaturaVindiUseCase(SBQQ__Subscription__c assinatura, Log log, Decimal credito, Integer novaQuantidadeDiarias, Integer ciclosRestantes) {
        this.log = log;
        this.assinatura = assinatura;
        this.credito = credito;
        this.novaQuantidadeDiarias = novaQuantidadeDiarias;
        this.ciclosRestantes = ciclosRestantes;
        this.mapFaturasEmAberto = new Map<String, FaturaVindiCallout.BillExtension>();
        this.mapFaturasValoresReais = new Map<String, Decimal>();
        this.mapFaturasValoresAbatidos = new Map<String, Decimal>();
        this.mapFaturasCanceladas = new Map<String, String>();

        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
    }

    public void executar() {
        try {
            String customerVindiId = this.assinatura.SBQQ__Account__r?.Id_Vindi__c;

            if (String.isEmpty(customerVindiId)) { throw new GenericException('A conta não possui Id Vindi para realizar essa operação'); }
            
            obterFaturasEmAbertoVindi(customerVindiId);

            if (possuiCredito() && possuiFaturasEmAberto()) {
                consumirCreditoParaAbatimentoDeFaturas();
                cancelarFaturasAbatidasVindi();
                aplicarDescontoNasFaturasAbatidas();
                reemitirFaturasAbatidasVindi();
            }
            
            // aplicar desconto nas parcelas futuras caso ainda tenha crédito
            if (possuiCredito()) {
                String productItemId = this.assinatura.SBQQ__OriginalQuoteLine__r?.IdVindiItemAssinatura__c;

                if (String.isEmpty(productItemId)) { throw new GenericException('A linha de cotação original da assinatura não possui o Id Vindi'); }

                Decimal amount = this.credito / this.ciclosRestantes;
                aplicarDescontoVindi(productItemId, amount, this.ciclosRestantes);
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
            Decimal valorRealFatura = bill.obterValorRealFatura();

            if (valorRealFatura > 0) {
                this.mapFaturasEmAberto.put(bill.id, bill);
                this.mapFaturasValoresReais.put(bill.id, valorRealFatura);
            }
        }

        System.debug('mapFaturasEmAberto: ' + this.mapFaturasEmAberto);
        System.debug('mapFaturasValoresReais: ' + this.mapFaturasValoresReais);
    }

    private void cancelarFaturasAbatidasVindi() {
        for (String billId : this.mapFaturasValoresAbatidos.keySet()) {
            FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.excluirFatura(billId);
            
            if (String.isNotEmpty(billResponse?.bill?.period?.id)) { this.mapFaturasCanceladas.put(billId, billResponse.bill.period.id); }
        }

        System.debug('mapFaturasCanceladas: ' + this.mapFaturasCanceladas);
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

    private void reemitirFaturasAbatidasVindi() { 
        for (String periodId : this.mapFaturasCanceladas.values()) {
            this.faturaVindiCallout.emitirFaturaNoPeriodo(periodId);
        }
    }

    private void consumirCreditoParaAbatimentoDeFaturas() {
        for (String billId : this.mapFaturasValoresReais.keySet()) {
            Decimal valorRealFatura = this.mapFaturasValoresReais.get(billId);
            Decimal valorAbatido = this.credito - valorRealFatura <= 0 ? this.credito : valorRealFatura;
            this.credito -= valorAbatido;

            if (valorAbatido > 0) { this.mapFaturasValoresAbatidos.put(billId, valorAbatido); }
            if (this.credito == 0) { break; }
        }

        System.debug('mapFaturasValoresAbatidos: ' + this.mapFaturasValoresAbatidos);
    }

    private void aplicarDescontoNasFaturasAbatidas() { 
        for (String billId : this.mapFaturasValoresAbatidos.keySet()) {
            Set<String> productItemIds = obterProductItemIds(billId);
            Boolean faturaLiquidada = faturaSeraLiquidada(billId);

            System.debug('aplicando desconto no bill id: ' + billId);
            System.debug('productItemIds: ' + productItemIds);
            System.debug('valor real da fatura: ' + this.mapFaturasValoresReais.get(billId));
            System.debug('valor abatimento fatura: ' + this.mapFaturasValoresAbatidos.get(billId));

            // abatimento total - desconto de 100%
            if (faturaLiquidada) {
                for (String productItemId : productItemIds) {
                    Integer ciclos = this.credito >= 0 ? this.mapFaturasValoresAbatidos.size() : this.mapFaturasValoresAbatidos.size() - 1;
                    aplicarDescontoVindi(productItemId, null, ciclos);
                }
                continue;
            }

            // abatimento parcial - desconto monetário
            for (String productItemId : productItemIds) {
                Integer ciclos = 1;
                //Decimal amount = possuiCredito() ? this.mapFaturasValoresReais.get(billId) / productItemIds.size() : this.credito / productItemIds.size();
                Decimal amount = this.mapFaturasValoresAbatidos.get(billId) / productItemIds.size();
                if (amount > 0) { aplicarDescontoVindi(productItemId, amount, ciclos); }
            }
        }
    }

    private Boolean possuiCredito() {
        return this.credito > 0;
    }

    private Boolean possuiFaturasEmAberto() {
        return this.mapFaturasEmAberto.size() > 0;
    }

    private Boolean faturaSeraLiquidada(String billId) {
        return this.mapFaturasValoresReais.get(billId) == this.mapFaturasValoresAbatidos.get(billId);
    }

    private Set<String> obterProductItemIds(String billId) {
        Set<String> productItemIds = new Set<String>();
        for (FaturaVindiCallout.BillItem billItem : this.mapFaturasEmAberto.get(billId).bill_items) {
            productItemIds.add(billItem.product_item.id);
        }
        return productItemIds;
    }

    public Decimal obterValorCredito() {
        return this.credito;
    }

    // private Decimal calcularValorDesconto() {
    //     if ((this.assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c / 12) * (this.novaQuantidadeDiarias) > (this.credito / this.ciclosRestantes)) {
    //         return this.credito / this.ciclosRestantes;
    //     }

    //     return (this.assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c / 12) * this.novaQuantidadeDiarias;
    // }
}
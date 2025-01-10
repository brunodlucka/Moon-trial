/**
 * Classe utilizada para aplicação de desconto em uma assinatura na Vindi, com base nos itens de manutenção de abatimento de valores (Crédito). 
 * Autor: Leonardo Barão
 * Data: 02/01/2025
 */
public class AplicarDescontoAssinaturaVindiUseCase {
    Log log;

    SBQQ__Subscription__c assinatura;

    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;

    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;

    CaseRepository caseRepo;

    public AplicarDescontoAssinaturaVindiUseCase(SBQQ__Subscription__c assinatura, Log log, Item_de_manutencao__c itemDeManutencaoMulta,
                                                 Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade, Item_de_manutencao__c itemDeManutencaoAbatimentoMulta) {
        this.log = log;
        this.assinatura = assinatura;
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);

        this.itemDeManutencaoMulta = itemDeManutencaoMulta;
        this.itemDeManutencaoAbatimentoMensalidade = itemDeManutencaoAbatimentoMensalidade;
        this.itemDeManutencaoAbatimentoMulta = itemDeManutencaoAbatimentoMulta;
    }

    public void executar() {
        DescontoAssinaturaVindiCallout.DiscountResponse response;            
        String productItemId = this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;

        if (String.isEmpty(productItemId)) { 
            String exceptionMessage = 'A linha de cotação original da assinatura [{0}] não possui o Id Vindi';
            throw new GenericException(String.format(exceptionMessage, new List<String> { this.assinatura.Name }));
        }

        if (this.itemDeManutencaoAbatimentoMensalidade != null) {
            response = aplicarDescontoVindi(productItemId, this.itemDeManutencaoAbatimentoMensalidade.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMensalidade.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMensalidade.IdVindi__c = response?.discount?.id;
        }

        if (this.itemDeManutencaoAbatimentoMulta != null) {
            response = aplicarDescontoVindi(this.itemDeManutencaoMulta.IdVindi__c, this.itemDeManutencaoAbatimentoMulta.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMulta.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMulta.IdVindi__c = response?.discount?.id;
        }
    }

    private DescontoAssinaturaVindiCallout.DiscountResponse aplicarDescontoVindi(String productItemId, Decimal valorDesconto, Integer ciclos) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueOf(productItemId);
        desconto.discount_type = 'amount';
        desconto.amount = valorDesconto;
        desconto.cycles = ciclos;
        return this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }
}
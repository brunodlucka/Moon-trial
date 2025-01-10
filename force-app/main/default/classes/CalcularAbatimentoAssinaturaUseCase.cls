/**
 * UseCase utilizada para calcular os itens de manutenção de abatimentos (descontos) de acordo com o credito gerado pela manutenção da assinatura. 
 * Autor: Leonardo Barão
 * Data: 02/01/2025
 */
public class CalcularAbatimentoAssinaturaUseCase {
    SBQQ__Subscription__c assinatura;
    Case casoManutencao;
    Integer ciclosRestantes;
    Decimal valorCreditoGerado;
    Decimal valorMulta;
    Integer novaQuantidadeDiarias;

    ItemDeManutencaoFactory factoryItem;
    public Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade;
    public Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;

    public CalcularAbatimentoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Case casoManutencao, Decimal valorCreditoGerado, Integer ciclosRestantes, Decimal valorMulta, Integer novaQuantidadeDiarias) {
        this.assinatura = assinatura;
        this.casoManutencao = casoManutencao;
        this.valorCreditoGerado = valorCreditoGerado;
        this.ciclosRestantes = ciclosRestantes;
        this.valorMulta = valorMulta;
        this.novaQuantidadeDiarias = novaQuantidadeDiarias;
    }

    public void executar() {          
        this.factoryItem = new ItemDeManutencaoFactory(this.assinatura, this.casoManutencao);

        Decimal amount = calcularValorAbatimentoMensal();
        Decimal valorTotalAbatimento = (amount * this.ciclosRestantes).setScale(2);
        this.itemDeManutencaoAbatimentoMensalidade = this.factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, this.ciclosRestantes, valorTotalAbatimento, amount);

        this.valorCreditoGerado -= valorTotalAbatimento;

        if (this.valorCreditoGerado > 0 && this.valorMulta > 0) {
            Decimal amountMulta = calcularValorAbatimentoMulta();
            Decimal valorTotalAbatimentoMulta = (amountMulta * this.ciclosRestantes).setScale(2);
            this.itemDeManutencaoAbatimentoMulta = this.factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA, this.ciclosRestantes, valorTotalAbatimentoMulta, amountMulta);
        }
    }

    // valor de abatimento nas mensalidades restantes
    private Decimal calcularValorAbatimentoMensal() {
        if ((this.assinatura.SBQQ__NetPrice__c / this.ciclosRestantes) * this.novaQuantidadeDiarias > (this.valorCreditoGerado / this.ciclosRestantes)) {
            return this.valorCreditoGerado / this.ciclosRestantes;
        }

        return (this.assinatura.SBQQ__NetPrice__c / this.ciclosRestantes) * this.novaQuantidadeDiarias;
    }

    // valor de abatimento na multa
    private Decimal calcularValorAbatimentoMulta() {
        if (this.valorMulta / this.ciclosRestantes > (this.valorCreditoGerado / this.ciclosRestantes)) {
            return this.valorCreditoGerado / this.ciclosRestantes;
        }

        return this.valorMulta / this.ciclosRestantes;
    }
}
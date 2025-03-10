/**
 * UseCase utilizada para calcular os itens de manutenção de abatimentos (descontos) de acordo com o credito gerado pela manutenção da assinatura. 
 * Autor: Leonardo Barão
 * Data: 02/01/2025
 */
public class CalcularAbatimentoAssinaturaUseCase {
    SBQQ__QuoteLine__c linhaProdutoAtual;
    SBQQ__QuoteLine__c linhaProdutoNovo;
    Integer ciclosRestantes;
    Decimal valorCreditoGerado;
    Decimal valorMulta;
    Integer novaQuantidadeDiariasProdutoAtual;
    Integer novaQuantidadeDiariasProdutoNovo;

    Case casoManutencao;

    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__Subscription__c assinaturaNova;

    ItemDeManutencaoFactory factoryItem;
    public Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidadeProdutoAtual;
    public Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidadeProdutoNovo;
    public Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;

    SubscriptionRepository subRepo;

    /**
     * Quando envolver apenas um produto, utilizar o linhaProdutoAtual e passar o linhaProdutoNovo como null.
     * Utilizar o produtoNovo apenas quando for Up/Down, onde será criada uma nova linha de cotação.
     */
    public CalcularAbatimentoAssinaturaUseCase(SBQQ__QuoteLine__c linhaProdutoAtual, SBQQ__QuoteLine__c linhaProdutoNovo, 
                                                Case casoManutencao, Decimal valorCreditoGerado, Integer ciclosRestantes, 
                                                Decimal valorMulta, Integer novaQuantidadeDiariasProdutoAtual, 
                                                Integer novaQuantidadeDiariasProdutoNovo) {
        this.linhaProdutoAtual = linhaProdutoAtual;
        this.linhaProdutoNovo = linhaProdutoNovo;
        this.casoManutencao = casoManutencao;
        this.valorCreditoGerado = valorCreditoGerado;
        this.ciclosRestantes = ciclosRestantes;
        this.valorMulta = valorMulta;
        this.novaQuantidadeDiariasProdutoAtual = novaQuantidadeDiariasProdutoAtual;
        this.novaQuantidadeDiariasProdutoNovo = novaQuantidadeDiariasProdutoNovo;
        this.subRepo = new SubscriptionRepository();

        this.assinaturaAtual = this.subRepo.obterPorLinhasDeCotacaoTodosStatus(new Set<Id> { linhaProdutoAtual.Id })[0];

        if (linhaProdutoNovo != null) 
            this.assinaturaNova = this.subRepo.obterPorLinhasDeCotacao(new Set<Id> { linhaProdutoNovo.Id })[0];

        System.debug('entrada na calc abatimento...');
        System.debug(this.linhaProdutoNovo);
        System.debug(this.ciclosRestantes);
        System.debug(this.novaQuantidadeDiariasProdutoNovo);
    }

    public void executar() {   
        // cria o item de manutencao de abatimento para o produto atual que sofreu downgrade
        if (this.novaQuantidadeDiariasProdutoAtual != null && this.novaQuantidadeDiariasProdutoAtual > 0) {
            this.factoryItem = new ItemDeManutencaoFactory(this.assinaturaAtual, this.casoManutencao);
            Decimal amount = calcularValorAbatimentoMensal(this.linhaProdutoAtual, this.novaQuantidadeDiariasProdutoAtual, this.assinaturaAtual.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c.intValue());
            Decimal valorTotalAbatimento = (amount * this.ciclosRestantes).setScale(2);
            this.itemDeManutencaoAbatimentoMensalidadeProdutoAtual = this.factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, this.ciclosRestantes, valorTotalAbatimento, amount);
            this.valorCreditoGerado -= valorTotalAbatimento;
        }       
        
        // cria o item de manutencao de abatimento para o produto novo que foi selecionado para downgrade
        if (this.valorCreditoGerado > 0) {
            if (this.novaQuantidadeDiariasProdutoNovo != null && this.novaQuantidadeDiariasProdutoNovo > 0) {
                this.factoryItem = new ItemDeManutencaoFactory(this.assinaturaNova, this.casoManutencao);
                Decimal amount = calcularValorAbatimentoMensal(this.linhaProdutoNovo, this.novaQuantidadeDiariasProdutoNovo, this.ciclosRestantes);
                Decimal valorTotalAbatimento = (amount * this.ciclosRestantes).setScale(2);
                this.itemDeManutencaoAbatimentoMensalidadeProdutoNovo = this.factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, this.ciclosRestantes, valorTotalAbatimento, amount);
                this.valorCreditoGerado -= valorTotalAbatimento;
            }
        }

        // cria o item de manutencao de abatimento para a multa gerada
        if (this.valorCreditoGerado > 0 && this.valorMulta > 0) {
            this.factoryItem = new ItemDeManutencaoFactory(this.assinaturaAtual, this.casoManutencao);
            Decimal amountMulta = calcularValorAbatimentoMulta();
            Decimal valorTotalAbatimentoMulta = (amountMulta * this.ciclosRestantes).setScale(2);
            this.itemDeManutencaoAbatimentoMulta = this.factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA, this.ciclosRestantes, valorTotalAbatimentoMulta, amountMulta);
        }
    }

    // valor de abatimento nas mensalidades restantes
    private Decimal calcularValorAbatimentoMensal(SBQQ__QuoteLine__c linhaProduto, Integer novaQuantidadeDiarias, Integer ciclos) {
        Decimal valorMensalVindi = obterNovoValorMensalVindi(linhaProduto.SBQQ__NetPrice__c, ciclos, novaQuantidadeDiarias);
        if (valorMensalVindi > this.valorCreditoGerado / this.ciclosRestantes) {
            return this.valorCreditoGerado / this.ciclosRestantes;
        }

        return valorMensalVindi;
    }

    // valor de abatimento na multa
    private Decimal calcularValorAbatimentoMulta() {
        if (this.valorMulta / this.ciclosRestantes > (this.valorCreditoGerado / this.ciclosRestantes)) {
            return this.valorCreditoGerado / this.ciclosRestantes;
        }

        return this.valorMulta / this.ciclosRestantes;
    }

    private Decimal obterNovoValorMensalVindi(Decimal valorUnitario, Integer ciclosTotais, Integer novaQuantidadeDiarias) {
        return (valorUnitario / ciclosTotais).setScale(2, RoundingMode.DOWN) * novaQuantidadeDiarias;
    }
}
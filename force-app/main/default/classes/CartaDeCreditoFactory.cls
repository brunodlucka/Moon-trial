/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Carta de Credito
 * @Data: 10/05/2022
 */
public class CartaDeCreditoFactory {
    Carta_de_Credito__c cartaDeCredito;
    Parametros parametros;

    public CartaDeCreditoFactory(Parametros parametros) {
        this.parametros = parametros;
        this.cartaDeCredito = new Carta_de_Credito__c();
        this.cartaDeCredito.Caso__c = parametros.caso.Id;
        this.cartaDeCredito.Conta__c = parametros.caso.AccountId;
        this.cartaDeCredito.Valor_inicial__c = parametros.credito;
        this.cartaDeCredito.Data_de_emissao__c = Date.today();
        this.cartaDeCredito.Criado_No_SAP__c = false;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaComplementoDeReserva() {
        this.cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.COMPLEMENTO_RESERVA;
        this.cartaDeCredito.Valor_pago__c = this.parametros.credito;
        return this.cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaCancelamento() {
        
        String origem = this.parametros.motivoDoCancelamento == CartaDeCreditoPickListsValues.COMUNICADO_OBITO ? CartaDeCreditoPickListsValues.COMUNICADO_OBITO : CartaDeCreditoPickListsValues.CANCELAMENTO;

        this.cartaDeCredito.Origem__c = origem;
        this.cartaDeCredito.Valor_pago__c = this.parametros.valorPago;
        this.cartaDeCredito.Valor_total_multas__c = this.parametros.totalMultas?.setScale(2) ?? 0;
        this.cartaDeCredito.Valor_diarias_utilizadas__c = this.parametros.valorDiariasUtilizadas;
        return this.cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaReducao() {
        this.cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        return this.cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaUpgradeDowngrade() {        
        if (this.parametros.caso.Assunto__r.Id_externo__c == IdExternoDeAdministracaodeAssuntos.DOWNGRADE_PLANO) {
            this.cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.DOWNGRADE_PLANO;
        } else {
            this.cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.UPGRADE_PLANO;
        }

        ResgateDeCreditoFactory resgateDeCreditoFactory = new ResgateDeCreditoFactory();
        this.cartaDeCredito.ReconcileAmount_SAP__c = resgateDeCreditoFactory.calcularValorParaUpgradeDowngrade(this.parametros.precoDeListaProduto, 
                                                                                                                this.parametros.novaQntdContratada, 
                                                                                                                this.parametros.credito, 
                                                                                                                this.parametros.ciclosRestantes);
        
        return this.cartaDeCredito;
    }

    public class Parametros {
        public Case caso;
        public Decimal credito;
        public Decimal precoDeListaProduto;
        public Decimal valorPago;
        public Decimal totalMultas;
        public Decimal valorDiariasUtilizadas;
        public Integer novaQntdContratada; 
        public Integer ciclosRestantes;
        public String motivoDoCancelamento;
    }
}
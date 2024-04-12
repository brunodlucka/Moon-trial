/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Carta de Credito
 * @Data: 10/05/2022
 */

public class CartaDeCreditoFactory {
    Carta_de_Credito__c cartaDeCredito;
    CaseRepository caseRepo;
    CartaDeCreditoRepository cartaRepo;

    public CartaDeCreditoFactory() {
        this.cartaDeCredito = new Carta_de_Credito__c();
        this.caseRepo = new CaseRepository();
    }

    private Carta_de_Credito__c criarCartaDeCreditoParaCancelamento(ParametrosCartaDeCredito parametros) {
        cartaDeCredito.Caso__c = parametros.caso.Id;
        cartaDeCredito.Conta__c = parametros.caso.AccountId;
        cartaDeCredito.Data_de_emissao__c = Date.today();
        cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.CANCELAMENTO;
        cartaDeCredito.Valor_pago__c = parametros.valorPago;
        cartaDeCredito.Valor_total_multas__c = parametros.totalMultas.setScale(2);
        cartaDeCredito.Valor_diarias_utilizadas__c = parametros.valorDiariasUtilizadas;
        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaCancelamentoCredito(ParametrosCartaDeCredito parametros) {
        criarCartaDeCreditoParaCancelamento(parametros);
        cartaDeCredito.Valor_inicial__c = parametros.saldo;
        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaCancelamentoDebito(ParametrosCartaDeCredito parametros) {
        criarCartaDeCreditoParaCancelamento(parametros);
        cartaDeCredito.Valor_inicial__c = 0;
        cartaDeCredito.Cancelamento_debito__c = true;
        cartaDeCredito.Criado_No_SAP__c = false;
        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaReducao(ParametrosCartaDeCredito parametros) {
        cartaDeCredito.Caso__c = parametros.caso.Id;
        cartaDeCredito.Conta__c = parametros.caso.AccountId;
        cartaDeCredito.Data_de_emissao__c = Date.today();
        cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        cartaDeCredito.Valor_inicial__c = parametros.credito;
        cartaDeCredito.Data_de_emissao__c = System.today();
        cartaDeCredito.Criado_No_SAP__c = false;

        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaReducaoComValorReconcileAmountCalculado(ParametrosCartaDeCredito parametros) {
        Carta_de_Credito__c cartaDeCredito = criarCartaDeCreditoParaReducao(parametros);
        cartaDeCredito.ReconcileAmount_SAP__c = new ResgateDeCreditoFactory().calcularValorParaReducao(parametros.precoDeListaProduto, parametros.novaQntdContratada, parametros.credito, parametros.ciclosRestantes);
        cartaDeCredito.Criado_No_SAP__c = false;

        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaUpgradeDowngrade(ParametrosCartaDeCredito parametros){
        cartaDeCredito.Caso__c = parametros.caso.Id;
        cartaDeCredito.Conta__c = parametros.caso.AccountId;
        cartaDeCredito.Data_de_emissao__c = Date.today();
        cartaDeCredito.Valor_inicial__c = parametros.credito;
        cartaDeCredito.Data_de_emissao__c = Date.today();
        cartaDeCredito.Criado_No_SAP__c = false;
        
        if (parametros.caso.Assunto__r.Id_externo__c == IdExternoDeAdministracaodeAssuntos.DOWNGRADE_PLANO) {
            cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.DOWNGRADE_PLANO;
        } else {
            cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.UPGRADE_PLANO;
        }
        
        return cartaDeCredito;
    }

    public Carta_de_Credito__c criarCartaDeCreditoParaUpgradeDowngradeComValorReconcileAmountCalculado(ParametrosCartaDeCredito parametros) {
        Carta_de_Credito__c cartaDeCredito = criarCartaDeCreditoParaUpgradeDowngrade(parametros);
        cartaDeCredito.ReconcileAmount_SAP__c = new ResgateDeCreditoFactory().calcularValorParaUpgradeDowngrade(parametros.precoDeListaProduto, parametros.novaQntdContratada, parametros.credito, parametros.ciclosRestantes);
        cartaDeCredito.Criado_No_SAP__c = false;
        
        return cartaDeCredito;
    }

    public class ParametrosCartaDeCredito {
        public Case caso;
        public SBQQ__Subscription__c assinaturaCancelada;
        public Decimal credito;
        public Decimal precoDeListaProduto;
        public Decimal saldo;
        public Decimal valorPago;
        public Decimal totalMultas;
        public Decimal valorDiariasUtilizadas;
        public Integer novaQntdContratada; 
        public Integer ciclosRestantes;
        public String transNumDiariasUtilizadas;
        public String docEntryDiariasUtilizadas;
        public String transNumMulta;
        public String docEntryMulta;
    }
}
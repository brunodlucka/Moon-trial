/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Resgate de Credito
 * @Data: 10/05/2022
 */
public class ResgateDeCreditoFactory {
    Resgate_de_Credito__c resgateCredito;
    Parametros parametros;

    public ResgateDeCreditoFactory() {
        this.parametros = new Parametros();
        this.resgateCredito = new Resgate_de_Credito__c();
    }

    public ResgateDeCreditoFactory(Parametros parametros) {
        this.parametros = parametros;
        this.resgateCredito = new Resgate_de_Credito__c();
        this.resgateCredito.Conta__c = parametros.cartaCredito.Conta__c;
        this.resgateCredito.Carta_de_credito__c = parametros.cartaCredito.Id;
        this.resgateCredito.Resgate__c = parametros.resgate.Id;
    }

    public Resgate_de_Credito__c criarResgateDeCredito() {
        if (this.parametros.valorResgatado != null) {
            this.resgateCredito.Valor_resgatado__c = this.parametros.valorResgatado;
        } else {
            this.resgateCredito.Valor_resgatado__c = calcularValorParaUpgradeDowngrade(this.parametros.precoDeListaProduto, this.parametros.novaQntdContratada, this.parametros.cartaCredito.Valor_inicial__c, this.parametros.ciclosRestantes);
        }
        
        return this.resgateCredito;
    }

    public Decimal calcularValorParaUpgradeDowngrade(Decimal precoDeListaProduto, Integer novaQntdContratada, Decimal credito, Integer ciclosRestantes) {
        if ((precoDeListaProduto / ciclosRestantes * novaQntdContratada) > (credito / ciclosRestantes)) {
            return credito;
        }

        return precoDeListaProduto * novaQntdContratada;
    }

    public class Parametros {
        public Carta_de_Credito__c cartaCredito;
        public Resgate__c resgate;
        public Decimal precoDeListaProduto;
        public Integer novaQntdContratada;
        public Integer ciclosRestantes;
        public Decimal valorResgatado;
    }
}
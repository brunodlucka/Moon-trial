/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Resgate de Credito
 * @Data: 10/05/2022
 */

public class ResgateDeCreditoFactory {

    public Resgate_de_Credito__c criarResgateDeCredito(ParametrosResgateCredito parametros) {
        Integer ciclosRestantes = calcularCiclosRestantes(parametros.cicloAtual,parametros.totalCiclos);
        Resgate_de_Credito__c resgateCredito = new Resgate_de_Credito__c();
        resgateCredito.Conta__c = parametros.cartaCredito.Conta__c;
        resgateCredito.Carta_de_credito__c = parametros.cartaCredito.Id;
        resgateCredito.Resgate__c = parametros.resgate.Id;

        if(parametros.cartaCredito.Origem__c == CartaDeCreditoPickListsValues.REDUCAO_DIARIAS){
            resgateCredito.Valor_resgatado__c = calcularValorParaReducao(parametros.precoDeListaProduto, parametros.novaQntdContratada, parametros.cartaCredito.Valor_inicial__c, ciclosRestantes);
        }else{
            resgateCredito.Valor_resgatado__c = calcularValorParaUpgradeDowngrade(parametros.precoDeListaProduto, parametros.novaQntdContratada, parametros.cartaCredito.Valor_inicial__c, ciclosRestantes);
        }
        return resgateCredito;
    }
    
    public Resgate_de_Credito__c criarResgateDeCreditoParaDescontoManual(ParametrosResgateCredito parametros) {
        Resgate_de_Credito__c resgateCredito = new Resgate_de_Credito__c();
        resgateCredito.Conta__c = parametros.cartaCredito.Conta__c;
        resgateCredito.Carta_de_credito__c = parametros.cartaCredito.Id;
        resgateCredito.Resgate__c = parametros.resgate.Id;
        resgateCredito.Valor_resgatado__c = parametros.valorResgatado;
        return resgateCredito;
    }

    public class ParametrosResgateCredito {
        public Carta_de_Credito__c cartaCredito;
        public Resgate__c resgate;
        public Decimal precoDeListaProduto;
        public Integer novaQntdContratada;
        public Integer cicloAtual;
        public Integer totalCiclos;
        public Decimal valorResgatado;
    }

    public Integer calcularCiclosRestantes(Integer cicloAtual, Integer totalCiclos) {
        return totalCiclos - cicloAtual;
    }

    public Decimal calcularValorParaReducao(Decimal precoDeListaProduto, Integer novaQntdContratada, Decimal credito, Integer ciclosRestantes) {
        if(isNovaMensalidadeMaiorQueCreditoGerado(precoDeListaProduto, novaQntdContratada, credito, ciclosRestantes)){
            return credito;
        }else{
            return (precoDeListaProduto/12) * novaQntdContratada * ciclosRestantes;
        }
    }

    public Boolean isNovaMensalidadeMaiorQueCreditoGerado(Decimal precoDeListaProduto, Integer novaQntdContratada, Decimal credito, Integer ciclosRestantes) {
        return (precoDeListaProduto/12) * (novaQntdContratada) > (credito/ciclosRestantes);
    }

    public Decimal calcularValorParaUpgradeDowngrade(Decimal precoDeListaProduto, Integer novaQntdContratada, Decimal credito, Integer ciclosRestantes) {
        if((precoDeListaProduto / ciclosRestantes * novaQntdContratada) > (credito/ciclosRestantes)) {
            return credito;
        }else{
            return precoDeListaProduto * novaQntdContratada;
        }
    }
}
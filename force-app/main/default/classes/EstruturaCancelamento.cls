/**
 * @Author: Bruno Pereira
 * @Descrição: Estrutura de recebimento de dados do fluxo
 *             para que seja iniciado o processo de 
 *             cancelamento de Assinaturas.
 * @Data: 10/03/2022
 */

global class EstruturaCancelamento {
    @AuraEnabled
    global String subscriptionId {get; set;}

    @AuraEnabled
    global String casoId{get; set;}

    @AuraEnabled
    global Integer diariasUtilizadas{get; set;}

    @AuraEnabled
    global Decimal multaNaoCompensatoria{get; set;}

    @AuraEnabled
    global Decimal multaPermanenciaMinima{get; set;}

    @AuraEnabled
    global Decimal valorPago{get; set;}

    @AuraEnabled
    public String motivoCancelamento{get; set;}

    @AuraEnabled
    global Decimal saldoFinal{get; set;}

    @AuraEnabled
    global Integer numAssinaturasAtivas{get; set;}

    @AuraEnabled
    global Decimal multaAdesao{get; set;}

    @AuraEnabled
    global Decimal debitosPendentes{get; set;}

    @AuraEnabled
    global List<String> idsMultasEmAberto{get; set;}
    
    @AuraEnabled
    global String tipoCancelamento{get; set;}//
	
    @TestVisible
    public EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso converterPara() {
        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
        
        parametros.subscriptionId = this.subscriptionId;
        parametros.casoId = this.casoId;
        parametros.diariasUtilizadas = this.diariasUtilizadas;
        parametros.multaNaoCompensatoria = this.multaNaoCompensatoria;
        parametros.multaPermanenciaMinima = this.multaPermanenciaMinima;
        parametros.valorPago = this.valorPago;
        parametros.motivoCancelamento = this.motivoCancelamento;
        parametros.saldoFinal = this.saldoFinal;
        parametros.numAssinaturasAtivas = this.numAssinaturasAtivas;
        parametros.multaAdesao = this.multaAdesao;
        parametros.debitosPendentes = this.debitosPendentes;
        parametros.cancelamentoTotalOuParcial = this.tipoCancelamento;

        if(this.idsMultasEmAberto != null) {
            parametros.idsMultasEmAberto = this.idsMultasEmAberto;
        }
        return parametros;
    }
}
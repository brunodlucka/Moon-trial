/**
 * Controller utilizada para calcular a quantidade máxima de parcelas e o valor total do complemento. 
 * Essa Controller é utilizada pelo LWC complementoReserva retornando as informações necessárias para popular o combo de parcelas referente ao complemento. 
 * Autor: Leonardo Barão
 * Data: 18/07/2024
 */
public without sharing class ComplementoReservaController {

    @AuraEnabled
    public static Payload gerarInfoComplementoReserva(Payload payload) {
        try {
            verificaExistenciaDasInformacoesDeEntrada(payload);
            calcularValorComplemento(payload);
            calculaQuantidadeMaximaParcelas(payload);

            return payload;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static void verificaExistenciaDasInformacoesDeEntrada(Payload payload) {
        if (payload == null) throw new GenericException('O payload de entrada não pode ser vazio');
        if (payload.dtCheckIn == null) throw new GenericException('A data de check-in não pode ser vazio');
        if (payload.dtProximoVencimento == null) throw new GenericException('A data do próximo vencimento não pode ser vazio');
        if (payload.valorConsumidoReserva == null || payload.valorConsumidoReserva <= 0) throw new GenericException('O valor consumido da reserva precisa ser maior que 0');
        if (payload.valorTotalReserva == null || payload.valorTotalReserva <= 0) throw new GenericException('O valor total da reserva precisa ser maior que 0');
    }

    private static void calcularValorComplemento(Payload payload) {
        Decimal targetRecebimento = ParametrosReserva__mdt.getInstance('ComplementoReserva').TargetRecebimento__c;
        if (targetRecebimento == null) throw new GenericException('Não foi possível obter o valor mínimo de complemento para recebimento');

        Decimal targetParcela = ParametrosReserva__mdt.getInstance('ComplementoReserva').TargetParcela__c;
        if (targetParcela == null) throw new GenericException('Não foi possível obter o valor mínimo da parcela do complemento');
        
        Decimal margemComplemento = ParametrosReserva__mdt.getInstance('ComplementoReserva').Margem__c;
        if (margemComplemento == null) throw new GenericException('Não foi possível obter a margem para ser aplicada no complemento de reserva');

        Decimal valorComplemento = payload.valorTotalReserva - payload.valorConsumidoReserva;
        if (valorComplemento <= 0) throw new GenericException('O valor do complemento da reserva precisa ser maior que 0');
        
        payload.valorTargetRecebimento = targetRecebimento;
        payload.valorTargetParcela = targetParcela;
        payload.valorTotalComplemento = ((100 + margemComplemento) / 100 * valorComplemento).setScale(2);
    }

    private static void calculaQuantidadeMaximaParcelas(Payload payload) {
        Date dataAtual = Date.today();

        Decimal diasAntProxVenc = ParametrosReserva__mdt.getInstance('ComplementoReserva').DiasAntecedentesProximoVencimento__c ?? 0;
        diasAntProxVenc *= -1;

        Date dtProximoVencimentoCalculado = payload.dtProximoVencimento.addDays(diasAntProxVenc.intValue());
        Integer qtdParcelas = dtProximoVencimentoCalculado.monthsBetween(payload.dtCheckIn);
        
        if (dtProximoVencimentoCalculado.month() <= dataAtual.month()) qtdParcelas--;
        if (dtProximoVencimentoCalculado.day() <= payload.dtCheckIn.day()) qtdParcelas++;

        if (qtdParcelas < 1) qtdParcelas = 1;

        if (payload.valorTotalComplemento < payload.valorTargetRecebimento) {
            payload.quantidadeMaximaParcelas = 0;
            return;
        }

        // if (payload.valorTotalComplemento >= payload.valorTargetRecebimento) {
        Integer parcelasMax = (payload.valorTotalComplemento / payload.valorTargetParcela).intValue();
        parcelasMax = parcelasMax == 0 ? 1 : parcelasMax;
        payload.quantidadeMaximaParcelas = parcelasMax < qtdParcelas ? parcelasMax : qtdParcelas;
        // }
    }

    public class Payload {
        // devolver pro LWC
        @AuraEnabled public Integer quantidadeMaximaParcelas {get;set;}
        @AuraEnabled public Decimal valorTotalComplemento {get;set;}
        @AuraEnabled public Decimal valorTargetRecebimento {get;set;}
        @AuraEnabled public Decimal valorTargetParcela {get;set;}
        
        // receber do LWC
        @AuraEnabled public Decimal valorTotalReserva {get;set;}
        @AuraEnabled public Decimal valorConsumidoReserva {get;set;}
        @AuraEnabled public Date dtCheckIn {get;set;}
        @AuraEnabled public Date dtProximoVencimento {get;set;}
    }
}
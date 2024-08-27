@isTest
public class ComplementoReservaControllerTest {
    
    @isTest
    static void deveGerarInfoComplementoReservaTest() {        
        ComplementoReservaController.Payload payload = new ComplementoReservaController.Payload();
        payload.dtCheckIn = Date.today().addMonths(3);
        payload.dtProximoVencimento = Date.today().addMonths(1);
        payload.valorTotalReserva = 1000;
        payload.valorConsumidoReserva = 500;

        Test.startTest();
        ComplementoReservaController.Payload payloadRetorno = ComplementoReservaController.gerarInfoComplementoReserva(payload);
        Test.stopTest();

        Assert.isNotNull(payloadRetorno.valorTotalComplemento);
        Assert.isNotNull(payloadRetorno.valorTargetRecebimento);
        Assert.isTrue(payloadRetorno.quantidadeMaximaParcelas > 0);
    }
}
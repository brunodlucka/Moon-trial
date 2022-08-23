public class AnteciparParcelasControllerFixtures {
    public static MultiHttpCalloutMock criarMocksDeCallouts () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        HttpCalloutMock criarPeriodoNaAssinaturaMock = AssinaturaVindiCalloutFixtures.criarMockCriarPeriodoNaAssinaturaVindi();
        HttpCalloutMock emitiFaturaNoPeriodoMock = FaturaVindiCalloutFixtures.criarMockEmitirFaturaNoPeriodo();

        mock.addRequestMock('callout:Vindi/subscriptions/146810/renew', criarPeriodoNaAssinaturaMock);
        mock.addRequestMock('callout:Vindi/periods/7515203/bills', emitiFaturaNoPeriodoMock);
        
        return mock;
    }
}
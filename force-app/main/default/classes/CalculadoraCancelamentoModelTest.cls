@isTest
public class CalculadoraCancelamentoModelTest {

    @isTest
    public static void criarInstanciaDoModeloTest() {
        Test.startTest();
        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = new SBQQ__Subscription__c();
        model.debitosPendentes = 0;
        model.valorDiariasUtilizadas = 0;
        model.idsMultasEmAberto = new List<String>();
        model.multaNaoCompensatoria = 0;
        model.ciclosPagos = 0;
        model.totalCiclos = 0;
        model.valorPago = 0;
        model.saldoFinal = 0;
        Test.stopTest();

        Assert.isNotNull(model);
        Assert.isNotNull(model.assinatura);
        Assert.isNotNull(model.debitosPendentes);
        Assert.isNotNull(model.valorDiariasUtilizadas);
        Assert.isNotNull(model.idsMultasEmAberto);
        Assert.isNotNull(model.multaNaoCompensatoria);
        Assert.isNotNull(model.ciclosPagos);
        Assert.isNotNull(model.totalCiclos);
        Assert.isNotNull(model.valorPago);
        Assert.isNotNull(model.saldoFinal);
    }
}
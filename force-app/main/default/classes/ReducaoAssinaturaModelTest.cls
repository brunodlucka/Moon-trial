@isTest
public class ReducaoAssinaturaModelTest {

    @isTest
    public static void criarInstanciaDoModeloTest() {
        
        Test.startTest();
        ReducaoAssinaturaModel model = new ReducaoAssinaturaModel();
        model.assinatura = new SBQQ__Subscription__c();
        model.novaQuantidadeDeDiariasContratadas = 0;
        model.cicloAtual = '2/12';
        model.novoValorTotal = 0.00;
        model.valorDoCredito = 0.00;
        model.novaQuantidadeDiariaNaoUtilizadas = 0;
        model.valorDaMulta = 0.00;
        model.novoValorMensal = 0.00;
        model.valorMensal = 0.00;
        model.valorTotal = 0.00;
        model.novaMensalidadeBruto = 0;
        model.totalCreditoRestante = 0;
        model.totalDebitoRestante = 0;
        Test.stopTest();

        Assert.isNotNull(model);
        Assert.isNotNull(model.assinatura);
        Assert.isNotNull(model.novaQuantidadeDeDiariasContratadas);
        Assert.isNotNull(model.cicloAtual);
        Assert.isNotNull(model.novoValorTotal);
        Assert.isNotNull(model.valorDoCredito);
        Assert.isNotNull(model.novaQuantidadeDiariaNaoUtilizadas);
        Assert.isNotNull(model.valorDaMulta);
        Assert.isNotNull(model.novoValorMensal);
        Assert.isNotNull(model.valorMensal);
        Assert.isNotNull(model.valorTotal);
        Assert.isNotNull(model.novaMensalidadeBruto);
        Assert.isNotNull(model.totalCreditoRestante);
        Assert.isNotNull(model.totalDebitoRestante);
    }
}
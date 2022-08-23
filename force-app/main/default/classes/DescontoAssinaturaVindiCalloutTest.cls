/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da DescontoAssinaturaVindiCallout
 * @Data: 22/12/2021
 */

@isTest
public class DescontoAssinaturaVindiCalloutTest {

    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Account conta = TestUtils.criarConta(true);
    }

    @isTest
    public static void adicionarDescontoNaAssinaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostDiscountResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = 813532;
        desconto.discount_type = 'amount';
        desconto.amount = 129.16;
        desconto.cycles = 8;
        desconto.quantity = 1;
        desconto.percentage = null;
        desconto.product_item = null;
        desconto.status = null;

        Test.startTest();
        Log log = new Log();
        DescontoAssinaturaVindiCallout descontoVindiCallout = new DescontoAssinaturaVindiCallout(log);
        DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoVindiCallout.adicionarDescontoNaAssinatura(desconto);
        descontoVindiCallout.salvarLogs(conta.Id);
        Test.stopTest();

        System.assertEquals('73563', descontoResponse.discount.id);
        System.assertEquals('amount', descontoResponse.discount.discount_type);
        System.assertEquals(1, descontoResponse.discount.quantity);
        System.assertEquals(8, descontoResponse.discount.cycles);
        System.assertEquals(null, descontoResponse.discount.percentage);
        System.assertEquals('2021-12-22T14:21:10.000-03:00', descontoResponse.discount.created_at);
        System.assertEquals('2021-12-22T14:21:10.000-03:00', descontoResponse.discount.updated_at);
        System.assertEquals(813532, descontoResponse.discount.product_item.id);
        System.assertEquals(160010, descontoResponse.discount.product_item.product.id);
        System.assertEquals('Básico Triplo', descontoResponse.discount.product_item.product.name);
        System.assertEquals(null, descontoResponse.discount.product_item.product.code);
    }
}
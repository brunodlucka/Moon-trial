@isTest
public class CartaCreditoPdfControllerTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = testUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c cartaCredito = TestUtils.criarCartaDeCredito(caso, 500);
        insert cartaCredito;
    }
    @isTest
    static void controllerTest(){
        Carta_de_Credito__c cartaId = [Select Id From Carta_de_Credito__c Limit 1];

        PageReference pageRef = Page.CartaCreditoPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('cartaCreditoId', cartaId.Id);
        Test.setCurrentPage(pageRef);

        CartaCreditoPdfController instance = new CartaCreditoPdfController();
        System.assert(instance.carta.Valor_disponivel__c == 500);
    }

    @isTest
    static void mesPorExtensoTest(){
        Carta_de_Credito__c cartaId = [Select Id From Carta_de_Credito__c Limit 1];

        PageReference pageRef = Page.CartaCreditoPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('cartaCreditoId', cartaId.Id);
        Test.setCurrentPage(pageRef);

        CartaCreditoPdfController instance = new CartaCreditoPdfController();
        System.assert(instance.mesPorExtenso(1) == 'Janeiro');
        System.assert(instance.mesPorExtenso(2) == 'Fevereiro');
        System.assert(instance.mesPorExtenso(3) == 'Março');
        System.assert(instance.mesPorExtenso(4) == 'Abril');
        System.assert(instance.mesPorExtenso(5) == 'Maio');
        System.assert(instance.mesPorExtenso(6) == 'Junho');
        System.assert(instance.mesPorExtenso(7) == 'Julho');
        System.assert(instance.mesPorExtenso(8) == 'Agosto');
        System.assert(instance.mesPorExtenso(9) == 'Setembro');
        System.assert(instance.mesPorExtenso(10) == 'Outubro');
        System.assert(instance.mesPorExtenso(11) == 'Novembro');
        System.assert(instance.mesPorExtenso(12) == 'Dezembro');
    }
}
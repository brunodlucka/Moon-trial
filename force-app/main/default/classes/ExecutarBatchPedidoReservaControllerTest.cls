@isTest
public with sharing class ExecutarBatchPedidoReservaControllerTest {
    @isTest 
    public static void executarBatchTest(){
        Test.startTest();
        ExecutarBatchPedidoReservaController.executarBatch();
        Test.stopTest();
    }
}
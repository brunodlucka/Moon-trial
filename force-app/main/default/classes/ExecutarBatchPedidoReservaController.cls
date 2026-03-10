global without sharing class ExecutarBatchPedidoReservaController {

    @InvocableMethod(label='Executar Batch')
    public static void executarBatch(){
        Database.executeBatch(new CriarPedidoReservaSAPScheduler(), 1);
    }

}
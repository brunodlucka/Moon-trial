public without sharing class BatchCarrinhoDeReservaExclusao implements Database.Batchable<sObject>, Schedulable {

    public class BatchCarrinhoDeReservaExclusaoException extends Exception {}

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this);
    }

    public List<CarrinhoReserva__c> start(Database.BatchableContext bc) {
        return new CarrinhoDeReservaRepository().obterCarrinhosParaExcluir();
    }

    public void execute(Database.BatchableContext bc, List<CarrinhoReserva__c> carrinhosReserva){
        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();
        try {
            carrinhoRepo.excluir(carrinhosReserva);
        } catch (Exception ex) {
            throw new BatchCarrinhoDeReservaExclusaoException('Ocorreu um erro ao tentar deletar registros!', ex);
        }
    }

    public void finish(Database.BatchableContext bc) {}
}
//Teste: BatchCobrancaRejeitadaVindiTest
public without sharing class BatchCobrancaRejeitadaVindi implements Database.Batchable<sObject>, Schedulable {
    
    public class BatchCobrancaRejeitadaVindiException extends Exception {}

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this);  
    }

    public List<CobrancaRejeitadaVindi__b> start(Database.BatchableContext bc) {

        if(Test.isRunningTest()){
            return BatchCobrancaRejeitadaVindiTest.obterCobrancaRejeitadaVindiTeste();
        }
        return [SELECT IdVindiFatura__c, Conta__c, Conta__r.Id, DataDaCobranca__c, DataParaCriacaoDoCaso__c, ValorDaFatura__c, VencimentoDaFatura__c, FormaDePagamento__c, MensagemDoGateway__c FROM CobrancaRejeitadaVindi__b];
    }

    public void execute(Database.BatchableContext bc, List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasLista){

        List<CobrancaRejeitadaVindi__b> cobrancasQueDevemCriarCaso = new List<CobrancaRejeitadaVindi__b>();

        for (CobrancaRejeitadaVindi__b cobranca : cobrancasRejeitadasLista) {
            // if(cobranca.DataParaCriacaoDoCaso__c <= System.today()){
            //     cobrancasQueDevemCriarCaso.add(cobranca);
            // }

            // if (cobranca.IdVindiFatura__c != '16089925') {
            //     cobrancasQueDevemCriarCaso.add(cobranca);
            // }

            cobrancasQueDevemCriarCaso.add(cobranca);
        }

        if(cobrancasQueDevemCriarCaso.size() > 0){
            CobrancaRejeitadaVindiUseCase useCase = new CobrancaRejeitadaVindiUseCase();
            useCase.criarCasoDeInadimplencia(cobrancasQueDevemCriarCaso);
        }
    }

    public void finish(Database.BatchableContext bc) {}
}
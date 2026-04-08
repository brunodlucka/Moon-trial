/**
 * @description       : Batch responsável por buscar QuoteLines elegíveis e disparar o reprocessamento de descontos na Vindi
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 04-02-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class ReprocessamentoVindiScheduler
    implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {

    private QuoteLineRepository quoteLineRepository;

    public ReprocessamentoVindiScheduler() {
        this.quoteLineRepository = new QuoteLineRepository();
    }

    public List<SBQQ__QuoteLine__c> start(Database.BatchableContext bc) {
        return this.quoteLineRepository.obterQuoteLinesParaPreencherIdDesconto();
    }

    public void execute(Database.BatchableContext bc, List<SBQQ__QuoteLine__c> scope) {
        new ReprocessamentoVindiUseCase(scope).iniciar();
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('✅ Batch finalizado');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 50);
    }
}
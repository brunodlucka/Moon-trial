/**
 * Classe Batch que realiza o processo de apropriação de ativos expirados de uma lista de assinaturas.
 * Atualmente está processando 1 assinatura por vez dentro do método execute.
 * Autor: Leonardo Barão
 * Data: 05/10/2023
 */
public class ApropriacaoAtivosExpiradosBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    AssetRepository assetRepo;
    SubscriptionRepository subRepo;

    public ApropriacaoAtivosExpiradosBatch() {
        this.assetRepo = new AssetRepository();
        this.subRepo = new SubscriptionRepository();
    } 
    
    public List<SBQQ__Subscription__c> start(Database.BatchableContext bc) {
        Set<Id> assinaturaIds = new Set<Id>();
        for (AggregateResult aggResult : this.assetRepo.obterAtivosExpiradosParaApropriacao()) {
            assinaturaIds.add(String.valueOf(aggResult.get('SBQQ__CurrentSubscription__c')));
        }

        return this.subRepo.obterPorId(assinaturaIds);
    }
    
    public void execute(Database.BatchableContext bc, List<SBQQ__Subscription__c> assinaturas) {
        if (!assinaturas.isEmpty()) {
            SBQQ__Subscription__c assinatura = assinaturas.get(0);
            System.debug('Assinatura ' + assinatura.Name + ' iniciando processamento...');
            new ApropriacaoAtivosExpiradosUseCase(assinatura).executar();
        }
    }   
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch de apropriação de ativos expirados finalizado.');
    }
}
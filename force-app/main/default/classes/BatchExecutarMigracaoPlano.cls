/**
 * Batch para executar a migração de planos com base no Preview.
 * Precisa ocorrer com limite de 20 por conta das chamadas posteriores na Vindi pelo evento de plataforma chamado no final do processo.
 * Autor: Leonardo Barão
 * Data: 24/09/2024
 */
global class BatchExecutarMigracaoPlano implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public List<MigracaoPlano__b> start(Database.BatchableContext bc) {
        return !Test.isRunningTest() ? obterSubsPreviewParaMigrar() : new List<MigracaoPlano__b> { gerarItemMigracaoTest() };
    }

    public void execute(Database.BatchableContext bc, List<MigracaoPlano__b> scope) {
        if (!scope.isEmpty()) {
            MigracaoPlano__b itemMigracao = scope[0];
            try {
                if (!Test.isRunningTest()) System.debug('Iniciando migração de plano -> ' + itemMigracao.AssinaturaAtual__r.Name);
                new ExecutarMigracaoPlano(itemMigracao).executar();
                if (!Test.isRunningTest()) System.debug('Finalizando migração de plano -> ' + itemMigracao.AssinaturaAtual__r.Name);
            } catch(Exception ex) {
                if (!Test.isRunningTest()) System.debug('Exception -> ' + itemMigracao.AssinaturaAtual__r.Name);
                System.debug('Exception Message -> ' + ex.getMessage());
                System.debug('Exception StackTrace -> ' + ex.getStackTraceString());

                Log log = new Log();
                log.excecaoSemSalvar(ex);
                if (!Test.isRunningTest()) log.setContaId(itemMigracao.AssinaturaAtual__r.SBQQ__Account__c);
                log.salvar();
            }
        }
    }

    @TestVisible
    public MigracaoPlano__b gerarItemMigracaoTest() {
        MigracaoPlano__b itemMigracao = new MigracaoPlano__b(
            AssinaturaAtual__c = 'a1B88000001p2laEAA'
        );
        return itemMigracao;
    }

    public void finish(Database.BatchableContext bc) { 
        List<MigracaoPlano__b> subsMigracao = obterSubsPreviewParaMigrar();
        if (!subsMigracao.isEmpty()) System.scheduleBatch(new BatchExecutarMigracaoPlano(), 'Job Executar Migração de Planos - Dinamico', 2, 1);
    }

    private List<MigracaoPlano__b> obterSubsPreviewParaMigrar() {
        /** obter as assinaturas que estão no MigracaoPlanoRealizado */
        Set<Id> subsIds = new Set<Id>();
        List<MigracaoPlanoRealizado__b> subsMigradas = [SELECT AssinaturaAtual__c FROM MigracaoPlanoRealizado__b];
        for (MigracaoPlanoRealizado__b itemRealizado : subsMigradas) {
            subsIds.add(itemRealizado.AssinaturaAtual__c);
        }

        return [SELECT 
                    AssinaturaAtual__c,
                    AssinaturaAtual__r.Name,
                    AssinaturaAtual__r.SBQQ__Account__c,
                    QuantidadeTotal__c,
                    QuantidadeDisponivel__c,
                    QuantidadeReservada__c,
                    ProdutoNovo__c,
                    ProdutoNovo__r.Name,
                    NovaQuantidadeTotal__c,
                    NovaQuantidadeRenovacao__c,
                    NovaQuantidadeDisponivel__c,
                    NovaQuantidadeReservada__c
                FROM MigracaoPlano__b
                WHERE AssinaturaAtual__c NOT IN: subsIds
                LIMIT 40];
    }
}
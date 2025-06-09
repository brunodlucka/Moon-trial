global class BatchBOsMigracaoReSAP implements Database.Batchable<SObject>, Database.AllowsCallouts, Queueable{

    private List<ManipulacaoMassivaAuxiliarBO__b> registrosAuxiliaresParaExluir;

    public BatchBOsMigracaoReSAP(List<ManipulacaoMassivaAuxiliarBO__b> registrosAuxiliares) {
       this.registrosAuxiliaresParaExluir = registrosAuxiliares;
    }

    public BatchBOsMigracaoReSAP() {}

    public List<ManipulacaoMassivaAuxiliarBO__b> start(Database.BatchableContext bc) {
        return obterRegistrosParaProcessamento();
    }

    public void execute(Database.BatchableContext bc, List<ManipulacaoMassivaAuxiliarBO__b> scope) {

        if (!scope.isEmpty()) {

            try {

                List<ManipulacaoMassivaAuxiliarBO__b> registrosParaDeletar = new List<ManipulacaoMassivaAuxiliarBO__b>();

                System.debug('<<<< Iniciando preenchimento migracao ReSAP. >>>>');

                String ids = '';
                Map<String, ManipulacaoMassivaAuxiliarBO__b> manipulacaoMassivaPorId = new Map<String, ManipulacaoMassivaAuxiliarBO__b>(); 

                for (ManipulacaoMassivaAuxiliarBO__b aux : scope) {

                    ids += aux.Cliente__r.Id_Assinatura_Vindi__c + ';';

                    if (Test.isRunningTest()) {
                        manipulacaoMassivaPorId.put('904089', aux);
                    }

                    manipulacaoMassivaPorId.put(aux.Cliente__r.Id_Assinatura_Vindi__c, aux);
                }

                if(Test.isRunningTest()) {
                    ids = '904089';
                }

                ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout();
                ProdutoAssinaturaVindiCallout.MigracaoResponse itemResp = produtoAssinaturaVindiCallout.obterPorAssinaturaMigracao(ids);

                if (itemResp != null && !itemResp.results.isEmpty()) {
                    for (ProdutoAssinaturaVindiCallout.ItemDeMigracao itemDeMigracao : itemResp.results) {
                        ManipulacaoMassivaAuxiliarBO__b auxiliar = manipulacaoMassivaPorId.get(itemDeMigracao.subscription_id);
                        Boolean retorno = new PopularObjetosMigracaoReSAP(auxiliar, itemDeMigracao).executar();

                        if(retorno){    
                            ManipulacaoMassivaAuxiliarBO__b auxiliarParaDeletar = new ManipulacaoMassivaAuxiliarBO__b();
                            auxiliarParaDeletar.Cliente__c = auxiliar.Cliente__c;
                            registrosParaDeletar.add(auxiliarParaDeletar);
                        }
                    }
                }

                if(registrosParaDeletar.size() > 0) enfileirarExclusaoDeRegistros(registrosParaDeletar);

                System.debug('<<<< Finalizando preenchimento migracao ReSAP. >>>>');

            } catch(Exception ex) {
                System.debug('Exception Message -> ' + ex.getMessage());
                System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
                new Log().excecao(ex);
            }

        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<ManipulacaoMassivaAuxiliarBO__b> registrosParaProcessar = obterRegistrosParaProcessamento();

        if (!registrosParaProcessar.isEmpty()) {
            if (!Test.isRunningTest()) System.scheduleBatch(new BatchBOsMigracaoReSAP(), 'Job Migracao ReSAP - Dinamico', 0, 1);
        }
    }

    public void execute(QueueableContext context) {
        try {
            if(!Test.isRunningTest()) Database.deleteImmediate(registrosAuxiliaresParaExluir);
            System.debug('Registros deletados com sucesso.');
        } catch (Exception e) {
            System.debug('Erro ao deletar registros: ' + e.getMessage());
        }
    }

    private void enfileirarExclusaoDeRegistros(List<ManipulacaoMassivaAuxiliarBO__b> registrosParaExcluir){
        System.enqueueJob(new BatchBOsMigracaoReSAP(registrosParaExcluir));
    }

    private List<ManipulacaoMassivaAuxiliarBO__b> obterRegistrosParaProcessamento() {

        if(Test.isRunningTest()){
            return BatchBOsMigracaoReSAPTest.obterManipulacaoMassivaAuxiliarBOTeste();
        }
        return [SELECT Cliente__c, Cliente__r.Id, Cliente__r.Id_Assinatura_Vindi__c FROM ManipulacaoMassivaAuxiliarBO__b];
    }    
}
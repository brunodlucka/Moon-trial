public class ExpirarDiariasVencidasScheduler implements Database.Batchable<SObject>, Schedulable{

    Map<Id,Resgate__c> contaResgate    = new Map<Id,Resgate__c>();
    List<Asset> diariasExpiradas       = new List<Asset>();
    
    AssetRepository diariasRepo = new AssetRepository();
    ResgateRepository resgateRepo = new ResgateRepository();
        
    public List<Asset> start(Database.BatchableContext bc) {
        return diariasRepo.diariasQueVaoExpirar();
    }

    public void execute(Database.BatchableContext bc, List<Asset> scope) {
        try {

            for (Asset diariaVencida : scope) {

                diariaVencida.Status = AssetPickListsValues.EXPIRADO;
                diariaVencida.Valor_de_resgate__c = diariaVencida.Preco_liquido__c;
                this.diariasExpiradas.add(diariaVencida);
                
                if(this.contaResgate.containsKey(diariaVencida.AccountId)){

                    Resgate__c resgate = this.contaResgate.get(diariaVencida.AccountId);
                    resgate.ValorTotalAtivosExpirados__c += diariaVencida.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c ? diariaVencida.Preco_de_lista__c : diariaVencida.Preco_liquido__c;

                }else {
                    Resgate__c resgate = new Resgate__c();
                               resgate.ValorTotalAtivosExpirados__c   = diariaVencida.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c ? diariaVencida.Preco_de_lista__c : diariaVencida.Preco_liquido__c;
                               resgate.RecordTypeId                   = ResgateTipoDeRegistro.REGISTROS_EXPIRADOS;
                               resgate.Status__c                      = ResgatePickListsValues.CONCLUIDO;
                               resgate.Conta__c                       = diariaVencida.AccountId;

                    this.contaResgate.put(diariaVencida.AccountId, resgate);
                }                
            }

            if(!this.diariasExpiradas.isEmpty()) this.diariasRepo.atualizar(this.diariasExpiradas);
            if(!this.contaResgate.isEmpty()) this.resgateRepo.cadastrar(this.contaResgate.values());

            List<Resgate__c> resgatesCriados = this.resgateRepo.obterResgateDeAtivosExpiradosPorConta(this.contaResgate.keySet());

            if(resgatesCriados.size() > 0){
                atualizarAtivosPreenchendoResgate(resgatesCriados, scope);
            }
            

        }catch(Exception ex) {
            System.debug('ex message --> ' + ex.getMessage());
            System.debug('stack trace--> ' + ex.getStackTraceString());
            new Log().excecao(ex);
        }
    }

    private void atualizarAtivosPreenchendoResgate(List<Resgate__c> resgatesCriados, List<Asset> ativos){

        Map<Id,Id> contaResgateIdsMap = new Map<Id,Id>();
        List<Asset> diariasParaAtualizar = new List<Asset>();

        for (Resgate__c resgate : resgatesCriados) {
            contaResgateIdsMap.put(resgate.Conta__c, resgate.Id);
        }

        for (Asset ativo : ativos) {

            Asset ativoParaAtualizar = new Asset(Id = ativo.Id);
            ativoParaAtualizar.Resgate__c = contaResgateIdsMap.get(ativo.AccountId);
            diariasParaAtualizar.add(ativoParaAtualizar);
        }

        if(diariasParaAtualizar.size() > 0) this.diariasRepo.atualizar(diariasParaAtualizar);
    }

    public void finish(Database.BatchableContext bc){
        //Encadeia a execução do batch de cartas expiradas, para não consumir mais um agendamento.
        BatchCartaDeCreditoExpirada batchCartaDeCreditoExpirada = new BatchCartaDeCreditoExpirada();
        Database.executeBatch(batchCartaDeCreditoExpirada,5);
    }
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 100);
    }
}
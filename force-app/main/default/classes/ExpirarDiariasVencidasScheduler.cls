public class ExpirarDiariasVencidasScheduler implements Database.Batchable<SObject>, Schedulable{
    List<Asset> diariasExpiradas = new List<Asset>();
    AssetRepository diariasRepo = new AssetRepository();
    SObjectRepository sObjectRepo = new SObjectRepository();
        
    public List<Asset> start(Database.BatchableContext bc) {
        return diariasRepo.diariasQueVaoExpirar();
    }

    public void execute(Database.BatchableContext bc, List<Asset> scope) {
        try {
            for (Asset diariaVencida : scope) {
                diariaVencida.Status = AssetPickListsValues.EXPIRADO;
                diariasExpiradas.add(diariaVencida);
            }

            if(diariasExpiradas.isEmpty()){
                return;
            }
            
            this.diariasRepo.atualizar(diariasExpiradas);

        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc){
        //Encadeia a execução do batch de cartas expiradas, para não consumir mais um agendamento.
        BatchCartaDeCreditoExpirada batchCartaDeCreditoExpirada = new BatchCartaDeCreditoExpirada();
        Database.executeBatch(batchCartaDeCreditoExpirada,5);
    }
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 50);
    }
}
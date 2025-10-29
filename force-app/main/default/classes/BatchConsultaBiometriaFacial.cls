public without sharing class BatchConsultaBiometriaFacial implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {

    public class BatchConsultaBiometriaFacialException extends Exception {}

    String token;

    public BatchConsultaBiometriaFacial(){
        this.token = ClearSaleBiometriaCacheTokenManager.getValidToken(null);
    }

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this,10);
        }
    }

    public List<Opportunity> start(Database.BatchableContext bc) {
        return new OpportunityRepository().obterOportunidadesParaCosultaDeBiometria();
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> oportunidades){

        if(this.token == null) throw new BatchConsultaBiometriaFacialException('O Token de autentificação não pode ser nulo.');

        try {

            ConsultaBiometriaFacialUseCase consultaBiometria = new ConsultaBiometriaFacialUseCase();
            List<Opportunity> oportunidadesParaAtualizar = new List<Opportunity>();

            for (Opportunity oportunidade : oportunidades) {
                
                ConsultaBiometriaFacialUseCase.ResultadoBiometria resultado = consultaBiometria.consultar(oportunidade.ClearSaleTransactionId__c, this.token);
                oportunidadesParaAtualizar.add(consultaBiometria.atualizaOportunidadeComResultadoBiometria(resultado, oportunidade));

            }

            if(oportunidadesParaAtualizar.size() > 0) update oportunidadesParaAtualizar;

        } catch (Exception ex) {
            throw new BatchConsultaBiometriaFacialException('Um erro inesperado ocorreu ao tentar buscar resultados de Biometria.', ex);
        }
        
    }

    public void finish(Database.BatchableContext bc) {

        Datetime dataAtual = Datetime.now();
        Integer hora = dataAtual.hour();
        String jobName = 'BatchConsultaBiometriaFacial_' + Datetime.now().getTime();

        if(hora >= 8 && hora <= 23){
            String cronID = System.scheduleBatch(this, jobName, 10);   
        }
    }
}
global without sharing class VerificarCarenciaConversaoDiariasUseCase {

    @InvocableMethod (label = 'Verificar Carência Contratual')
    public static List<FlowOutput> verificarCarenciaContratual(List<Case> casos) {

        List<FlowOutput> flowOutputs = new List<FlowOutput>();

        Set<Id> contasIds = new Set<Id>{casos[0].AccountId};

        List<Contrato_Pai__c> contratos = [SELECT Id, Em_Carencia_Contratual__c FROM Contrato_Pai__c WHERE Conta__c IN: contasIds];

        if (contratos[0].Em_Carencia_Contratual__c) {
            
            CarenciaContratualUseCase.Resultado resultado = new CarenciaContratualUseCase().verificarCumprimentoDaCarencia(contratos[0].Id);

            if (resultado.cumpriuCarencia) {
                flowOutputs.add(new flowOutput().cumpriuCarenciaContratual());
            } else {
                flowOutputs.add(new FlowOutput().emCarenciaContratual());
            }
        } else {
            flowOutputs.add(new flowOutput().cumpriuCarenciaContratual());
        }

        return flowOutputs;
    }

    global class FlowOutput {
        @InvocableVariable (label = 'Cumpriu a carência contratual?' required = true)
        public Boolean cumpriuCarenciaContratual;

        public FlowOutput cumpriuCarenciaContratual() {
            this.cumpriuCarenciaContratual = true;
            return this;
        }

        public FlowOutput emCarenciaContratual() {
            this.cumpriuCarenciaContratual = false;
            return this;
        }  
    }
}
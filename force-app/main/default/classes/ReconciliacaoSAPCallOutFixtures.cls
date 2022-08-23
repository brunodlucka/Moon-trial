public class ReconciliacaoSAPCallOutFixtures {
    public static Request_Parameters__c criarParametroLoginSAP () {
        Request_Parameters__c parametro = new Request_Parameters__c();

        parametro.Name = 'LoginSAP';
        parametro.Method__c = 'POST';
        parametro.Endpoint__c = '/Login';
        parametro.Named_Credential__c = 'SAP';
        parametro.Content_Type__c = 'application/json';
        parametro.TimeOut__c = 20000;

        return parametro;
    }

    public static Request_Parameters__c criarParametroReconciliacaoSAP () {
        Request_Parameters__c parametro = new Request_Parameters__c();

        parametro.Name = 'CriarReconciliacaoSAP';
        parametro.Method__c = 'POST';
        parametro.Endpoint__c = '/InternalReconciliations';
        parametro.Named_Credential__c = 'SAP';
        parametro.Content_Type__c = 'application/json';
        parametro.TimeOut__c = 20000;

        return parametro;
    }

    public class ComandoStub implements ReconciliacaoSAPCallOut.ComandoInterface {
        private String shortName = 'SFdev-000732';
        private Integer srcObjAbsParcelaUnica = 5015767;
        private Integer srcObjAbsCartaCredito = 602367;
        private Integer transIdParcelaUnica = 7245513;
        private Integer transIdCartaCredito = 7245510;
        private Decimal reconcileAmount = 100.0;

        public String getShortName () {
            return this.shortName;
        }

        public Integer getSrcObjAbsParcelaUnica () {
            return this.srcObjAbsParcelaUnica;
        }

        public Integer getSrcObjAbsCartaCredito () {
            return this.srcObjAbsCartaCredito;
        }

        public Integer getTransIdParcelaUnica () {
            return this.transIdParcelaUnica;
        }

        public Integer getTransIdCartaCredito () {
            return this.transIdCartaCredito;
        }

        public Decimal getReconcileAmount () {
            return this.reconcileAmount;
        }
    }
}
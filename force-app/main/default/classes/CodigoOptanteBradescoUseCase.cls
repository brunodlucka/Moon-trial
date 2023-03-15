public class CodigoOptanteBradescoUseCase {
    Empresa__c empresa;

    public String obterCodigoOptanteBradesco() {
        List<Empresa__c> configsEmpresa = [SELECT Id, Valor__c FROM Empresa__c WHERE Name = 'CodigoOptanteBradesco' LIMIT 1];
        if (!configsEmpresa.isEmpty()) {
            this.empresa = configsEmpresa[0];
            Integer novoCodigoOptante = Integer.valueOf(this.empresa.Valor__c) + 1;
            this.empresa.Valor__c = String.valueOf(novoCodigoOptante);
            return this.empresa.Valor__c;
        }

        return null;
    }

    public void atualizarCodigoOptanteBradesco() {
        if (this.empresa != null) {
            update empresa;
        }
    }
}
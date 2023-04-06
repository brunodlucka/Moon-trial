public class CodigoOptanteBradescoUseCase {
    Empresa__c empresa;

    public String obterCodigoOptanteBradesco() {
        this.empresa = ConfiguracaoEmpresaUtils.obterConfigEmpresaCodigoOptanteBradesco();
        if (this.empresa != null) {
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
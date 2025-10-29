public class AtribuirDiariasController {

    class AtribuirDiariasControllerException extends Exception {}

    @AuraEnabled
    public static AtribuirDiariasUseCase.DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {
        try {
            if(String.isEmpty(resgateId)) throw new AtribuirDiariasControllerException('Id de Resgate não informado.');
            return new AtribuirDiariasUseCase().consultarAssinaturas(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new AtribuirDiariasUseCase.DetalhesAssinaturaDTO(resgateId);
        }
    }

    @AuraEnabled
    public static Decimal obterMargem() {
        return ParametrosReserva__mdt.getInstance('ComplementoReserva').Margem__c;
    }
}
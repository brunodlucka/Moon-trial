public class AtribuirDiariasController {

    @AuraEnabled
    public static AtribuirDiariasUseCase.DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {
        try {
            return new AtribuirDiariasUseCase().consultarAssinaturas(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new AtribuirDiariasUseCase.DetalhesAssinaturaDTO(resgateId);
        }
    }
}
public class AtribuirDiariasController {

    @AuraEnabled
    public static AtribuirDiariasUseCase.DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {
        try {
            return new AtribuirDiariasUseCase().consultarAssinaturas(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new AtribuirDiariasUseCase.DetalhesAssinaturaDTO();
        }
    }

    @AuraEnabled
    public static void construirResultado(AtribuirDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO) {
        try {
            new AtribuirDiariasUseCase().construirResultado(detalhesAssinaturaDTO.assinaturasDTO);
        } catch (Exception e) {
            new Log().excecao(e);
        }
    }
}
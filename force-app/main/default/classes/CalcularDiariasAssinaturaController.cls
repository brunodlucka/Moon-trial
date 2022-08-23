global class CalcularDiariasAssinaturaController {

    @InvocableMethod
    public static void calcular(List<List<String>> assinaturaIds) {
        try {
            new CalcularDiariasAssinaturaUseCase(assinaturaIds.get(0)).iniciar();
        } catch (Exception e) {
            new Log().excecao(e);
        }
    }
}
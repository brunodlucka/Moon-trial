/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável pelo processo de conversão de diárias da Montreal.
 ************* Para o MVP, a conversão também será responsável pelo processo de marcação de reservas,
 ************* utilizando um record type diferente no objeto de Resgate
 * @Data: 19/01/2022
 */
/**
 * Classe incrementada para ser utilizada no processo de conversão para abatimento de Diarias (LWC 'converterDiariasAbatimento' chamado pelo Flow 'Caso - Screen Flow - Abatimento de Faturas Inadimplentes')
 * @Data: 19/02/2026
 */

public with sharing class ConverterDiariasController {

    @AuraEnabled
    public static ConverterDiariasUseCase.DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {
        try {
            return new ConverterDiariasUseCase().consultarAssinaturas(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new ConverterDiariasUseCase.DetalhesAssinaturaDTO();
        }
    }

    @AuraEnabled
    public static ConverterDiariasUseCase.DetalhesAssinaturaDTO consultarAssinaturasRenovadas(String resgateId) {
        try {
            return new ConverterDiariasUseCase().setBuscarApenasRenovadas().consultarAssinaturas(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new ConverterDiariasUseCase.DetalhesAssinaturaDTO();
        }
    }

    @AuraEnabled
    public static String realizarAbatimentoDeFaturasEmAberto(ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO, String resgateId, String casoId) {
        try {
            return new ConverterDiariasUseCase().realizarAbatimentoDeFaturasEmAberto(detalhesAssinaturaDTO, resgateId, casoId);
        } catch (Exception e) {
            System.debug('[DEBUG CATCH] -> ' + e.getMessage());
            System.debug('[DEBUG CATCH] -> ' + e.getStackTraceString());
            new Log().excecao(e);
            return resgateId;
        }
    }

    @AuraEnabled
    public static void vincularAssetsEscolhidosAoResgate(ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO, String resgateId) {
        try {
            new ConverterDiariasUseCase().vincularAssetsEscolhidosAoResgate(detalhesAssinaturaDTO.assinaturasDTO, resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
        }
    }

    @AuraEnabled
    public static ConverterDiariasUseCase.FaturaDTO consultarPagamento(String resgateId) {
        try {
            return new ConverterDiariasUseCase().consultarPagamento(resgateId);
        } catch (Exception e) {
            new Log().excecao(e);
            return new ConverterDiariasUseCase.FaturaDTO().ocorreuExcecao();
        }
    }
}
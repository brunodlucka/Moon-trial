/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável pelo processo de conversão de diárias da Montreal.
 ************* Para o MVP, a conversão também será responsável pelo processo de marcação de reservas,
 ************* utilizando um record type diferente no objeto de Resgate
 * @Data: 19/01/2022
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
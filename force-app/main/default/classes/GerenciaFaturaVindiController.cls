/**
 * @Author: Gabriel Oliveira
 * @Descrição: Controller para consultar lista de faturas na Vindi
 * @Data: 02/12/2021
 * @Alteração: Controller responsável por consultar faturas do cliente na Vindi, 
 ************* alterar forma de pagamento de uma parcela específica e enviar boleto por email
 * @Data: 29/12/2021
 */

public without sharing class GerenciaFaturaVindiController {

    @AuraEnabled
    public static GerenciaFaturaVindiUseCase.DetalhesFaturaDTO consultarFaturas(String idContratoPai) {
        try {
            return new GerenciaFaturaVindiUseCase().consultarFaturas(idContratoPai);
        } catch (Exception e) {
            new Log().excecao(e);
            return new GerenciaFaturaVindiUseCase.DetalhesFaturaDTO();
        }
    }

    @AuraEnabled
    public static GerenciaFaturaVindiUseCase.CobrancaDTO reemitirCobranca(String idCobrancaAberta) {
        try {
            return new GerenciaFaturaVindiUseCase().reemitirCobranca(idCobrancaAberta);
        } catch (Exception e) {
            new Log().excecao(e);
            return new GerenciaFaturaVindiUseCase.CobrancaDTO().ocorreuExcecao();
        }
    }

    @AuraEnabled
    public static void enviarEmailBoleto(String idContratoPai, String urlBoleto, String codigoDeBarras) {
        try {
            new GerenciaFaturaVindiUseCase().enviarEmailBoleto(idContratoPai, urlBoleto, codigoDeBarras);
        } catch (Exception e) {
            new Log().excecao(e);
        }
    }

    @AuraEnabled
    public static String obterContratoPaiDaConta(String idConta) {
        Contrato_Pai__c contratoPai = (new ContratoPaiRepository()).obterPor(idConta);
        return contratoPai.Id;
    }
}
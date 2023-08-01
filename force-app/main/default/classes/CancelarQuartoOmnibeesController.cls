/**
 * Controller utilizada para ser acionada pelo LWC modalCancelarQuarto para realizar um cancelamento de quarto da reserva.
 * Autor: Leonardo Barão
 * Data: 24/07/2023
 */
public without sharing class CancelarQuartoOmnibeesController {

    @AuraEnabled
    public static Boolean cancelarQuartoOmnibees(List<String> itemDeResgateIds) {
        try {
            return new CancelarQuartoOmnibeesUseCase(itemDeResgateIds).executar();
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
}
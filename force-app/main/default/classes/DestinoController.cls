global without sharing class DestinoController {

    @AuraEnabled
    public static ConsultarDestinosUseCase.DetalhesSinonimosDTO consultarDestinos(String destino) {
        try {
            ConsultarDestinosUseCase.DetalhesSinonimosDTO dto = consultar(destino); 
            return dto;
        } catch (Exception e) {
            new Log().excecao(e);
            return new ConsultarDestinosUseCase.DetalhesSinonimosDTO();
        }
    }

    private static ConsultarDestinosUseCase obterInstancia() {
        ConsultarDestinosUseCase consultarDestinosUseCase = new ConsultarDestinosUseCase();
        return consultarDestinosUseCase;
    }

    private static ConsultarDestinosUseCase.DetalhesSinonimosDTO consultar(String destino) {
        ConsultarDestinosUseCase consultarDestinosUseCase = obterInstancia();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO dto = consultarDestinosUseCase.consultarSinonimos(destino);
        return dto;
    }
}
public with sharing class ConsultaSerasaController {

    @AuraEnabled
    public static ConsultaSerasaUseCase.DadosSerasaDTO obterInformacoesDoSerasa(String Id){
        try {
            return new ConsultaSerasaUseCase().consultar(id);
        } catch (Exception e) {
            new Log().excecao(e);
            return new ConsultaSerasaUseCase.DadosSerasaDTO().setErro('Msg: ' + e.getMessage() + ' - Stack:' + e.getStackTraceString());
        }
    }
}
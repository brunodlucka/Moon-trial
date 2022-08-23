public without sharing class VerificaCarenciaConfirmaQuartoController {
    @AuraEnabled
    public static Carencia emCarencia(String dataCheckin, String casoId) {
        try{
            Id contaId = obterIdDaConta(casoId);
            VerificaCarenciaConfirmaQuartoUseCase verificaCarenciaUseCase = obterUseCase();
            Boolean emCarencia = verificaCarenciaUseCase.estaEmCarencia(contaId, dataCheckin);
            return new Carencia(emCarencia);
        }catch(Exception ex) {
            new Log().excecao(ex);
            return new Carencia().ocorreuErro();
        }
    }

    private static Id obterIdDaConta(String casoId) {
        if(estaNaComunidade(casoId)){
            return new UserRepository().obterUsuarioLogado().AccountId;
        }

        return new CaseRepository().obterPorId(casoId).AccountId;
    }

    private static Boolean estaNaComunidade(String casoId) {return String.isBlank(casoId);}

    private static VerificaCarenciaConfirmaQuartoUseCase obterUseCase() {
        VerificaCarenciaConfirmaQuartoUseCase useCase = new VerificaCarenciaConfirmaQuartoUseCase();
        return useCase;
    }

    public class Carencia {
        @AuraEnabled public String Status {get; set;}
        @AuraEnabled public Boolean emCarencia {get; set;}

        public Carencia() {
        }

        public Carencia(Boolean emCarencia) {
            this.emCarencia = emCarencia;
        }

        public Carencia ocorreuErro() {
            this.Status = 'ERRO';
            this.emCarencia = true;
            return this;
        }
    }

}
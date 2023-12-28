public class AvisoInadimplenciaController {
    @AuraEnabled
    public static boolean isCommunity(){
        Id siteId = Site.getSiteId();
        return siteId != null;
    }

    @AuraEnabled
    public static String obterIdContratoPai(String recordId){
        Case caso = (new CaseRepository()).obterPorId(recordId);
        Contrato_Pai__c contratoPai = (new ContratoPaiRepository()).obterPor(caso.Account.Id);
        return contratoPai.Id;
    }

    @AuraEnabled
    public static Boolean consultarInadimplencia(String recordId){
        String idAssinaturaVindi;
        if(String.isBlank(recordId)){
            idAssinaturaVindi = obterIdVindiUsuario();
        }
        else{
            idAssinaturaVindi = obterIdVindiCaso(recordId);
        }
        return consultarInadimplenciaPorIdVindi(idAssinaturaVindi);
    }

    static String obterIdVindiCaso(String idCaso){
        Case caso = (new CaseRepository()).obterPorId(idCaso);
        return caso.Account.Id_Vindi__c;
    }

    static String obterIdVindiUsuario(){
        User usuario = (new UserRepository()).obterUsuarioComConta(UserInfo.getUserId());
        return usuario.Account.Id_Vindi__c;
    }

    static Boolean consultarInadimplenciaPorIdVindi(String idVindi){
        Boolean resposta = false;
        try{
            resposta = ! new ControleAdimplenciaVindiUseCase(DateTime.now()).consultar(idVindi);
        } 
        catch (Exception e) {
            new Log().excecao(e);
        }
        return resposta;
    }
}
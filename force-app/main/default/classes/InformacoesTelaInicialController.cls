public with sharing class InformacoesTelaInicialController {

    @AuraEnabled
    public static Output obter(String casoId) {
        System.debug('Id do caso ' +casoId);
        try {
            Output outPut = new Output();
           	
            Id contaId = obterIdDaConta(casoId);
            System.debug('Id da Conta ' +contaId);
            List<SBQQ__Subscription__c> assinaturasAtivas = new SubscriptionRepository().obterPorAccountId(contaId);
            System.debug('Assinaturas ativas ' +assinaturasAtivas);
            
            outPut.quantidadeDeAssinaturasAtivas = assinaturasAtivas.size();
            outPut.quantidadeDeDiariasDisponiveis = obterTotalDeDiariasDas(assinaturasAtivas);
            
            List<Resgate__c> resgatesConfirmados = new ResgateRepository().obterPorAccountId(contaId, new List<String>{ResgatePickListsValues.CONFIRMADO}, ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT);
            System.debug('Resgates Confirmados ' +resgatesConfirmados);
            outPut.quantidadeDeReservasConfirmadas = resgatesConfirmados.size();
            return outPut;
        } 
        catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            throw new AuraHandledException('Não foi possível recuperar informações da assinatura da conta.');
        }
    }
    
    private static Id obterIdDaConta(String casoId) {
        System.debug('Id do caso ' +casoId);
        if(estaNaComunidade(casoId)){
            System.debug('Entrou no IF');
            return new UserRepository().obterUsuarioLogado().AccountId;
        }
        return new CaseRepository().obterPorId(casoId).AccountId;
    }
    
    private static Boolean estaNaComunidade(String casoId) {return String.isBlank(casoId);}

    private static Integer obterTotalDeDiariasDas(List<SBQQ__Subscription__c> assinaturas) {
        Integer totalDiarias = 0;
		for(SBQQ__Subscription__c ass : assinaturas ) {
            Integer diasriasDaAssinatura = ass?.SBQQ__CoveredAssets__r?.size();
            if(diasriasDaAssinatura != null) {
                totalDiarias += diasriasDaAssinatura;
            }    			
		}

		return totalDiarias;
    }
    
    public class Output {
        @AuraEnabled
        public Integer quantidadeDeAssinaturasAtivas{get; set;}
        @AuraEnabled
        public Integer quantidadeDeDiariasDisponiveis{get; set;}
        @AuraEnabled
        public Integer quantidadeDeReservasConfirmadas{get; set;}
    }
}
/**
 * Controller utilizada para retornar as assinaturas elegíveis para cancelamento. 
 * Utilizado pelo flow (Caso - Screen Flow - Cancelamento de assinaturas).
 * Finalidade: Retorna uma lista de assinaturas que atendam os requisitos para realizar o cancelamento voluntário.
 *             Essa controller foi criada para que seja realizado um filtro na lista relacionada SBQQ__CoveredAssets__r.
 * Autor: Leonardo Barão
 * Data: 05/09/2023
 */
global without sharing class ObterAssinaturasCancelamentoController {

    @InvocableMethod
    public static List<FlowOutputs> executar(List<FlowInputs> inputs) {
        FlowOutputs output = new FlowOutputs();
        FlowInputs input = inputs.get(0);
        Log log = new Log();
        List<SBQQ__Subscription__c> assinaturasReturn = new List<SBQQ__Subscription__c>();

        try {
            if (input == null || input.accountId == null) { throw new GenericException('Não foi informado um ID de conta para recuperar as assinaturas elegíveis'); } 

            SubscriptionRepository subRepo = new SubscriptionRepository();
            List<SBQQ__Subscription__c> assinaturas = subRepo.obterAssinaturasValidasParaCancelamento(input.accountId);
            output.qtdAssinaturasAtivas = assinaturas.size();

            Set<String> assinaturasFuturasSet = new Set<String>();
            Map<Id,Id> assinaturaVigenteFuturaMap = new Map<Id,Id>();
            Map<Id, Boolean> assinaturaFuturaAtivosReservadosMap = new Map<Id, Boolean>();
<<<<<<< HEAD
=======
            List<String> assinaturasBonificadasNome = new List<String>();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

            for (SBQQ__Subscription__c assinatura : assinaturas){
                if(assinatura.AssinaturaFutura__c != null){
                    assinaturasFuturasSet.add(assinatura.AssinaturaFutura__c);
                    assinaturaVigenteFuturaMap.put(assinatura.Id, assinatura.AssinaturaFutura__c);
                }
<<<<<<< HEAD
            }

=======
                if(assinatura.AssinaturaBonificada__c){
                    output.possuiAssinaturaBonificada = true;
                    assinaturasBonificadasNome.add(assinatura.Name);
                    output.qtdAssinaturasAtivas -= 1;
                }
            }

            output.assinaturasBonificadas = assinaturasBonificadasNome;

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            if(assinaturasFuturasSet.size() > 0){

                List<String> assetStatus = new List<String> { AssetPickListsValues.EM_CONVERSAO, AssetPickListsValues.UTILIZADO, AssetPickListsValues.CONVERTIDO, AssetPickListsValues.RESERVADO };
                List<Asset> ativosFuturosReservados = new AssetRepository().obterPor(new List<String>(assinaturasFuturasSet), assetStatus);
                
                for(Asset ativo : ativosFuturosReservados){
                    assinaturaFuturaAtivosReservadosMap.put(ativo.SBQQ__CurrentSubscription__c, true);
                }

            }

            for (SBQQ__Subscription__c assinatura : assinaturas) {
                Integer diariasReservadas = assinatura.SBQQ__CoveredAssets__r?.size();
                Boolean diariasFuturasReservadas = false;

                if(assinaturaVigenteFuturaMap.containsKey(assinatura.Id) && assinaturaFuturaAtivosReservadosMap.containsKey(assinaturaVigenteFuturaMap.get(assinatura.Id))){
                    diariasFuturasReservadas = assinaturaFuturaAtivosReservadosMap.get(assinaturaVigenteFuturaMap.get(assinatura.Id));
                    output.assinaturaFuturaComAtivosUtilizados = diariasFuturasReservadas;
                }

<<<<<<< HEAD
                if((!diariasFuturasReservadas) && (diariasReservadas == null || diariasReservadas == 0)){
=======
                if((!diariasFuturasReservadas) && (diariasReservadas == null || diariasReservadas == 0) && assinatura.AssinaturaBonificada__c == false){
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    assinaturasReturn.add(assinatura);
                }
                
            }

            
        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
            log.setContaId(input.accountId);
            log.salvar();
        }

        output.assinaturas = assinaturasReturn.size() > 0 ? assinaturasReturn : null;

        return new List<FlowOutputs> { output };
    }

    public class FlowInputs {
        @InvocableVariable
        public Id accountId;
    }

    public class FlowOutputs {
        @InvocableVariable
        public List<SBQQ__Subscription__c> assinaturas;

        @InvocableVariable
        public Integer qtdAssinaturasAtivas;

        @InvocableVariable
        public Boolean assinaturaFuturaComAtivosUtilizados;
<<<<<<< HEAD
=======

        @InvocableVariable
        public Boolean possuiAssinaturaBonificada;

        @InvocableVariable
        public List<String> assinaturasBonificadas;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}
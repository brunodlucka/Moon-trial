public class ObterContratosParaCongelamentoController {
    @InvocableMethod
    public static List<OutPut> executar(List<Id> idDaConta) {
        List<OutPut> outputs = new List<OutPut>();
        OutPut output = new OutPut();
        Id accountId = idDaConta.get(0);
        try{
            List<SBQQ__Subscription__c> listaAssinaturas = new SubscriptionRepository().obterAssinaturasParaProcessoDeRetencao(accountId);
            List<String> contratosIds = obterIdsDeContratosSemDuplicacao(listaAssinaturas);
            List<Contract> listaContratos = new ContractRepository().obterCasosParaCongelamentoPor(contratosIds);
            output.contratos = listaContratos;
            System.debug('Lista de Contratos ' +listaContratos);
            outputs.add(output);

        }catch(Exception e){
            new Log().excecao(e);
        }
        
        return outputs;
    }

    private static List<String> obterIdsDeContratosSemDuplicacao(List<SBQQ__Subscription__c> assinaturas) {
        Set<String> contratosIdsSet = new Set<String>();
        
        
        for(SBQQ__Subscription__c ass : assinaturas) {
            contratosIdsSet.add(ass.SBQQ__Contract__c);
        }
        
        List<String> contratosIdsReturn = new List<String>();
        contratosIdsReturn.addAll(contratosIdsSet);

        return contratosIdsReturn;

    }
    public class OutPut {
        @InvocableVariable
        public List<Contract> contratos;
    }
}
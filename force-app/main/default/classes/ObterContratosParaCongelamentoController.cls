public class ObterContratosParaCongelamentoController {
    @InvocableMethod
    public static List<Output> executar(List<Id> idCaso)
        //List<Id> idDaConta)
    {
        Output output = new Output();
        Case caso = new CaseRepository().obterPorId(idCaso.get(0));

        try{

            if(consultarInadimplencia(caso.Account.Id_Vindi__c))
            {
                output.msgRetorno = Label.msgBloqueioCongelamentoClienteInadimplente;
                return new List<Output>{output};
            }            

            List<SBQQ__Subscription__c> listaAssinaturas = new SubscriptionRepository().obterAssinaturasParaProcessoDeRetencao(caso.AccountId);
            // List<String> contratosIds = obterIdsDeContratosSemDuplicacao(listaAssinaturas);
            List<Contract> listaContratos = new ContractRepository().obterCasosParaCongelamentoPor(caso.AccountId);
            if(listaContratos == null || listaContratos.isEmpty())
            {
                output.msgRetorno = Label.msgSemContratosDisponiveisParaCongelamento;
                return new List<Output>{output};
            }else
            {
                output.contratos = listaContratos;
                System.debug('Lista de Contratos ' +listaContratos);
            }
        }catch(Exception e){
            new Log().excecao(e);
            output.msgRetorno = e.getMessage();
        }
        
        return new List<Output>{output};
    }
    
    //DEFECT 2463633 - Daniel Fehnle - 19/10/2022

    // private static List<String> obterIdsDeContratosSemDuplicacao(List<SBQQ__Subscription__c> assinaturas) {
    //     Set<String> contratosIdsSet = new Set<String>();
        
        
    //     for(SBQQ__Subscription__c ass : assinaturas) {
    //         contratosIdsSet.add(ass.SBQQ__Contract__c);
    //     }
        
    //     List<String> contratosIdsReturn = new List<String>();
    //     contratosIdsReturn.addAll(contratosIdsSet);

    //     return contratosIdsReturn;

    // }

    private static Boolean consultarInadimplencia(String idVindi)
    {
        Boolean resposta =! new ControleAdimplenciaVindiUseCase().consultar(idVindi);
        return resposta;
    }
    //Fim DEFECT 2463633 - Daniel Fehnle - 19/10/2022

    public class Output
    {
        @InvocableVariable public List<Contract> contratos;
        @InvocableVariable public String msgRetorno;
    }
}
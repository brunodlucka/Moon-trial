public class CartaDeCreditoFidelizaController {
    
    @InvocableMethod
    public static List<FlowOutputs> criarNoSAP(List<FlowInputs> inputs) {

        List<FlowOutputs> outputList = new List<FlowOutputs>();
        FlowInputs input = inputs.get(0);
        FlowOutputs output = new FlowOutputs();

        try {
            if(input.cartaDeCreditoId == null){
                output.sucesso = false;
                outputList.add(output);
                return outputList;
            }

            CartaDeCreditoFidelizaController.criarCartaDeCreditoSAPAsync(input.cartaDeCreditoId);

            output.sucesso = true;
            
        } catch (Exception ex) {
            new Log().excecao(ex);
            output.sucesso = false;
        }

        outputList.add(output);
        return outputList;
    }

    @future(callout=true)
    public static void criarCartaDeCreditoSAPAsync(String cartaDeCreditoId){

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        CartaDeCreditoRepository cartaCreditoRepo = new CartaDeCreditoRepository();

        CriarCartaDeCreditoSAPUseCase criarCartaUseCase = new CriarCartaDeCreditoSAPUseCase(cartaDeCreditoId, log, token);
        criarCartaUseCase.executar();
        Carta_de_Credito__c cartaAtualizada = criarCartaUseCase.obterCartaDeCreditoAtualizada();            

        if(cartaAtualizada <> null) cartaCreditoRepo.atualizar(cartaAtualizada);
        log.salvar();
    }

    public class FlowInputs {
        @InvocableVariable
        public Id cartaDeCreditoId;
    }

    public class FlowOutputs {
        @InvocableVariable
        public Boolean sucesso;
    }

}
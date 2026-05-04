public class AvaliacaoDeAtendimentoBotController {
    
    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs){
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new botOutputs();

        try{
            BotInputs input = inputs.get(0);
<<<<<<< HEAD
            new AvaliacaoDeAtendimentoUseCase(input.messagingSessionId, Integer.valueOf(input.notaDoAtendimento), Integer.valueOf(input.probabilidadeDeIndicacao), input.solicitacaoAtendida).executar();
=======
            new AvaliacaoDeAtendimentoUseCase(input.messagingSessionId, Integer.valueOf(input.notaDoAtendimento), Integer.valueOf(input.probabilidadeDeIndicacao)).executar();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            botOutput.sucesso = true;
        }
        catch (Exception e) {
            new Log().excecao(e);
            botOutput.sucesso = false;
        }

        return new List<BotOutputs>{botOutput};
    }

    public class BotInputs{
        @InvocableVariable
        public Id messagingSessionId;

        @InvocableVariable (label = '"Em uma escala de 1 a 10 qual a nota que você daria para esse atendimento?"')
        public String notaDoAtendimento;

        @InvocableVariable (label = '"Em uma escala de 1 a 10 o quanto você indicaria a Montreal para um amigo(a)?"')
        public String probabilidadeDeIndicacao;
<<<<<<< HEAD

        @InvocableVariable (label = '"A sua solicitação foi atendida nesse contato?"')
        public String solicitacaoAtendida;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
    
    public class BotOutputs{
        @InvocableVariable
        public Boolean sucesso;
    }

}
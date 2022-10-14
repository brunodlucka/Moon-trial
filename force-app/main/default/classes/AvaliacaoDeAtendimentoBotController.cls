public class AvaliacaoDeAtendimentoBotController {
    
    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs){
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new botOutputs();

        try{
            BotInputs input = inputs.get(0);
            new AvaliacaoDeAtendimentoUseCase(input.conta.Id, input.protocolo.Id, input.notaDoAtendimento, input.probabilidadeDeIndicacao).executar();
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
        public Account conta;

        @InvocableVariable
        public Protocolo__c protocolo;

        @InvocableVariable (label = '"Em uma escala de 1 a 10 qual a nota que você daria para esse atendimento?"')
        public Integer notaDoAtendimento;

        @InvocableVariable (label = '"Em uma escala de 1 a 10 o quanto você indicaria a Montreal para um amigo(a)?"')
        public Integer probabilidadeDeIndicacao;
    }
    
    public class BotOutputs{
        @InvocableVariable
        public Boolean sucesso;
    }

}

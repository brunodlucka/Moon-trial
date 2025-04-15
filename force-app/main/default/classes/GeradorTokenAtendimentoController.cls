public with sharing class GeradorTokenAtendimentoController {

    @InvocableMethod
    public static List<FlowOutputs> gerarToken() {

        List<FlowOutputs> outputsLista = new List<FlowOutputs>();

        Integer numeroCriptografado = Math.abs(Crypto.getRandomInteger());
        Integer numeroRandomicoPositivo = Math.mod(numeroCriptografado, 900000) + 100000;

        FlowOutputs retorno = new FlowOutputs();
        retorno.token = String.valueOf(numeroRandomicoPositivo);
        outputsLista.add(retorno);

        return outputsLista;
    }

    public class FlowOutputs {

        @InvocableVariable
        public String token;
    }

}
global class ControleAdimplenciaVindiController {
    @invocableMethod
    public static List<AdimplenciaFlow> consultaAdimplencia(List<String> CustomerIdVindi){
        AdimplenciaFlow flow = new AdimplenciaFlow();
        List<AdimplenciaFlow> lista = new List<AdimplenciaFlow>();
        try{
            Boolean resposta = new ControleAdimplenciaVindiUseCase().consultar(CustomerIdVindi[0]);
            flow.converterDa(resposta);
            lista.add(flow);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return lista;
    }

    global class AdimplenciaFlow{
        @InvocableVariable (label = 'Cliente Adimplente' required = true)
        global Boolean isAdimplente;

        public void converterDa(Boolean resposta){
            this.isAdimplente = resposta;
        }
    }
}
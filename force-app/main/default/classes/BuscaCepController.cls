/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 17/09/21
 */

global class BuscaCepController {

    @InvocableMethod
    public static List<LocalizacaoFlow> consultarCepViaCep(List<String> cepRecebido) {
        LocalizacaoFlow flow = new LocalizacaoFlow();
        List<LocalizacaoFlow> lista = new List<LocalizacaoFlow>();
        try {
            BuscaCepUseCase.Cep cep = new BuscaCepUseCase(new OpenCepCallout()).consultar(cepRecebido[0]);
            flow.converterDo(cep);
            lista.add(flow);
        } catch (Exception e) {
            flow.registrarErro();
            lista.add(flow);
            new Log().excecao(e);
        }
        return lista;
    }

    global class LocalizacaoFlow {

        @InvocableVariable (label = 'Erro' required = true)
        global String erro;
        @InvocableVariable (label = 'Logradouro' required = true)
        global String logradouro;
        @InvocableVariable (label = 'Bairro' required = true)
        global String bairro;
        @InvocableVariable (label = 'Localidade' required = true)
        global String localidade;
        @InvocableVariable (label = 'Estado' required = true)
        global String uf; 
        @InvocableVariable (label = 'Código IBGE' required = true)
        global String ibge;
        @InvocableVariable (label = 'Complemento' required = true)
        global String complemento;

        public void converterDo(BuscaCepUseCase.Cep cep) {
            logradouro = cep.logradouro;
            bairro = cep.bairro;
            localidade = cep.localidade;
            uf = cep.uf;
            ibge = cep.ibge;
            complemento = cep.complemento;
        }
        
        public void registrarErro () {
            erro = BuscaCepUseCase.CEP_INVALIDO;
        }
    }

}
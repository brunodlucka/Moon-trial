/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 16/09/21
 */

public class BuscaCepUseCase {

    private IConsultorCep consultor;
    public static final String CEP_INVALIDO = 'Cep Inválido.';

    public BuscaCepUseCase(IConsultorCep consultor) {
        this.consultor = consultor;
    }

    public Cep consultar(String cep) {
        if (!isCepValido(cep)) {
            throw new CepInvalidoException(CEP_INVALIDO + ' - CEP digitado:' + cep);
        }

        Cep cepRetorno = this.consultor.consultar(cep);

        if (!isCepValido(cepRetorno.cep)) {
            throw new CepInvalidoException(CEP_INVALIDO + ' - CEP retornado:'+ cepRetorno.cep);
        }
        return cepRetorno;
    }

    private Boolean isCepValido(String cep) {
        return String.isNotBlank(cep) && cep.replace('-','').length() == 8;
    }

    public class Cep {

        public String cep;
        public String logradouro;
        public String bairro;
        public String localidade;
        public String uf;
        public String ibge;
        public String complemento;
    }

    public interface IConsultorCep {
        BuscaCepUseCase.Cep consultar(String cep);
    }

    public class CepInvalidoException extends Exception {}
}
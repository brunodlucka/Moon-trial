/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 16/09/21
 */

public class ViaCepCallOut extends BaseCallOut implements BuscaCepUseCase.IConsultorCep {

    public BuscaCepUseCase.Cep consultar (String cep) {

        response = new HttpRestBuilder()
            .setCustomSettings('ViaCEP')
            .addPath(cep)
            .addPath('/json')
            .send();

            if (sucesso()) {
                ViaCepDTO viaCepDTO = (ViaCepDTO) JSON.deserialize(response.getBody(), ViaCepDTO.class);
                system.debug ('resultado: ' + viaCepDTO);
                return viaCepDTO.paraCep();
            } else {
                throw new ViaCepCallOutException(response.getBody());
            }
    }

    public class ViaCepDTO {

        public String cep;
        public String logradouro;
        public String complemento;
        public String bairro;
        public String localidade;
        public String uf;
        public String ibge;
        public String gia;
        public String ddd;
        public String siafi;

        public BuscaCepUseCase.Cep paraCep() {
            BuscaCepUseCase.Cep cepUseCase = new BuscaCepUseCase.Cep();
            cepUseCase.logradouro = logradouro;
            cepUseCase.bairro = bairro;
            cepUseCase.localidade = localidade;
            cepUseCase.uf = uf;
            cepUseCase.ibge = ibge;
            cepUseCase.cep = cep;
            cepUseCase.complemento = complemento;
            
            return cepUseCase;
        }
    }

    public class ViaCepCallOutException extends Exception {}
}
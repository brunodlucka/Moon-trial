public class ExecutarSincronizacaoHotelaria {
    private static final String SUCESSO = 'Os hotéis e cidades foram sincronizados sucesso.';
    private static final String FALHA = 'Não foi possível sincronizar os hotéis e cidades.';
    
    @InvocableMethod(label = 'Sincronizar hotelaria' description = 'Sincroniza hotéis e cidades com o sistema Omnibees.' category = 'Administracao_Hotelaria__c')
    public static List<Resposta> executar () {
        List<Resposta> respostas = new List<Resposta>();

        try {
            ObterEstadosOmnibeesUseCase obterEstadosUseCase = new ObterEstadosOmnibeesUseCase(
                new ObterEstadosCalloutOmnibees()
            );

            SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
                new PesquisarHoteisCalloutOmnibees(),
                new AdministracaoHotelariaRepository()
            );

            List<Integer> codigosDosEstados = obterEstadosUseCase.executar();

            sincronizarHotelariaUseCase.executar(codigosDosEstados);

            respostas.add(new Resposta(SUCESSO));
        } catch (Exception ex) {
            Log log = new Log();

            log.excecao(ex);

            respostas.add(new Resposta(FALHA));
        }

        return respostas;
    }

    public class Resposta {
        @InvocableVariable(label='Mensagem' description='Mensagem sobre o status da sincronização de hotelaria.' required=true)
        public String mensagem;

        public Resposta (String mensagem) {
            this.mensagem = mensagem;
        }
    }
}
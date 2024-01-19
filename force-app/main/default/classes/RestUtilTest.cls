@IsTest
public class RestUtilTest {
    private static RestRequest criarRequisicaoComIdDaConta (String idDaConta) {
        RestRequest requisicao = new RestRequest();
        
        requisicao.params.put('conta', idDaConta);
        
        return requisicao;
    }

    private static RestRequest criarRequisicaoComIdDoProtocolo (String idDoProtocolo) {
        RestRequest requisicao = new RestRequest();
        
        requisicao.params.put('protocolo', idDoProtocolo);
        
        return requisicao;
    }

    private static Restresponse criarResposta () {
        RestResponse resposta = new RestResponse();

        return resposta;
    }
    
    private static void definirRequisicaoAtual (RestRequest requisicao) {
        RestContext.request = requisicao;
    }

    private static void definirRespostaAtual (RestResponse resposta) {
        RestContext.response = resposta;
    }

    @IsTest
    public static void deveObterIdDaContaDaRequisicaoAtual () {
        String idDaContaEsperado = '00104000013PDr1AAG';

        definirRequisicaoAtual(criarRequisicaoComIdDaConta(idDaContaEsperado));

        String idDaContaAtual = RestUtil.obterIdDaContaDaRequisicaoAtual();

        System.assertEquals(idDaContaEsperado, idDaContaAtual, 'O ID da conta atual não é igual ao esperado.');
    }

    @IsTest
    public static void deveObterIdDoProtocoloDaRequisicaoAtual () {
        String idDoProtocoloEsperado = 'a1a040000014QfnAAF';

        definirRequisicaoAtual(criarRequisicaoComIdDoProtocolo(idDoProtocoloEsperado));

        String idDoProtocoloAtual = RestUtil.obterIdDoProtocoloDaRequisicaoAtual();

        System.assertEquals(idDoProtocoloEsperado, idDoProtocoloAtual, 'O Id do protocolo atual não é igual ao esperado.');
    }

    @IsTest
    public static void deveDefinirCodigoDeStatusDaRespostaAtual () {
        Integer codigoDeStatusEsperado = 500;

        definirRespostaAtual(criarResposta());

        RestUtil.definirCodigoDeStatusDaRespostaAtual(codigoDeStatusEsperado);

        System.assertEquals(codigoDeStatusEsperado, RestContext.response.statusCode, 'O código de status atual não é igual ao esperado.');
    }

    @IsTest
    public static void deveObterCodigoDeRespostaAtualComSucesso() {
        definirRespostaAtual(criarResposta());
        RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        System.assertEquals(StatusCode.OK, RestUtil.obterCodigoDeStatusDaRespostaAtual());
    }
}
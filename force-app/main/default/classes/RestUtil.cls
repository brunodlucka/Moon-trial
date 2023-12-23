public class RestUtil {
    public static String obterIdDaContaDaRequisicaoAtual () {
        return RestContext.request.params.get('conta');
    }

    public static String obterIdDoProtocoloDaRequisicaoAtual () {
        return RestContext.request.params.get('protocolo');
    }

    public static Integer obterCodigoDeStatusDaRespostaAtual() {
        return RestContext.response.statusCode;
    }

    public static void definirCodigoDeStatusDaRespostaAtual (Integer codigoDeStatus) {
        RestContext.response.statusCode = codigoDeStatus;
    }
}
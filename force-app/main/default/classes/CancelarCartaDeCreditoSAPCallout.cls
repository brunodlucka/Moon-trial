// Test: CartaDeCreditoPorObitoUseCaseTest
public class CancelarCartaDeCreditoSAPCallout extends BaseCallOut{

    Log log;
    TokenSAP token;

    public CancelarCartaDeCreditoSAPCallout(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public Boolean cancelar(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarCartaDeCreditoSAP')
            .addPath('(' + docEntry + ')/Cancel')
            .setHeader(header)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return sucesso();
    }

}
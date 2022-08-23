public class SerasaCallOut extends BaseCallOut {

    Log log;

    public SerasaCallOut(Log log){
        this.log = log;
    }

    public String consultar(String parametro) {

        HttpRestBuilder builder = new HttpRestBuilder();

        response = builder
            .setCustomSettings('ConsultaSerasa')
            .addPath(parametro)
            .send();
            this.log.add(builder.getHttpRequest(), response, LogTipo.CONSULTA_SERASA);

        return response.getBody();
    }

}
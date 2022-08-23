public class EmailDeBoletosFacade {
    public static final String NOME_DO_MODELO_PAI = 'ModeloDoEmailDeBoletoEmLotePai';
    public static final String NOME_DO_MODELO_ITEM = 'ModeloDoEmailDeBoletoEmLoteItem';

    private StaticResourceRepository repositorioDeRecursoEstatico;

    public EmailDeBoletosFacade (StaticResourceRepository repositorioDeRecursoEstatico) {
        this.repositorioDeRecursoEstatico = repositorioDeRecursoEstatico;
    }

    public Boolean enviarParaConta (Account conta, List<EmailDeBoletos.Boleto> boletos) {
        StaticResource modeloPai = repositorioDeRecursoEstatico.obterPeloNome(NOME_DO_MODELO_PAI);
        StaticResource modeloItem = repositorioDeRecursoEstatico.obterPeloNome(NOME_DO_MODELO_ITEM);

        if (modeloPai == null) {
            throw new EmailDeBoletosFacadeException('O modelo pai não foi definido.');
        }

        if (modeloItem == null) {
            throw new EmailDeBoletosFacadeException('O modelo item não foi definido.');
        }

        String modeloPaiEmHtml = modeloPai.Body.toString();
        String modeloItemEmHtml = modeloItem.Body.toString();

        EmailDeBoletos.Corpo corpo = new EmailDeBoletos.Corpo(conta, boletos);

        corpo.definirModeloPai(modeloPaiEmHtml);
        corpo.definirModeloItem(modeloItemEmHtml);

        EmailDeBoletos email = new EmailDeBoletos(corpo);

        email.adicionarDestinatario(conta.Email__c);

        return email.enviar();
    }

    class EmailDeBoletosFacadeException extends Exception {}
}
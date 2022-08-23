public class ExtratoDiariasPdfController {

    public List<Asset> assets {get; set;}
    public String hoje {get; set;}
    public Boolean renderizar {get; set;}
    public String nome {get; set;}
    public String cpf {get; set;}
    public String periodo { get;set;}

    AssetRepository assetRepo;

    public static final String DIARIAS_DA_CONTA = 'Diárias da Conta';
    public static final String ASSINATURA = 'Assinatura';
    public static final String ASSINATURAS_ATIVAS = 'Assinaturas Ativas';
    public static final String ASSINATURA_UNICA_CHATBOT = 'Assinatura única pelo Chatbot';

    public ExtratoDiariasPdfController() {
        this.assetRepo = new AssetRepository();

        List<Id> recordsIds = (List<Id>)JSON.deserialize(System.currentPageReference().getParameters().get('recordsIds'), List<Id>.class);

        String dataInicioStr = System.currentPageReference().getParameters().get('dataInicio');
        Date dataInicio = String.isNotBlank(dataInicioStr) ? Date.valueOf(dataInicioStr) : null;
        String dataFimStr = System.currentPageReference().getParameters().get('dataFim');
        Date dataFim = String.isNotBlank(dataFimStr) ? Date.valueOf(dataFimStr) : null;

        String tipoOperacao = System.currentPageReference().getParameters().get('tipoOperacao');

        if(tipoOperacao == DIARIAS_DA_CONTA) {
            this.assets = this.assetRepo.obterDaConta(recordsIds[0], dataInicio, dataFim);
        }
        else if(tipoOperacao == ASSINATURA) {
            this.assets = this.assetRepo.obterDaAssinatura(recordsIds[0], dataInicio, dataFim);
        }
        // Específico para o Chatbot da Montreal
        else if(tipoOperacao == ASSINATURAS_ATIVAS || tipoOperacao == ASSINATURA_UNICA_CHATBOT) {
            this.assets = this.assetRepo.obterPor(recordsIds);
        }

        this.renderizar = !this.assets.isEmpty();

        if(renderizar) {
            this.nome = this.assets[0]?.Account?.Name;
            this.cpf = this.assets[0]?.Account?.Numero_do_Documento_2__c;
            this.hoje = Datetime.now().format();
            if(dataInicio != null && dataFim != null) {
                this.periodo = dataInicio.format() + ' a ' + dataFim.format();
            }
            else {
                this.periodo = '-';
            }
        }
    }
}
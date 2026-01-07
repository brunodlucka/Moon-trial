public class CriarCartaDeCreditoSAPCallout implements CalloutInterface {
    private Log log;
    private TokenSAP token;

    public CriarCartaDeCreditoSAPCallout (Log log) {
        this.log = log;
        this.token = new TokenSAP(log);
    }

    public CriarCartaDeCreditoSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }

    private Map<String, String> montarCabecalhos () {
        String cookie = this.token.obter();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Cookie' => cookie
        };

        return cabecalhos;
    }

    public CorpoDaRequisicao montarCorpoDaRequisicaoPeloComando (ComandoInterface comando) {
        return montarCorpoDaRequisicaoPeloComando(comando, 18);
    }

    public CorpoDaRequisicao montarCorpoDaRequisicaoPeloComando (ComandoInterface comando, Integer usage) {
        CorpoDaRequisicao corpo = new CorpoDaRequisicao();

        corpo.CardCode = comando.obterCardCode();

        corpo.DocDate = String.valueOf(comando.obterDataDeEmissao());
        corpo.DocDueDate = String.valueOf(comando.obterDataDeValidade());
        
        DocumentoDoCorpoDaRequisicao item = new DocumentoDoCorpoDaRequisicao();

        item.FreeText = comando.obterTextoLivre();
        item.UnitPrice = comando.obterPrecoUnitario();
        item.Usage = usage;

        corpo.DocumentLines.add(item);

        return corpo;
    }

    private CorpoDaResposta converterParaCorpoDaResposta (HttpResponse resposta) {        
        return (CorpoDaResposta) JSON.deserialize(
            resposta.getBody(),
            CorpoDaResposta.class
        );        
    }

    public CorpoDaRespostaInterface criar (ComandoInterface comando) {
        return criar(comando, 18);
    }

    public CorpoDaRespostaInterface criar (ComandoInterface comando, Integer usage) {
        CorpoDaRequisicao corpo = montarCorpoDaRequisicaoPeloComando(comando, usage);
        System.debug('CARTADECREDITOTRIGGER: requisicao para o sap: payload = ' + corpo.converterParaJSON());
        HttpRestBuilder montador = new HttpRestBuilder();

        montador
            .setCustomSettings('CriarCartaDeCreditoSAP')
            .setHeader(montarCabecalhos())
            .setBody(corpo.converterParaJSON());

        HttpResponse resposta = montador.send();

        log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_SAP);

        if (resposta.getStatusCode() != StatusCode.CREATED) {
            return null;
        }

        return converterParaCorpoDaResposta(resposta);
    }

    public CorpoDaRespostaInterface criarCreditNotes(CorpoDaRequisicao corpo) {
        System.debug('CARTADECREDITOTRIGGER: requisicao para o sap: payload = ' + corpo.converterParaJSON());
        HttpRestBuilder montador = new HttpRestBuilder();

        montador
            .setCustomSettings('CriarCartaDeCreditoSAP')
            .setHeader(montarCabecalhos())
            .setBody(corpo.converterParaJSON());

        HttpResponse resposta = montador.send();

        log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_SAP);

        if (resposta.getStatusCode() != StatusCode.CREATED) {
            return null;
        }

        return converterParaCorpoDaResposta(resposta);
    }

    public interface ComandoInterface {
        String obterCardCode ();
        Date obterDataDeEmissao ();
        Date obterDataDeValidade ();
        String obterTextoLivre ();
        Decimal obterPrecoUnitario();
    }

    public interface CorpoDaRespostaInterface {
        Integer obterDocEntry ();
        Integer obterDocNum ();
        Integer obterTransNum ();
    }

    public interface CalloutInterface {
        CorpoDaRespostaInterface criar (ComandoInterface comando);
        CorpoDaRespostaInterface criar (ComandoInterface comando, Integer usage);
    }

    public class CorpoDaRequisicao {
        public String CardCode;

        public String DocDate;
        public String DocDueDate;
        public String Comments;
        public String JournalMemo;

        public String DocType = 'I';
        public String ControlAccount = obterControlAccount();
        public Integer BPL_IDAssignedToInvoice = 1;

        public List<DocumentoDoCorpoDaRequisicao> DocumentLines = new List<DocumentoDoCorpoDaRequisicao>();
        
        public String converterParaJSON () {
            return JSON.serialize(this, true);
        }

        public String obterControlAccount(){
            ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
            return codeSAP.CartaControlAccount__c;
        }
    }

    public class DocumentoDoCorpoDaRequisicao {
        public String FreeText;
        public Decimal UnitPrice;

        public Integer Usage = 18;
        public Integer Quantity = 1;
        public String ItemCode = obterItemCode();
        public String CostingCode = obterCostingCode();
        public String AgreementNo;
        public String CostingCode2;

        public String BaseEntry { get; set; }
        public String BaseType { get; set; }
        public String BaseLine { get; set; }

        public String obterItemCode() {
            ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
            return codeSAP.CartaPadraoItemCode__c;
        }

        public String obterCostingCode() {
            ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
            return codeSAP.CartaPadraoCostingCode__c;
        }
    }

    public class CorpoDaResposta implements CorpoDaRespostaInterface {
        public Integer DocEntry;
        public Integer DocNum;
        public Integer TransNum;

        public Integer obterDocEntry () {
            return DocEntry;
        }

        public Integer obterDocNum () {
            return DocNum;
        }     

        public Integer obterTransNum () {
            return TransNum;
        }
    }
}
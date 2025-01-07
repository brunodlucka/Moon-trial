public class ReconciliacaoSAPCallOut extends BaseCallOut implements CalloutInterface {
    Log log;
    TokenSAP token;

    public interface CalloutInterface {
        void criar (ComandoInterface comando);
        Boolean criarComRetorno (ComandoInterface comando);
    }

    public ReconciliacaoSAPCallOut(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public ReconciliacaoSAPCallOut(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }

    private Map<String, String> montarCabecalho() {
        return new Map<String,String> {
            'Cookie' => this.token.obter()
        };
    }

    public Reconciliation montarCorpo(ComandoInterface comando) {
        Reconciliation reconciliacao = new Reconciliation();

        reconciliacao.ReconDate = String.valueOf(Date.today());
        reconciliacao.CardOrAccount = 'coaCard';

        InternalReconciliationOpenTransRow dadosParcelaUnica = new InternalReconciliationOpenTransRow();
        dadosParcelaUnica.ShortName = comando.getShortName();
        dadosParcelaUnica.SrcObjTyp = '13';
        dadosParcelaUnica.Selected = 'tYES';
        dadosParcelaUnica.SrcObjAbs = comando.getSrcObjAbsParcelaUnica();
        dadosParcelaUnica.TransId = comando.getTransIdParcelaUnica();
        dadosParcelaUnica.CreditOrDebit = 'codCredit';
        dadosParcelaUnica.ReconcileAmount = comando.getReconcileAmount();

        InternalReconciliationOpenTransRow dadosCartaDeCredito = new InternalReconciliationOpenTransRow();
        dadosCartaDeCredito.ShortName = comando.getShortName();
        dadosCartaDeCredito.SrcObjTyp = '14';
        dadosCartaDeCredito.Selected = 'tYES';
        dadosCartaDeCredito.SrcObjAbs = comando.getSrcObjAbsCartaCredito();
        dadosCartaDeCredito.TransId = comando.getTransIdCartaCredito();
        dadosCartaDeCredito.CreditOrDebit = 'codDebit';
        dadosCartaDeCredito.ReconcileAmount = comando.getReconcileAmount();

        reconciliacao.InternalReconciliationOpenTransRows = new List<InternalReconciliationOpenTransRow>{dadosParcelaUnica, dadosCartaDeCredito};

        return reconciliacao;
    }

    public void criar(ComandoInterface comando) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarReconciliacaoSAP')
            .setBody(JSON.serialize(montarCorpo(comando)))
            .setHeader(montarCabecalho())
            .send();

        HttpRequest request = builder.getHttpRequest();

        this.log.add(request, response, LogTipo.INTEGRACAO_SAP);
    }

    public Boolean criarComRetorno(ComandoInterface comando) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarReconciliacaoSAP')
            .setBody(JSON.serialize(montarCorpo(comando)))
            .setHeader(montarCabecalho())
            .send();

        HttpRequest request = builder.getHttpRequest();

        this.log.add(request, response, LogTipo.INTEGRACAO_SAP);        

        return sucesso();
    }

    public ReconciliationResponse criarComResposta(ComandoInterface comando) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarReconciliacaoSAP')
            .setBody(JSON.serialize(montarCorpo(comando)))
            .setHeader(montarCabecalho())
            .send();

        HttpRequest request = builder.getHttpRequest();

        this.log.add(request, response, LogTipo.INTEGRACAO_SAP);
        
        return ((ReconciliationResponse) JSON.deserialize(response.getBody(), ReconciliationResponse.class));
    }

    public interface ComandoInterface {
        String getShortName();
        Integer getSrcObjAbsParcelaUnica();
        Integer getSrcObjAbsCartaCredito();
        Integer getTransIdParcelaUnica();
        Integer getTransIdCartaCredito();
        Decimal getReconcileAmount();
    }

    public class ReconciliationResponse {
        public String ReconNum { get; set; }
    }

    public class Reconciliation {
        public String ReconDate { get; set; }
        public String CardOrAccount { get; set; }
        public List<InternalReconciliationOpenTransRow> InternalReconciliationOpenTransRows { get; set; }
    }

    public class InternalReconciliationOpenTransRow {
        public String ShortName { get; set; }
        public String SrcObjTyp { get; set; }
        public String Selected { get; set; }
        public Integer SrcObjAbs { get; set; }
        public Integer TransId { get; set; }
        public String CreditOrDebit { get; set; }
        public Decimal ReconcileAmount { get; set; }
    }
}
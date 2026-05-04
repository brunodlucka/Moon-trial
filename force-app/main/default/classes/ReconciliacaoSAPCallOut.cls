public class ReconciliacaoSAPCallOut extends BaseCallOut implements CalloutInterface {
    Log log;
    TokenSAP token;
    Boolean utilizarValorPreenchido = false;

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

<<<<<<< HEAD
    public ReconciliacaoSAPCallOut setUtilizarValorPreenchido() {
        this.utilizarValorPreenchido = true;
        return this;
    }

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    private Map<String, String> montarCabecalho() {
        return new Map<String,String> {
            'Cookie' => this.token.obter()
        };
    }

    public Reconciliation montarCorpoComParcelinhas(ComandoInterface comando, Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaDescontar) {
        Reconciliation reconciliacao = new Reconciliation();

        reconciliacao.ReconDate = String.valueOf(Date.today());
        reconciliacao.CardOrAccount = 'coaCard';
        reconciliacao.InternalReconciliationOpenTransRows = new List<InternalReconciliationOpenTransRow>();

        Decimal valorParaAbaterParcelinha = (comando.getReconcileAmount() / parcelinhasParaDescontar.size()).setScale(6, RoundingMode.DOWN);
        Decimal valorRecalculado = 0;

        for (Integer numParcelinha : parcelinhasParaDescontar.keySet()) {
            ParcelaSAPCallout.Parcelinha parcelinha = parcelinhasParaDescontar.get(numParcelinha);

            InternalReconciliationOpenTransRow dadosParcelao = new InternalReconciliationOpenTransRow();
            dadosParcelao.ShortName = comando.getShortName();
            dadosParcelao.SrcObjTyp = '13';
            dadosParcelao.Selected = 'tYES';
            dadosParcelao.TransRowId = numParcelinha - 1; // conceito transRowId a parcela 1 = 0.
            dadosParcelao.SrcObjAbs = comando.getSrcObjAbsParcelaUnica();
            dadosParcelao.TransId = comando.getTransIdParcelaUnica();
            dadosParcelao.CreditOrDebit = 'codCredit';

<<<<<<< HEAD
            if(this.utilizarValorPreenchido){
                dadosParcelao.ReconcileAmount = parcelinha.Total;
            }else {
                if (parcelinha == null || parcelinha.Total > valorParaAbaterParcelinha) dadosParcelao.ReconcileAmount = valorParaAbaterParcelinha;
                else dadosParcelao.ReconcileAmount = parcelinha.Total;
            }
=======
            if (parcelinha == null || parcelinha.Total > valorParaAbaterParcelinha) dadosParcelao.ReconcileAmount = valorParaAbaterParcelinha;
            else dadosParcelao.ReconcileAmount = parcelinha.Total;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

            valorRecalculado += dadosParcelao.ReconcileAmount;
            
            reconciliacao.InternalReconciliationOpenTransRows.add(dadosParcelao);
        }
        
        InternalReconciliationOpenTransRow dadosCartaDeCredito = new InternalReconciliationOpenTransRow();
        dadosCartaDeCredito.ShortName = comando.getShortName();
        dadosCartaDeCredito.SrcObjTyp = '14';
        dadosCartaDeCredito.Selected = 'tYES';
        dadosCartaDeCredito.SrcObjAbs = comando.getSrcObjAbsCartaCredito();
        dadosCartaDeCredito.TransId = comando.getTransIdCartaCredito();
        dadosCartaDeCredito.CreditOrDebit = 'codDebit';
        dadosCartaDeCredito.ReconcileAmount = valorRecalculado;
        reconciliacao.InternalReconciliationOpenTransRows.add(dadosCartaDeCredito);

        return reconciliacao;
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

    public ReconciliationResponse criarReconciliacaoPorParcelinha(ComandoInterface comando, Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaDescontar) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarReconciliacaoSAP')
            .setBody(JSON.serialize(montarCorpoComParcelinhas(comando, parcelinhasParaDescontar)))
            .setHeader(montarCabecalho())
            .send();

        HttpRequest request = builder.getHttpRequest();

        this.log.add(request, response, LogTipo.INTEGRACAO_SAP);
        
        return ((ReconciliationResponse) JSON.deserialize(response.getBody(), ReconciliationResponse.class));
    }

    public ReconciliationResponse criarReconciliacaoParaCancelamento(Reconciliation payloadRecon) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarReconciliacaoSAP')
            .setBody(JSON.serialize(payloadRecon))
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
        public Integer TransRowId { get; set; }
    }
}
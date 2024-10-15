public class GerarParcelaMultaSAPUseCase {
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '35';
    private static final String ITEMCODE = '000506';
    private static final String USAGE = '33';
    private static final String CONTROL_ACCOUNT_PARA_PARCELA_MULTA = '112010024';
    private static final String COSTING_CODE = '11212200';
    //private static final String CONTROL_ACCOUNT_PARA_PARCELA_MULTA = '215040001';
    ParcelaSAPCallout parcelaSAPCallout;
    ParametrosEntrada parametros;
    ProductRepository productRepo;

    public GerarParcelaMultaSAPUseCase(ParametrosEntrada parametros){
        this.parametros = parametros;
        this.parcelaSAPCallout = new ParcelaSAPCallout(parametros.log, parametros.token);
        this.productRepo = new ProductRepository();
    }

    public void iniciar() {
        try {
                ParcelaSAPCallout.Parcela parcela = this.parcelaSAPCallout.criarParcela(montarParcelaParaMultas());

                if(parcela.criada()){
                    this.parametros.linha.DocEntry__c = parcela.DocEntry;
                    this.parametros.linha.DocNum__c = parcela.DocNum;
                    this.parametros.linha.TransNum__c = parcela.TransNum;
                }
        } catch (Exception ex) {
            this.parametros.log.excecaoSemSalvar(ex);
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaParaMultas() {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = this.parametros.conta.Id_SAP_txt__c ?? this.parametros.conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(Date.today());
        parcela.NumAtCard = 'Multa Não Compensatória - ' + this.parametros.contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = this.parametros.conta.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario();
        parcela.ControlAccount = CONTROL_ACCOUNT_PARA_PARCELA_MULTA;

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = this.parametros.totalMultas;
        item.Usage = USAGE;
        item.AgreementNo = this.parametros.contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = this.parametros.categoriaSap;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }

    public String montarComentario() {
        return 'Contrato filho ' +  this.parametros.contrato.ContractNumber + '. Validade de ' + this.parametros.contrato.startDate.format() + ' à ' + this.parametros.contrato.endDate.format();
    }

    public class ParametrosEntrada {
        public Account conta;
        public Contract contrato;
        public Log log;
        public TokenSap token;
        public Decimal totalMultas;
        public SBQQ__QuoteLine__c linha;
        public SBQQ__Subscription__c assinatura;
        public String categoriaSAP;
        public String controlAccount;
    }
    
}
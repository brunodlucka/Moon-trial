public class GerarParcelaMultaSAPUseCase {
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '35';
    private static final String ITEMCODE = '000506';
    private static final String USAGE = '33';
    private static final String CONTROL_ACCOUNT_PARA_PARCELA_MULTA = '112010024';
    private static final String COSTING_CODE = '11212200';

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

            ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
            parcela = montarParcelaParaMultas();

            try {
                parcela = this.parcelaSAPCallout.criarParcela(parcela);
            } catch (Exception ex) {
                
                String message = ex.getMessage();

                if (message.contains('Read timed out')) {

                    ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                    event.ItemDeManutencaoId__c      = this.parametros.itemMulta.Id;
                    event.CardCode__c                = parcela.CardCode;
                    event.NumAtCard__c               = parcela.NumAtCard;
                    event.UCategory__c               = parcela.DocumentLines[0].U_Category;
                    event.UnitPrice__c               = parcela.DocumentLines[0].UnitPrice;
                    event.Tentativa__c               = 1;

                    EventBus.publish(event);
                }
            }
            
            if (parcela.criada()) {
                this.parametros.itemMulta.DocEntry__c = parcela.DocEntry;
                this.parametros.itemMulta.DocNum__c = parcela.DocNum;
                this.parametros.itemMulta.TransNum__c = parcela.TransNum;
            }
        } catch (Exception ex) {
            this.parametros.log.excecaoSemSalvar(ex);
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaParaMultas() {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = this.parametros.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.parametros.assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(this.parametros.assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c);
        parcela.NumAtCard = obterDescNumAtCard() + this.parametros.assinatura.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = this.parametros.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario();
        parcela.ControlAccount = CONTROL_ACCOUNT_PARA_PARCELA_MULTA;
        parcela.JournalMemo = obterNomeParcelao();

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = this.parametros.itemMulta.ValorTotal__c;
        item.Usage = USAGE;
        item.AgreementNo = this.parametros.assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = this.parametros.assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        item.U_IdAux = this.parametros.itemMulta.Name;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        if (!multaDeCancelamento()) {
            parcela.NumberOfInstallments = this.parametros.itemMulta.CiclosTotais__c.intValue();
        List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
            
        for (Integer i = 0; i < this.parametros.itemMulta.CiclosTotais__c; i++) {
            ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
            parcelinha.Total = this.parametros.itemMulta.Valor__c;
            parcelinha.DueDate = Date.today().addMonths(i);
            parcelinhas.add(parcelinha);
        }
        parcela.DocumentInstallments = parcelinhas;
        }

        return parcela;
    }

    public String montarComentario() {
        Datetime startDate = this.parametros.assinatura.SBQQ__Contract__r.startDate;
        Datetime endDate = this.parametros.assinatura.SBQQ__Contract__r.endDate;

        return String.format('Contrato filho {0}. Validade de {1} à {2}', new List<String> {
            this.parametros.assinatura.SBQQ__Contract__r.ContractNumber,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    public String obterNomeParcelao() {
        if (multaDeCancelamento()) {
            return 'Parcela - Multa de cancelamento - ' + this.parametros.itemMulta.Assinatura__r.Name;
        } else {
            return String.format('Parcela - Multa não compensatória - {0} [{1}]', new String[] { 
                this.parametros.itemMulta.Assinatura__r.Name,
                this.parametros.itemMulta.Assunto__r.Name
            });
        }
    }

    public String obterDescNumAtCard() {
        return multaDeCancelamento() ? 'Multa de cancelamento - ' : 'Multa não compensatória - ';
    }

    public Boolean multaDeCancelamento() {
        return this.parametros.itemMulta.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA;
    }

    public class ParametrosEntrada {
        public Log log;
        public TokenSap token;
        public Item_de_manutencao__c itemMulta;
        public SBQQ__Subscription__c assinatura;
    }
}
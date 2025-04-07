public class GerarParcelaDiariasUtilizadasUseCase {
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    private static final String COSTINGCODE = '11212200';
    
    ParcelaSAPCallout parcelaSAPCallout;
	ParametrosEntrada entrada;

    public GerarParcelaDiariasUtilizadasUseCase(ParametrosEntrada entrada) {
        this.entrada = entrada;
        this.parcelaSAPCallout = new ParcelaSAPCallout(entrada.log, entrada.token);
    }
    
    public void iniciar() {
        try {

            ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
            parcela = montarParcelaParaDiariaUtilizadaEmCancelamento(this.entrada.assinatura);

            try {
                parcela = this.parcelaSAPCallout.criarParcela(parcela);
            } catch (Exception ex) {
                System.debug('Exception GerarParcelaDiariasUtilizadasUseCase >>> ' + ex.getMessage());
                System.debug(ex.getStackTraceString());

                String message = ex.getMessage();

                if (message.contains('Read timed out')) {

                    ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                    event.ItemDeManutencaoId__c      = this.entrada.itemDiariasUtilizadas.Id;
                    event.CardCode__c                = parcela.CardCode;
                    event.NumAtCard__c               = parcela.NumAtCard;
                    event.UCategory__c               = parcela.DocumentLines[0].U_Category;
                    event.UnitPrice__c               = parcela.DocumentLines[0].UnitPrice;
                    event.Tentativa__c               = 1;

                    EventBus.publish(event);
                }
            }

            if (parcela.criada()) {
                this.entrada.itemDiariasUtilizadas.DocEntry__c = parcela.DocEntry;
                this.entrada.itemDiariasUtilizadas.DocNum__c = parcela.DocNum;
                this.entrada.itemDiariasUtilizadas.TransNum__c = parcela.TransNum;
            }
        } catch (Exception ex) {
            System.debug('Exception GerarParcelaDiariasUtilizadasUseCase >>> ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
            this.entrada.log.excecaoSemSalvar(ex);
        }
    }
    
    private ParcelaSAPCallout.Parcela montarParcelaParaDiariaUtilizadaEmCancelamento(SBQQ__Subscription__c sub) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = sub.SBQQ__Account__r.Id_SAP_txt__c ?? sub.SBQQ__Account__r.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(Date.today());
        parcela.NumAtCard = 'Diárias utilizadas - ' + sub.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = sub.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(sub);
        parcela.ControlAccount = String.valueOf(sub.SBQQ__Product__r.Control_Account__c);
        parcela.JournalMemo = obterNomeParcelao();

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = this.entrada.itemDiariasUtilizadas.ValorTotal__c;
        item.Usage = USAGE;
        item.AgreementNo = sub.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = sub.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.U_IdAux = this.entrada.itemDiariasUtilizadas.Name;
        item.CostingCode = COSTINGCODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        return parcela;
    }
    
    public String montarComentario(SBQQ__Subscription__c sub) {
        Datetime startDate = sub.SBQQ__Contract__r.startDate;
        Datetime endDate = sub.SBQQ__Contract__r.endDate;

        return String.format('Contrato filho {0}. Validade de {1} à {2}', new List<String> {
            sub.SBQQ__Contract__r.ContractNumber,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    public String obterNomeParcelao() {
        return 'Parcela - Diárias utilizadas - ' + this.entrada.itemDiariasUtilizadas.Assinatura__r.Name;
    }
    
    public class ParametrosEntrada {
        public Log log;
        public TokenSap token;
        public Item_de_manutencao__c itemDiariasUtilizadas;
        public SBQQ__Subscription__c assinatura;
    }
}
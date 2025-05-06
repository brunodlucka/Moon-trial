/**
 * Classe utilizada para criar uma parcela no SAP da taxa de prorrogação de assinatura. 
 * Autor: Leonardo Barão
 * Data: 17/07/2023
 */
public class GerarParcelaTaxaProrrogacaoSAPUseCase {
    ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

    ParcelaSAPCallout parcelaSAPCallout;
    ParametrosEntrada parametros;

    Date dataCriacao;

    public GerarParcelaTaxaProrrogacaoSAPUseCase(ParametrosEntrada parametros) {
        this.parametros = parametros;
        this.parcelaSAPCallout = new ParcelaSAPCallout(parametros.log, new TokenSAP(parametros.log));
    }

    public void iniciar() {
        ParcelaSAPCallout.Parcela parcela;

        try {
            parcela = this.parcelaSAPCallout.criarParcela(montarParcelaTaxaDeProrrogacao());

            if (parcela.criada()) {
                this.parametros.itemDeManutencao.DocEntry__c = parcela.DocEntry;
                this.parametros.itemDeManutencao.DocNum__c = parcela.DocNum;
                this.parametros.itemDeManutencao.TransNum__c = parcela.TransNum;
            }
        } catch (Exception ex) {
            this.parametros.log.excecaoSemSalvar(ex);

            String message = ex.getMessage();

            System.debug('message --> ' + message);
            System.debug('StackTrace --> ' + ex.getStackTraceString());

            if (message.contains('Read timed out')) {

                ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                event.ItemDeManutencaoId__c      = this.parametros.itemDeManutencao.Id;
                event.CardCode__c                = parcela.CardCode;
                event.NumAtCard__c               = parcela.NumAtCard;
                event.UCategory__c               = parcela.DocumentLines[0].CostingCode2;
                event.UnitPrice__c               = parcela.DocumentLines[0].UnitPrice;
                event.Tentativa__c               = 1;

                EventBus.publish(event);
            }
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaTaxaDeProrrogacao() {
        Date dataDoc = this.dataCriacao ?? this.parametros.casoProrrogacao.CreatedDate.date();

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.NumAtCard = this.parametros.assinatura.Name;
        parcela.DocDate = String.valueOf(dataDoc);
        parcela.DocDueDate = String.valueOf(this.parametros.assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c);
        parcela.ControlAccount = formatarControlAccount(String.valueOf(this.parametros.assinatura.SBQQ__Product__r.Control_Account__c));
        parcela.SequenceSerial = this.parametros.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.CardCode = this.parametros.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.parametros.assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.Comments = montarComentario();
        parcela.JournalMemo = 'Parcela - Taxa de prorrogação - ' + this.parametros.assinatura.Name;

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = usagesSAP.UsageTaxaProrrogacao__c.intValue().toString();
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.Usage = usagesSAP.UsageTaxaProrrogacao__c.intValue().toString();
        item.U_TypeId = '1';
        item.ItemCode = codeSAP.TaxaProrrogacaoItemCode__c;
        item.CostingCode = codeSAP.VendaCostingCode__c;
        item.AgreementRowNumber = '1';
        item.Quantity = 1;
        item.UnitPrice = this.parametros.itemDeManutencao.Valor__c;
        item.CostingCode2 = this.parametros.assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.AgreementNo = this.parametros.assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.U_IdAux = this.parametros.itemDeManutencao.Name;

        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        return parcela;
    }

    private String formatarControlAccount(String controlAccount){

        String controlAccountFormatada;

        if (controlAccount != null && controlAccount.length() >= 9) {
            String parte1 = controlAccount.substring(0, 1);
            String parte2 = controlAccount.substring(1, 3);
            String parte3 = controlAccount.substring(3, 5);
            String parte4 = controlAccount.substring(5, 7);
            String parte5 = controlAccount.substring(7, 9);
            
            controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
        }

        return controlAccountFormatada;
    }

    public String montarComentario() {
        Date dataInicio = this.parametros.assinatura.SBQQ__SubscriptionStartDate__c;
        Date dataFim = this.parametros.mesesProrrogados != null ? this.parametros.assinatura.SBQQ__EndDate__c.addMonths(this.parametros.mesesProrrogados) : this.parametros.assinatura.SBQQ__EndDate__c;

        return String.format('Taxa de prorrogação da assinatura {0}. Validade de {1} à {2}', new String[] { 
            this.parametros.assinatura.Name,
            CSUtils.formatDate(dataInicio, 'dd/MM/yyyy'),
            CSUtils.formatDate(dataFim, 'dd/MM/yyyy')
        });
    }

    // setter data criação
    public void setDataCriacaoParcela(Date dataCriacao) {
        this.dataCriacao = dataCriacao;
    }

    public class ParametrosEntrada {
        public Log log;
        public SBQQ__Subscription__c assinatura;
        public Item_de_manutencao__c itemDeManutencao;
        public Integer mesesProrrogados;
        public Case casoProrrogacao;
    }
}
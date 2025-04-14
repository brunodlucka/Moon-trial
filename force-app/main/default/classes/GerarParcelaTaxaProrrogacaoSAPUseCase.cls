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

    public GerarParcelaTaxaProrrogacaoSAPUseCase(ParametrosEntrada parametros) {
        this.parametros = parametros;
        this.parcelaSAPCallout = new ParcelaSAPCallout(parametros.log, new TokenSAP(parametros.log));
    }

    public void iniciar() {
        try {
            ParcelaSAPCallout.Parcela parcela = this.parcelaSAPCallout.criarParcela(montarParcelaTaxaDeProrrogacao());

            if (parcela.criada()) {
                this.parametros.itemDeManutencao.DocEntry__c = parcela.DocEntry;
                this.parametros.itemDeManutencao.DocNum__c = parcela.DocNum;
                this.parametros.itemDeManutencao.TransNum__c = parcela.TransNum;
            }
        } catch (Exception ex) {
            this.parametros.log.excecaoSemSalvar(ex);
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaTaxaDeProrrogacao() {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.NumAtCard = this.parametros.assinatura.Name;
        parcela.DocDate = String.valueOf(this.parametros.casoProrrogacao.CreatedDate);
        parcela.DocDueDate = String.valueOf(this.parametros.assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c);
        parcela.ControlAccount = String.valueOf(this.parametros.assinatura.SBQQ__Product__r.Control_Account__c);
        parcela.SequenceSerial = this.parametros.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.CardCode = this.parametros.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.parametros.assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.Comments = montarComentario();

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
        item.U_Category = this.parametros.assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.AgreementNo = this.parametros.assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;

        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        return parcela;
    }

    public String montarComentario() {
        Date dataInicio = this.parametros.assinatura.SBQQ__SubscriptionStartDate__c;
        Date dataFim = this.parametros.assinatura.SBQQ__EndDate__c.addMonths(this.parametros.mesesProrrogados);

        return String.format('Taxa de prorrogação da assinatura {0}. Validade de {1} à {2}', new String[] { 
            this.parametros.assinatura.Name,
            CSUtils.formatDate(dataInicio, 'dd/MM/yyyy'),
            CSUtils.formatDate(dataFim, 'dd/MM/yyyy')
        });
    }

    public class ParametrosEntrada {
        public Log log;
        public SBQQ__Subscription__c assinatura;
        public Item_de_manutencao__c itemDeManutencao;
        public Integer mesesProrrogados;
        public Case casoProrrogacao;
    }
}
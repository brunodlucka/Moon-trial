public class GerarParcelaMultaSAPUseCase {
    ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

    ParcelaSAPCallout parcelaSAPCallout;
    PeriodoVindiCallout periodoVindiCallout;
    ParametrosEntrada parametros;

    Date dataCriacao;

    public GerarParcelaMultaSAPUseCase(ParametrosEntrada parametros){
        this.parametros = parametros;
        this.parcelaSAPCallout = new ParcelaSAPCallout(parametros.log, parametros.token);
        this.periodoVindiCallout = new PeriodoVindiCallout(parametros.log);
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
                    event.UCategory__c               = parcela.DocumentLines[0].CostingCode2;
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
        Date dataDoc = this.dataCriacao ?? Date.today();

        Integer ultimoCiclo = this.periodoVindiCallout.obterUltimoCicloPeloIdAssinatura(this.parametros.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        if(ultimoCiclo == null) ultimoCiclo = 0;

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = this.parametros.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.parametros.assinatura.SBQQ__Account__r.Id_SAP__c;
        parcela.DocDate = String.valueOf(dataDoc);
        parcela.DocDueDate = String.valueOf(this.parametros.assinatura.SBQQ__Contract__r.Data_do_ultimo_vencimento__c);
        parcela.NumAtCard = obterDescNumAtCard() + this.parametros.assinatura.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceSerial = this.parametros.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario();
        parcela.ControlAccount = formatarControlAccount(codeSAP.MultaControlAccount__c);
        parcela.JournalMemo = obterNomeParcelao();
        parcela.DocType = 'I';
        parcela.SequenceCode = '-2';
        parcela.PaymentGroupCode = -1;
        parcela.U_MON_AssinaturaSF = this.parametros.assinatura.Name;

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = usagesSAP.UsageMulta__c.intValue().toString();
        parcela.TaxExtension = taxExtension;  

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = codeSAP.MultaItemCode__c;
        item.Quantity = 1;
        item.UnitPrice = this.parametros.itemMulta.ValorTotal__c;
        item.Usage = usagesSAP.UsageMulta__c.intValue().toString();
        item.AgreementNo = this.parametros.assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.CostingCode2 = this.parametros.assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.CostingCode = codeSAP.VendaCostingCode__c;
        item.U_IdAux = this.parametros.itemMulta.Name;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };

        if (!multaDeCancelamento()) {
            parcela.PaymentGroupCode = 1;
            parcela.NumberOfInstallments = this.parametros.itemMulta.CiclosTotais__c.intValue();
            List<ParcelaSAPCallout.Parcelinha> parcelinhas = new List<ParcelaSAPCallout.Parcelinha>();
            Integer cicloDeCobranca = (ultimoCiclo + 1);
            
            for (Integer i = 0; i < this.parametros.itemMulta.CiclosTotais__c; i++) {
                ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
                parcelinha.Total = this.parametros.itemMulta.Valor__c;
                parcelinha.DueDate = dataDoc.addMonths(i);
                parcelinha.U_MON_CicloCobranca = cicloDeCobranca;
                parcelinhas.add(parcelinha);

                cicloDeCobranca ++;
            }

            parcela.DocumentInstallments = parcelinhas;
        }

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

    // setter data criação
    public void setDataCriacaoParcela(Date dataCriacao) {
        this.dataCriacao = dataCriacao;
    }

    public class ParametrosEntrada {
        public Log log;
        public TokenSap token;
        public Item_de_manutencao__c itemMulta;
        public SBQQ__Subscription__c assinatura;
    }
}
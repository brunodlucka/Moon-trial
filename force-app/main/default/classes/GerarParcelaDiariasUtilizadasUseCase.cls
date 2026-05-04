public class GerarParcelaDiariasUtilizadasUseCase {
    ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

    ParcelaSAPCallout parcelaSAPCallout;
	ParametrosEntrada entrada;

    public GerarParcelaDiariasUtilizadasUseCase(ParametrosEntrada entrada) {
        this.entrada = entrada;
        this.parcelaSAPCallout = new ParcelaSAPCallout(entrada.log, entrada.token);
    }
    
    public void iniciar() {
        try {

<<<<<<< HEAD
=======
            System.debug('[GerarParcelaDiariasUtilizadasUseCase] > iniciar');
            System.debug('[GerarParcelaDiariasUtilizadasUseCase] > this.entrada: ' + this.entrada);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
                    event.UCategory__c               = parcela.DocumentLines[0].CostingCode2;
                    event.UnitPrice__c               = parcela.DocumentLines[0].UnitPrice;
                    event.Tentativa__c               = 1;

                    EventBus.publish(event);
                }
            }

            if (parcela.criada()) {
<<<<<<< HEAD
=======

                System.debug('[GerarParcelaDiariasUtilizadasUseCase] > ENTROU NO IF DE PARCELA CRIADA');
                System.debug('[GerarParcelaDiariasUtilizadasUseCase] > this.entrada.itemDiariasUtilizadas: ' + this.entrada.itemDiariasUtilizadas);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(Date.today());
        parcela.NumAtCard = 'Diárias utilizadas - ' + sub.SBQQ__Contract__r.ContractNumber;
        parcela.SequenceSerial = sub.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(sub);
        parcela.ControlAccount = formatarControlAccount(String.valueOf(sub.SBQQ__Product__r.Control_Account__c));
        parcela.JournalMemo = obterNomeParcelao();

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = codeSAP.VendaItemCode__c;
        item.Quantity = 1;
        item.UnitPrice = this.entrada.itemDiariasUtilizadas.ValorTotal__c;
        item.Usage = usagesSAP.UsageVendaPadrao__c.intValue().toString();
        item.AgreementNo = sub.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.CostingCode2 = sub.SBQQ__Product__r.Categoria_SAP__c;
        item.U_IdAux = this.entrada.itemDiariasUtilizadas.Name;
        item.CostingCode = codeSAP.VendaCostingCode__c;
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
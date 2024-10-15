public class GerarParcelaDiariasUtilizadasUseCase {
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    
    ParcelaSAPCallout parcelaSAPCallout;
	ParametrosEntrada entrada;

    public GerarParcelaDiariasUtilizadasUseCase(ParametrosEntrada entrada) {
        this.entrada = entrada;
        this.parcelaSAPCallout = new ParcelaSAPCallout(entrada.log, entrada.token);
    }
    
    public void iniciar() {
        try {
            for(SBQQ__QuoteLine__c linha : entrada.linhas) {
                if(!linhaDeRecorrencia(linha))
                    continue;

                ParcelaSAPCallout.Parcela parcela = this.parcelaSAPCallout.criarParcela(montarParcelaParaDiariaUtilizadaEmCancelamento(linha));
                System.debug('Gabriel >>>> Parcela criada para diarias utilizadas >>>> ' +  parcela);
                if(parcela.criada()){
                    Item_de_manutencao__c item = new Item_de_manutencao__c();
                    item.DocEntry__c = parcela.DocEntry;
                    item.DocNum__c = parcela.DocNum;
                    item.TransNum__c = parcela.TransNum;

                    this.entrada.itemDeManutencao = item;
                }
            }

            vincularLogsAoCaso();

        } catch (Exception ex) {
            this.entrada.log.excecaoSemSalvar(ex);
        }
    }
    
    private ParcelaSAPCallout.Parcela montarParcelaParaDiariaUtilizadaEmCancelamento(SBQQ__QuoteLine__c linha) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = entrada.conta.Id_SAP_txt__c ?? entrada.conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;
        parcela.DocDate = String.valueOf(Date.today());
        parcela.DocDueDate = String.valueOf(Date.today());
        parcela.NumAtCard = entrada.contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        if(saldoFinalPositivo(entrada.saldoFinal)) {
            parcela.SequenceSerial = entrada.conta.Id_Assinatura_Vindi__c;
        }
        else {
            parcela.SequenceSerial = entrada.casoCancelamento.Id_Fatura_Vindi__c;
        }
        parcela.Comments = montarComentario();
        parcela.ControlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = valorDiariasUtilizadas(entrada.assinatura);
        item.Usage = USAGE;
        item.AgreementNo = entrada.contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }
    
    private Boolean linhaDeRecorrencia(SBQQ__QuoteLine__c linha) {
        return linha.SBQQ__Product__r?.Control_Account__c != null && linha.SBQQ__Product__r.Categoria_SAP__c != null;
    }
    
    public String montarComentario() {
        return 'Contrato filho ' +  entrada.contrato.ContractNumber + '. Validade de ' + entrada.contrato.StartDate.format() + ' à ' + entrada.contrato.endDate.format();
    }
    
    private Decimal valorDiariasUtilizadas(SBQQ__Subscription__c assinatura) {
        return assinatura.DiariasUtilizadas__c * assinatura.SBQQ__NetPrice__c;
    }
    
    private void vincularLogsAoCaso() {
        for(Log__c log : entrada.log.logs) {
            if(log.Tipo__c == LogTipo.INTEGRACAO_PARCELA_SAP) {
                log.Caso__c = entrada.casoCancelamento.Id;
            }
        }
    }
    
    private Boolean saldoFinalPositivo(Decimal saldoFinal) {
    	return entrada.saldoFinal >= 0;
    }
    
    public class ParametrosEntrada {
        public Account conta;
        public Contract contrato;
        public Log log;
        public TokenSap token;
        public Decimal saldoFinal;
        public List<SBQQ__QuoteLine__c> linhas;
        public SBQQ__Subscription__c assinatura;
        public Case casoCancelamento;
        public Item_de_manutencao__c itemDeManutencao;
    }
}
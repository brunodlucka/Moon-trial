/**
 * @Author: Eduardo Murakami
 * @Descrição: Classe UseCase para gerar parcela no SAP
 * @Data: 10/05/2022
 */
public class GerarParcelaSAPUseCase {
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    private static final String COSTING_CODE = '11212200';

    AssetRepository diariaRepo;
    ParcelaSAPCallout parcelaSAPCallout;
    Log log;
    Account conta;
    Contract contrato;
    List<SBQQ__QuoteLine__c> linhas;
    Decimal totalMultas = 0;
    Product2 produtoMulta;
    SBQQ__QuoteLine__c linhaMultaDeReducao;
    SBQQ__Subscription__c assinatura;
    String categoriaSap;

    public GerarParcelaSAPUseCase(Account conta, List<SBQQ__QuoteLine__c> linhas, Contract contrato, Log log, TokenSap token) {
        this.conta = conta;
        this.linhas = linhas;
        this.contrato = contrato;
        this.log = log;
        this.parcelaSAPCallout = new ParcelaSAPCallout(log, token);
    }

    public static String formatarData(Date data) {
        String dia = String.valueOf(data.day()).leftPad(2, '0');
        String mes = String.valueOf(data.month()).leftPad(2, '0');
        String ano = String.valueOf(data.year());

        return ano + '-' + mes + '-' + dia;
    }

    public void iniciar() {
        try {
            for(SBQQ__QuoteLine__c linha : linhas) {
                ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();

                if(!linhaDeRecorrencia(linha)) 
                    continue;

                    parcela = this.parcelaSAPCallout.criarParcela(montarParcelaParaQuoteLine(linha, conta, contrato));

                System.debug('Parcela' +  parcela);
                if(parcela.criada()){
                    linha.DocEntry__c = parcela.DocEntry;
                    linha.DocNum__c = parcela.DocNum;
                    linha.TransNum__c = parcela.TransNum;
                }
            }
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private void vincularLogsAoCaso(Case casoCancelamento) {
        for(Log__c log : this.log.logs) {
            if(log.Tipo__c == LogTipo.INTEGRACAO_PARCELA_SAP) {
                log.Caso__c = casoCancelamento.Id;
            }
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaParaQuoteLine(SBQQ__QuoteLine__c linha, Account conta, Contract contrato) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;

        SBQQ__Subscription__c assinatura = [
            SELECT Id, CreatedDate 
            FROM SBQQ__Subscription__c 
            WHERE SBQQ__QuoteLine__c = :linha.Id AND SBQQ__Contract__c = :contrato.id LIMIT 1];
        parcela.DocDate = String.valueOf(assinatura.CreatedDate);

        parcela.DocDueDate = String.valueOf(contrato.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = conta.Id_Assinatura_Vindi__c;// Depende se o cancelamento é debito ou crédito
        parcela.Comments = montarComentario(contrato.ContractNumber, contrato.StartDate, contrato.endDate);
        parcela.ControlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;        

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = linha.SBQQ__NetTotal__c;
        item.Usage = USAGE;
        item.AgreementNo = contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }

    private Boolean linhaDeRecorrencia(SBQQ__QuoteLine__c linha) {
        return linha.SBQQ__Product__r?.Control_Account__c != null && linha.SBQQ__Product__r.Categoria_SAP__c != null;
    }
    
    private String montarComentario(String numeroContrato, Date startDate, Date endDate) {
        return 'Contrato filho ' +  numeroContrato + '. Validade de ' + startDate.format() + ' à ' + endDate.format();
    }

}

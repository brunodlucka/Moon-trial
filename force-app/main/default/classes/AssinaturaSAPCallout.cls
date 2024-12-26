/**
* @Author: Bruno Pereira
* @Descrição: Integração com o SAP para utilização dos dados.
* @Data: 29/10/2021
*/

public class AssinaturaSAPCallout extends BaseCallOut{
    Log log;
    AccountRepository accountRepo;
    QuoteRepository quoteRepo;
    TokenSAP token;

    public AssinaturaSAPCallout(Log log) {
        this.log = log;
        this.accountRepo = new AccountRepository();
        this.quoteRepo = new QuoteRepository();
        this.token = new TokenSAP(this.log);
    }

    public AssinaturaSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.accountRepo = new AccountRepository();
        this.quoteRepo = new QuoteRepository();
        this.token = token;
    }

    public SubscriptionResponse consultar(String idAssinaturaSap){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('ConsultaAssinaturaSap')
                .addPath('(' + idAssinaturaSap + ')')
                .setHeader(header)
                .send();

        SubscriptionResponse assinaturaResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return assinaturaResponse;
    }

    public SubscriptionResponse cadastrar(Subscription subscription) {
            Map<String,String> header = new Map<String,String>();
            header.put('Cookie', this.token.obter());

            HttpRestBuilder builder = new HttpRestBuilder();
            response = builder
                .setCustomSettings('CriarAssinaturaSAP')
                .setHeader(header)
                .setBody((JSON.serialize(subscription, true)))
                .send();

            SubscriptionResponse assinaturaResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
            this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
            return assinaturaResponse;
    }

    public Integer atualizar(String idAssinaturaSap, Subscription subscription){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('AtualizarAssinaturaSap')
                .addPath('(' + idAssinaturaSap + ')')
                .setHeader(header)
                .setBody((JSON.serialize(subscription, true)))
                .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return response.getStatusCode();
    }

    public class SubscriptionResponse {
        public Integer AgreementNo { get; set; }
        public String BPCode { get; set; }
        public String BPName { get; set; }
        public List<BlanketAgreementsItemsLine> BlanketAgreements_ItemsLines { get; set; }
        
        public List<BlanketAgreementsItemsLine> getItensAssinatura() {
            return this.BlanketAgreements_ItemsLines != null ? this.BlanketAgreements_ItemsLines : new List<BlanketAgreementsItemsLine>();
        }
    }

    public class BlanketAgreementsItemsLine {
        public String ItemNo { get; set; }
        public Integer AgreementRowNumber { get; set; }
        public String ItemDescription { get; set; }
        public Integer ItemGroup { get; set; }
        public Double PlannedQuantity { get; set; }
        public Double UnitPrice { get; set; }
        public Double U_PriceBefDi { get; set; }
        public String FreeText { get; set; }
        public String PriceCurrency { get; set; }

        public BlanketAgreementsItemsLine criar(Decimal PlannedQuantity, Decimal UnitPrice, Decimal U_PriceBefDi, BlanketAgreementsItemsLine item){
            this.ItemNo = item.ItemNo;
            this.AgreementRowNumber = item.AgreementRowNumber;
            this.ItemDescription = item.ItemDescription;
            this.ItemGroup = item.ItemGroup;
            this.PlannedQuantity = PlannedQuantity;
            this.UnitPrice = UnitPrice;
            this.U_PriceBefDi = U_PriceBefDi;
            this.PriceCurrency = 'R$';
            return this;
        }
    }

    public class Subscription {
        public String StartDate { get; set; }
        public String EndDate { get; set; }
        public String SigningDate { get; set; }
        public String AgreementType { get; set; }
        public String Status { get; set; }
        public string AgreementMethod { get; set; }
        public String Renewal { get; set; }
        public Integer U_TitNumber { get; set; }
        public Integer U_PeriodSeq { get; set; }
        public String Description { get; set; }
        public String BPCode { get; set; }
        public String U_CancMemo { get; set; }
        public String TerminateDate { get; set; }
        public List<BlanketAgreementsItemsLine> BlanketAgreements_ItemsLines { get; set; }
        public String U_StartDate { get; set; }
        public String U_EndDate { get; set; }
        public String PaymentTerms { get; set; }

        public Subscription converterItensRecebidosPeloGetDa(List<SBQQ__QuoteLine__c> quoteLines, Account conta, ItensAssinaturaSAPCallout.ProductItemsResponse productItemsResponse, Contract contrato) {
            List<BlanketAgreementsItemsLine> listaItemsLine = new List<BlanketAgreementsItemsLine>();
            Map<String,SBQQ__QuoteLine__c> mapLines = new Map<String,SBQQ__QuoteLine__c>();
            for(SBQQ__QuoteLine__c quoteline : quoteLines){
                mapLines.put(quoteline.SBQQ__Product__r.IdSAP__c, quoteline);
            }

            System.debug('quoteLines[0] --> ' + quoteLines[0]);
            System.debug('QuotePickListsValues.MENSAL --> ' + QuotePickListsValues.MENSAL);
            System.debug('quoteLines[0]?.SBQQ__Quote__r?.Recorrencia__c --> ' + quoteLines[0]?.SBQQ__Quote__r?.Recorrencia__c);
            
            this.StartDate = String.valueOf(contrato.StartDate.addYears(-1));
            this.EndDate = String.valueOf(contrato.EndDate.addYears(2));
            this.SigningDate = String.valueOf(contrato.StartDate);
            this.AgreementType = 'atGeneral';
            this.Status = 'asApproved';
            this.AgreementMethod = 'amItem';
            this.Renewal = 'tNO';
            this.U_TitNumber = Integer.valueOf(contrato.Contrato_Pai__r.Name.remove('CP'));
            this.U_PeriodSeq = Integer.valueOf(contrato.ContractNumber.remove('CF'));
            this.Description = 'CP'+this.U_TitNumber + ' - ' + 'CF'+this.U_PeriodSeq;
            this.BPCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
            this.U_StartDate = String.valueOf(contrato.StartDate.addYears(-1));
            this.U_EndDate = String.valueOf(contrato.EndDate.addYears(2));
            this.PaymentTerms = quoteLines[0]?.SBQQ__Quote__r?.Recorrencia__c == QuotePickListsValues.MENSAL ? '25' : '-1';

            for(ItensAssinaturaSAPCallout.Value value : productItemsResponse.value) {
                BlanketAgreementsItemsLine itemRecebido = new BlanketAgreementsItemsLine();

                if(maplines.get(value.ItemCode) !=null) {
                    SBQQ__QuoteLine__c linha = mapLines.get(value.ItemCode);
                    itemRecebido.ItemNo = value.ItemCode;
                    itemRecebido.ItemDescription = value.ItemName;
                    itemRecebido.PlannedQuantity = Integer.valueOf(linha.SBQQ__Quantity__c);
                    itemRecebido.ItemGroup = 104;
                    itemRecebido.UnitPrice = linha.SBQQ__NetPrice__c;
                    itemRecebido.U_PriceBefDi = linha.SBQQ__ListPrice__c;
                    itemRecebido.FreeText = 'Gerado pelo Salesforce';
                }else{
                    itemRecebido.ItemNo = value.ItemCode;
                    itemRecebido.ItemDescription = value.ItemName;
                    itemRecebido.PlannedQuantity = 1;
                    itemRecebido.ItemGroup = 104;
                    itemRecebido.UnitPrice = 0;
                    itemRecebido.U_PriceBefDi = 0;
                    itemRecebido.FreeText = 'Gerado pelo Salesforce';
                }
                listaItemsLine.add(itemRecebido);
            }
            this.BlanketAgreements_ItemsLines = listaItemsLine;
            return this;
        }
    }
}
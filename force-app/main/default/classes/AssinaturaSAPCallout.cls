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

    public AssinaturaEncontradaResponse consultaPorIdSap(Contract contrato){
        // String dataInicio = String.valueOf(contrato.StartDate.addYears(-1));
        // String dataFim = String.valueOf(contrato.EndDate.addYears(2));
        // String descricao = 'CP'+Integer.valueOf(contrato.Contrato_Pai__r.Name.substring(2)) + ' - ' + 'CF'+Integer.valueOf(contrato.ContractNumber);
        // String idSAP = contrato.Account.Id_SAP__c;
        String numeroContratoPai = contrato.Contrato_Pai__r.Name.substring(2);
        String numeroContratoFilho = contrato.ContractNumber;
        // Map<String, String> params = new Map<String, String>{
        //     '$filter' => EncodingUtil.urlEncode('BPCode eq \'' + idSAP + '\' and StartDate eq \'' + dataInicio + '\' and EndDate eq \'' + dataFim + '\'', 'UTF-8'),
        //     '$select' => EncodingUtil.urlEncode('AgreementNo,StartDate,EndDate,Description,Status', 'UTF-8'),
        //     '$orderby' => EncodingUtil.urlEncode('AgreementNo desc', 'UTF-8')
        // };
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        HttpResponse response = builder
            .setEndpoint('callout:SAP/SQLQueries(\'UMBRELLA_CONTRACT_INFO\')/List?contratoPai='+numeroContratoPai+'&contratoFilho='+numeroContratoFilho)
            .setMethod('GET')
            .setHeader(header)
            .send();
        AssinaturaEncontradaResponse result;
        try{
            System.debug(response.getBody());
            String body = response.getBody()
                .replace('Contrato_Pai__c','Contrato_Pai')
                .replace('ID_Assinatura_SAP__c','ID_Assinatura_SAP');
            result = (AssinaturaEncontradaResponse)JSON.deserialize(body, AssinaturaEncontradaResponse.class);

        }catch(Exception e){

            System.debug(e.getMessage());
            return null;
        }
        return result;
    }

    public List<AssinaturaCriada> obterAssinaturaCriadaNoSAP(String filter) {

        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ObterAssinaturaCriadaNoSAP')
            .setMethod('GET')
            .addPath(filter)
            .setHeader(header)
            .send();

        if(!sucesso()) 
        {
            throw new CallOutSAPException('Houve um erro ao tentar consultar as parcelas --> ' + response.getBody());

        }

        AssinaturaCriadaResponse getResult = (AssinaturaCriadaResponse)JSON.deserialize(response.getBody().replace('T00:00:00Z', ''), AssinaturaCriadaResponse.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_PARCELA_SAP);
       
        return getResult?.value;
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

            String paymentTermString = '';

            List<BlanketAgreementsItemsLine> listaItemsLine = new List<BlanketAgreementsItemsLine>();
            // Map<String,SBQQ__QuoteLine__c> mapLines = new Map<String,SBQQ__QuoteLine__c>();
            // for(SBQQ__QuoteLine__c quoteline : quoteLines){
            //     mapLines.put(quoteline.SBQQ__Product__r.IdSAP__c, quoteline);
            // }
            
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
            this.U_StartDate = String.valueOf(contrato.StartDate);
            this.U_EndDate = String.valueOf(contrato.EndDate);
            Boolean recorrenciaMensal = (quoteLines[0]?.SBQQ__Quote__r?.Recorrencia__c == QuotePickListsValues.MENSAL || String.isEmpty(quoteLines[0]?.SBQQ__Quote__r?.Recorrencia__c));


            paymentTermString = recorrenciaMensal ? '1' : '-1';


            this.PaymentTerms = paymentTermString;
            
            Integer qtdItemReserva = 0;
            Decimal valorItemReserva = 0;
            Decimal valorItemReservaSemDesconto = 0;

            for (SBQQ__QuoteLine__c linha : quoteLines) {

                if (linha.SBQQ__Product__r.Name == 'Taxa de Adesăo') {
                    continue;
                }

                qtdItemReserva += linha.SBQQ__Quantity__c.intValue();
                valorItemReserva += linha.SBQQ__NetTotal__c;
                valorItemReservaSemDesconto += linha.SBQQ__ListTotal__c;
            }

            BlanketAgreementsItemsLine itemRecebido = new BlanketAgreementsItemsLine();
                                       itemRecebido.ItemNo = '0000002';
                                       itemRecebido.PlannedQuantity = qtdItemReserva;
                                       itemRecebido.ItemGroup = 104;
                                       itemRecebido.UnitPrice = (valorItemReserva / qtdItemReserva);
                                       itemRecebido.U_PriceBefDi = (valorItemReservaSemDesconto / qtdItemReserva);
                                       itemRecebido.FreeText = 'Gerado pelo Salesforce';
                                       itemRecebido.PriceCurrency = 'R$';
                                       itemRecebido.AgreementRowNumber = 1;

            listaItemsLine.add(itemRecebido);

            List<String> itemNOs = new List<String>{'0000000', '0000001', '0000003', '0000004', '0000005', '0000006', '0000007', '0000008', '0000009', '0000010', '0000011', '0000015', '0000016', '0000134'};

            for (String item : itemNOs) {
                BlanketAgreementsItemsLine itemSemPrice = new BlanketAgreementsItemsLine();
                itemSemPrice.ItemNo = item;
                itemSemPrice.PlannedQuantity = 1;
                itemSemPrice.ItemGroup = 104;
                itemSemPrice.UnitPrice = null;
                itemSemPrice.U_PriceBefDi = null;
                itemSemPrice.FreeText = 'Gerado pelo Salesforce';
                listaItemsLine.add(itemSemPrice);
            }

            this.BlanketAgreements_ItemsLines = listaItemsLine;
            return this;
        }
    }

    public class AssinaturaCriada {
        public String DocEntry { get; set; }
        public String DocNum { get; set; }
        public String TransNum { get; set; }
    }

    public class AssinaturaEncontradaResponse{
        public List<AssinaturaEncontrada> value {get; set;}
    }
    public class AssinaturaEncontrada{
        public Integer ContractNumber {get; set;}
        public Integer Contrato_Pai {get; set;}
        public String Status {get; set;}
        public Integer ID_Assinatura_SAP {get; set;}
    }

    public class AssinaturaCriadaResponse {
      
        public List<AssinaturaCriada> value {get; set;}
    }
}
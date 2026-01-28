/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de Integração e criação de Assinatura no SAP. 1º Faz um Get dos produtos qe existem no SAP
 * ************Depois, envia de volta esses produtos, com os produtos escolhidos pelo cliente no SF
 * @Data:04/01/2022
 */
public class CriarAssinaturaSAPUseCase {

    private ItensAssinaturaSAPCallout itensSAPCallout;
    private AssinaturaSAPCallout assinaturaSapCallout;
    private QuoteLineRepository quoteLineRepository;
    private Contract contrato;
    private Account conta;
    private SBQQ__Quote__c quote;
    private List<SBQQ__QuoteLine__c> quoteLines;

    public CriarAssinaturaSAPUseCase(Log log, TokenSAP token, Contract contrato, Account conta, SBQQ__Quote__c quote) {
        this.itensSAPCallout = new ItensAssinaturaSAPCallout(log, token);
        this.assinaturaSapCallout = new AssinaturaSAPCallout(log, token);
        this.quoteLineRepository = new QuoteLineRepository();
        this.contrato = contrato;
        this.conta = conta;
        this.quote = quote;
    }

    public CriarAssinaturaSAPUseCase(Log log, TokenSAP token, Contract contrato, Account conta, SBQQ__Quote__c quote, List<SBQQ__QuoteLine__c> quoteLines) {
        this.itensSAPCallout = new ItensAssinaturaSAPCallout(log, token);
        this.assinaturaSapCallout = new AssinaturaSAPCallout(log, token);
        this.quoteLineRepository = new QuoteLineRepository();
        this.contrato = contrato;
        this.conta = conta;
        this.quote = quote;
        this.quoteLines = quoteLines;
    }

    public void iniciar() {
        try{
            if(quoteLines == null) {
                quoteLines = this.quoteLineRepository.obterPorCotacao(new List<String>{quote.Id});
            }            
            AssinaturaSAPCallout.AssinaturaEncontradaResponse assinatura = assinaturaSapCallout.consultaPorIdSap(contrato);
            if(assinatura != null && assinatura.value != null && assinatura.value.size() > 0) {
                contrato.ID_Assinatura_SAP__c = String.valueOf(assinatura.value[0].ID_Assinatura_SAP);
                return;
            }
            ItensAssinaturaSAPCallout.ProductItemsResponse productItemsResponse = itensSAPCallout.consultarTodosProductItemsDoSAP();
            if(productItemsResponse.value != null) {
                AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(quoteLines, conta, productItemsResponse, contrato);
                AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = assinaturaSapCallout.cadastrar(subscription);
                contrato.Id_Assinatura_SAP__c = String.valueOf(subscriptionResponse.AgreementNo);
            }
        }catch(Exception e){
            new Log().excecao(e);
        }
    }
}
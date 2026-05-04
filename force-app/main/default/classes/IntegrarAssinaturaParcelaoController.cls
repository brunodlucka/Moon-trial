@RestResource(urlMapping='/v1/integrar-assinatura-parcelao')
global without sharing class IntegrarAssinaturaParcelaoController {

    @HttpPost
<<<<<<< HEAD
    global static void adicionar(String contractID) {
                    Log log = new Log();
                    TokenSAP token = new TokenSAP(log);
=======
    global static String adicionar(String contractID) {
                    Log log = new Log();
                    TokenSAP token = new TokenSAP(log);
                    String retorno = '';
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    try {
                      
                        Contract contrato = new ContractRepository().obterPor(contractID);
                        Account conta = new AccountRepository().obterPorId(contrato.AccountId);
                        SBQQ__Quote__c cotacao = new QuoteRepository().obterPorId(contrato.SBQQ__Quote__c);
                        List<SBQQ__QuoteLine__c> linhasCotacao = new QuoteLineRepository().obterPorCotacao(new List<String>{cotacao.Id});
                        
                        ItensAssinaturaSAPCallout.ProductItemsResponse productItemsResponse = new ItensAssinaturaSAPCallout(log, token).consultarTodosProductItemsDoSAP();
                        
                        if(productItemsResponse.value != null) {
                            System.debug('encontrou os product itens');
                            AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(linhasCotacao, conta, productItemsResponse, contrato);
                            AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = new AssinaturaSAPCallout(log, token).cadastrar(subscription);
                            System.debug('Id assinatura SAP gerada: ' + String.valueOf(subscriptionResponse.AgreementNo));
                            contrato.Id_Assinatura_SAP__c = String.valueOf(subscriptionResponse.AgreementNo);
                        }
                        Boolean isassinaturaCriadaNoSAP= contrato.Id_Assinatura_SAP__c != null;
                        
                       if(isassinaturaCriadaNoSAP) {
                            System.debug('Assinatura criada no SAP');
                            new GerarParcelaSAPUseCase(conta, linhasCotacao, contrato, log, token).iniciar(); 
<<<<<<< HEAD
                            
=======
                            retorno  = retorno + ' Assinatura criada no SAP ';
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                            for(SBQQ__QuoteLine__c linha : linhasCotacao) {
                                System.debug('Linha de Cotacao ID: ' + linha.Id);
                                System.debug('DocEntry: ' + linha.DocEntry__c);
                                System.debug('DocNum: ' + linha.DocNum__c);
                                System.debug('TransNum: ' + linha.TransNum__c);
<<<<<<< HEAD
                            }          
                        }                         
                        new ContractRepository().atualizar(contrato);
                        new QuoteLineRepository().atualizar(linhasCotacao);    
=======
                                retorno = retorno + ' Linha de Cotacao ID: ' + linha.Id + ' DocEntry: ' + linha.DocEntry__c + 'DocNum: ' + linha.DocNum__c + ' TransNum: ' + linha.TransNum__c;
                            }          
                        }                         
                        new ContractRepository().atualizar(contrato);
                        new QuoteLineRepository().atualizar(linhasCotacao);   
                        return retorno; 
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

                    } catch (Exception ex) {
                        System.debug('Exception gerado: ' + ex.getMessage());
                        log.excecao(ex);
<<<<<<< HEAD
=======
                        return 'Exception gerado: ' + ex.getMessage();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    }
    }
}
@isTest
public class TelaDeResgateDiariasControllerTest {
       @TestSetup
       public static void criarDadosTest() {
           User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
           User u;
           Account conta;
           System.runAs(UserWithRole){
               conta = TestUtils.criarConta(true);
               conta.Numero_do_Documento_1__c = '39137050826';
               update conta;
               Contact contato = TestUtils.criarContato(conta, true);
               
               u = new User(
                   FirstName = 'TestFN2',
                   LastName = 'TestLN2',
                   Email = 'testsf2@invalid.com',
                   ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                   Username = 'testsf2vjkf2@invalidtest.com',
                   Title = 'TestTitle',
                   Alias = 'TeA2',
                   TimeZoneSidKey = 'America/Sao_Paulo',
                   LanguageLocaleKey = 'pt_BR',
                   LocaleSidKey = 'pt_BR',
                   EmailEncodingKey = 'UTF-8',
                   ContactId = contato.Id,
                   isActive = true
               );
               insert u;
           
               System.runAs(u){
                   Contrato_Pai__c con = TestUtils.criarContratoPai(conta, false);
                   con.Forma_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
                   insert con;
               }
   
               Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
               SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);
   
               Product2 basico = TestUtils.criarProdutoBasicoDuplo();
               basico.Valor_Maximo__c = 161.37;
               Product2 completo = TestUtils.criarProdutoCompletoDuplo();
               completo.Valor_Maximo__c = 271.26;
               Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
               List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
               insert listaProdutos;
   
               List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
               Id catalogoPadraoId = Test.getStandardPricebookId();
               PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
               entradasPadrao.add(bookBasico);
               PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
               entradasPadrao.add(bookCompleto);
               insert entradasPadrao;
   
               List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();
               SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
               SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
               linhas.add(linhaBasico);
               linhas.add(linhaCompleto);
               insert linhas;
   
               Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
               Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
   
               SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(true, conta, basico, contratoFilho, linhaBasico);
               
   
               List<Asset> assets = new List<Asset>{
                   new Asset(AccountId = conta.id, Name = 'Credito1', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),  
                     new Asset(AccountId = conta.id, Name = 'Credito2', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                      new Asset(AccountId = conta.id, Name = 'Credito3', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito4', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito5', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito6', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito7', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id),
                   new Asset(AccountId = conta.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assBasico.id)
           };
           
           insert assets;
   
               Entitlement direito = TestUtils.criarDireito(true, conta);
               Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
   
               Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
   
               Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
               resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
               resgate.RecordTypeId = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
               
               insert resgate;
           }
       }
    
    @isTest 
    static void sucessoObterAssinaturaAtivaDoCasoDeReservaTest(){   
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(acc.Id);

        TelaDeResgateDiariasController.Output output = new TelaDeResgateDiariasController.Output();
        output.converterDa(listaAssinaturasAtivas);
        
        Test.startTest();
        output = TelaDeResgateDiariasController.obterAssinaturasAtivas(caso.id);
        Test.stopTest();

        System.assertEquals(10, output.listaAssinaturas[0].diariasDisponiveis);
        System.assertEquals('Básico Duplo', output.listaAssinaturas[0].nomeProduto);       
    }
}
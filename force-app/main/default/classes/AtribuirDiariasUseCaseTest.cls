@isTest
public class AtribuirDiariasUseCaseTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.UTILIZADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert resgate;

        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(false, resgate);
        itemResgate.Valor__c = 1;
        insert itemResgate;

        List<Asset> ativosParaAtualizar = new List<Asset>();
        for (Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativosParaAtualizar.add(ativo);
        }
        update ativosParaAtualizar;
    }

    @isTest 
    public static void testeViaController(){
        String resgateId = [SELECT Id FROM Resgate__c LIMIT 1].Id;

        Test.startTest();
            AtribuirDiariasUseCase.DetalhesAssinaturaDTO detalhe = AtribuirDiariasController.consultarAssinaturas(resgateId);
        Test.stopTest();

        System.assertEquals(resgateId, detalhe.resgateId);
    }

    @isTest 
    public static void testeViaControllerErro(){
        Test.startTest();
            AtribuirDiariasController.consultarAssinaturas(null);
        Test.stopTest();
    }
}
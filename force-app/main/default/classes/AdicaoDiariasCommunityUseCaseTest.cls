@isTest
public class AdicaoDiariasCommunityUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert opp;

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 200.0);
        insert entrada;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.ADICAO_DIARIAS;
        insert assunto;
    }

    @isTest
    static void deveRealizarExecutarProcessoDeAdicaoDeDiariasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = obterProduto();
        AdicaoDiariasCommunityParametros parametros = new AdicaoDiariasCommunityParametros();
        parametros.assinaturaId = conta.Id_Assinatura_Vindi__c;
        parametros.contaId = conta.Id;
        parametros.pricebookId = Test.getStandardPricebookId();
        parametros.produtoId = produto.Id;
        parametros.quantidadeDiariasContratadas = '4';

        Case caso = obterPrimeiroCasoEncontrado();
        System.assertEquals(null, caso);

        Test.startTest();
        new AdicaoDiariasCommunityUseCase(parametros).continuarProcessosSalesforce();
        Test.stopTest();

        caso = obterPrimeiroCasoEncontrado();
        System.assertEquals(CasePickListsValues.PORTAL_CLIENTE, caso.Origin);
        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status);

    }

    static Product2 obterProduto() {
        return [SELECT id FROM Product2 LIMIT 1];
    }

    static Case obterPrimeiroCasoEncontrado() {
        List<Case> cases = [SELECT Id, Origin, Status FROM Case];
        if(!cases.isEmpty())
            return cases.get(0);
        return null;
    }
}

@isTest
public class SalvarDadosReducaoDiariasControllerTest {
    @TestSetup
    static void makeData() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        insert triggerFlow;

        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(true, acc, pai, Test.getStandardPricebookId());

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);

        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;

        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);
    }

    @isTest
    public static void deveSalvarPreviamenteOsDadosDeReducaoDeDiariasQueDependemDeAprovacaoTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        SalvarDadosReducaoDiariasController.FlowInputs input = new SalvarDadosReducaoDiariasController.FlowInputs();
        input.assinaturaId = assinatura.Id;
        input.casoId = caso.Id;
        input.diariasAlteradas = 3;
        input.motivoIsencaoMultaNaoCompensatoria = 'Contenção de gastos';
        input.multaNaoCompensatoria = 100;
        input.tipoReducao = 'Permanente';

        Test.startTest();
        SalvarDadosReducaoDiariasController.salvar(new List<SalvarDadosReducaoDiariasController.FlowInputs> { input });
        Test.stopTest();

        System.debug('DEBUG LOG LB >>> ' + [SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]);

        Case casoReducao = [SELECT Id, Multa_nao_compensatoria__c, Status FROM Case LIMIT 1];
        List<Asset> ativosEmProcessamento = [SELECT Id, Status FROM Asset WHERE Status =: AssetPickListsValues.EM_PROCESSAMENTO];

        Assert.isNotNull(casoReducao);
        Assert.areEqual(CasePickListsValues.AGUARDANDO_APROVACAO, casoReducao.Status);
        Assert.areEqual(100, casoReducao.Multa_nao_compensatoria__c);

        Assert.isNotNull(ativosEmProcessamento);
        Assert.areEqual(3, ativosEmProcessamento.size());
    }
}
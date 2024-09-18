@isTest
public class ContratoPaiRepositoryTest {
    public static final String NOME_CONTA2 = 'Teste Conta sem Contato';
    public static final String CPF_CONTA2 = '13211480706';
    public static final String EMAIL_CONTA2 = 'testeda@contasemcontato.com';

   @TestSetup
   static void criarDados() {
       Account conta = TestUtils.criarConta(true);
       Account contaSemContratoPai = TestUtils.criarConta(false);
       contaSemContratoPai.Name = NOME_CONTA2;
       contaSemContratoPai.Numero_do_Documento_1__c = CPF_CONTA2;
       contaSemContratoPai.Email__c = EMAIL_CONTA2;
       insert contaSemContratoPai;

       Contrato_Pai__c cp = new Contrato_Pai__c();
       cp.Conta__c = conta.Id;
       cp.Status__c = 'Ativo';
       cp.Forma_Pagamento__c = 'Cartão de Crédito';
       cp.Data_Vencimento__c = System.Today().addYears(1);
       insert cp;
    }

    @isTest 
    static void obterPorIdDaConta() {

        Account contaId = [SELECT ID FROM Account WHERE Name != 'Teste Conta sem Contato'];
        List<Id> contaIds = new List<Id>();
        contaIds.add(contaId.Id);

        Test.startTest();
            Contrato_Pai__c contrato = new ContratoPaiRepository().obterPor(contaId.Id);
            Contrato_Pai__c contratoTodosStatus = new ContratoPaiRepository().obterPorAccountIdTodosOsStatus(contaId.Id);
            List<Contrato_Pai__c> contratos = new ContratoPaiRepository().obterPor(contaIds);
        Test.stopTest();

        System.assert(contrato != null);
        System.assert(contratos != null);
        System.assert(contratoTodosStatus != null);
    }

   @isTest
   static void obterPorIdDaConta_Fail() {

    Account contaId = [SELECT ID FROM Account WHERE Name = 'Teste Conta sem Contato'];

    Test.startTest();
    Contrato_Pai__c contrato = new ContratoPaiRepository().obterPor(contaId.Id);
    Test.stopTest();

    System.assert(contrato == null);
    }

    @isTest
    static void obterPorIdTodosOsStatus() {

        Account contaId = [SELECT ID FROM Account LIMIT 1];
        System.debug('Conta criada: ' + contaId);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(contaId, true);
        System.debug('Contrato pai criado: ' + contratoPai);

        Test.startTest();
        Contrato_Pai__c obterContratoPai = new ContratoPaiRepository().obterPorIdTodosOsStatus(contratoPai.Id);
        System.debug('Contrato pai encontrado: ' + obterContratoPai);
        Test.stopTest();

        System.assert(obterContratoPai != null);
    }

    @isTest
    static void obterPorId() {

        Account contaId = [SELECT ID FROM Account LIMIT 1];
        System.debug('Conta criada: ' + contaId);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(contaId, true);
        System.debug('Contrato pai criado: ' + contratoPai);

        Test.startTest();
        Contrato_Pai__c obterContratoPai = new ContratoPaiRepository().obterPorId(contratoPai.Id);
        System.debug('Contrato pai encontrado: ' + obterContratoPai);
        Test.stopTest();

        System.assert(obterContratoPai != null);
    }

    @isTest
    static void obterPorId_Fail() {

        Id idContratoPai = 'a1O05000000HzFJEA0';

        Test.startTest();
        Contrato_Pai__c obterContratoPai = new ContratoPaiRepository().obterPorId(idContratoPai);
        Test.stopTest();

        System.assert(obterContratoPai == null);
    }
    
    @isTest
    static void obterContratosQueExcederamLimiteDeCobrancaTest() {

        Account contaId = [SELECT ID FROM Account LIMIT 1];
        System.debug('Conta criada: ' + contaId);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(contaId, true);
        System.debug('Contrato pai criado: ' + contratoPai);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        update contratoPai;
        
        Integer limiteDeCobranca = 4;

        Test.startTest();                                                    
        List<Contrato_Pai__c> obterContratoPai = new ContratoPaiRepository().obterContratosQueExcederamLimiteDeCobranca(limiteDeCobranca);
        Test.stopTest();

        System.debug('ContratoPai obtido: ' + obterContratoPai);
        System.assert(obterContratoPai != null);
    }

    @IsTest
    static void deveObterContratoPaiComAgendamentoParaAlteracaoDiaCobrancaNaVindiParaHoje(){
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        contratoPai.Data_de_Agendamento_Dia_Vencimento__c = Date.today();

        update contratoPai;


        Test.startTest();
        List<Contrato_Pai__c> actualResult = new ContratoPaiRepository().obterContratoComAgendamentoDeAlteracaoDiaVencimentoParaHoje();
        Test.stopTest();

        Assert.isNotNull(actualResult, 'Não deveria ser nulo o resultado');
        Assert.isTrue(actualResult.size() > 0, 'Deveria possuir resultado');

        for (Contrato_Pai__c cp : actualResult) {
            
            Assert.areEqual(Date.today(), cp.Data_de_Agendamento_Dia_Vencimento__c, 'Deveria ser a data Atual');

        }
        
    }

    @IsTest
    static void naoDeveTerResultadoSeNaoExistirContratosComAgendamntoParaHoje(){
        
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();


        Test.startTest();
        List<Contrato_Pai__c> actualResult = new ContratoPaiRepository().obterContratoComAgendamentoDeAlteracaoDiaVencimentoParaHoje();
        Test.stopTest();

        Assert.isTrue(actualResult?.size() == 0);
        
    }
}
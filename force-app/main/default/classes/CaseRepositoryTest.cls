@isTest
public class CaseRepositoryTest {
    public static final String CASE_ID_INEXISTENTE = '50005000004AiPIAA0';
    public static final String MOTIVO = 'Acomodação e Estrutura';
    public static final String ID_FATURA_VINDI_EXISTENTE = '5990103';
    
    public static final String ID_FATURA_VINDI_INEXISTENTE = '3990120';

    @TestSetup
    static void criarDados(){
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Caso_Trigger__c = true;
        insert triggerFlow;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Id_Fatura_Vindi__c = ID_FATURA_VINDI_EXISTENTE;
        caso.Status = 'Novo';
        caso.Assunto__c = admAssunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Categoria__c = 'Elogio';
        caso.Origin = 'Email';
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        insert caso;

        Administracao_de_Assuntos__c assuntoCancelamentoDeReserva = TestUtils.criarAssuntoCancelamentoDeReservaInadimplente(true);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Status__c = ResgatePickListsValues.UTILIZADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert resgate;
    }

    @isTest
    static void obterPorIdTest() {
        Case casoId = [SELECT ID FROM CASE];

        Test.startTest();
        Case caso = new CaseRepository().obterPorId(casoId.Id);
        Test.stopTest();

        System.assert(caso != null);
    }
    
    @isTest
    static void obterPorIdsTest() {
        List<Case> listaCasos = [SELECT Id FROM Case];
        List<String> listaIds = new List<String>();
        
        for(Case caso : listaCasos) {
            listaIds.add(caso.Id);
        }

        Test.startTest();
        List<Case> casos = new CaseRepository().obterPorIds(listaIds);
        Test.stopTest();

        System.assert(casos !=null);
    }

    @isTest
    static void obterPorId_FAIL() {

        Test.startTest();
        Case caso = new CaseRepository().obterPorId(CASE_ID_INEXISTENTE);
        Test.stopTest();

        System.assert(caso == null);
    }
    
    @isTest
    static void obterCasoPorIdDaFaturaVindiTest() {
        Test.startTest();
        Case caso = new CaseRepository().obterCasoAbertoPor(ID_FATURA_VINDI_EXISTENTE);
        
        System.assert(caso != null);
    }
    
    @isTest
    static void obterCasoPorIdDaFaturaVindiFailTest() {
        Test.startTest();
        Case caso = new CaseRepository().obterCasoAbertoPor(ID_FATURA_VINDI_INEXISTENTE);
        
        System.assert(caso == null);
    }

    @isTest
    static void obterCasosAbertosOuFechadosRecentementeDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Envio_de_email__c = true; 
        assunto.Nivel_de_atendimento__c = CasePickListsValues.SEGUNDO_NIVEL;
        
        update assunto; 

        Test.startTest();
        List<Case> casos = new CaseRepository().obterCasosDeSegundoNivelAbertosOuFechadosRecentementeDa(conta, Date.today().addDays(-15));
        Test.stopTest();

        System.assert(!casos.isEmpty());
    }  
    
    @isTest
    static void obterCasosAbertosInadimplentesTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Id_externo__c = 'AS-0083';
        
        update assunto; 
		Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        caso.Assunto__c = assunto.Id;
        caso.Status = 'Novo';
        update caso;

        Test.startTest();
        List<Case> casos = new CaseRepository().obterCasosInadimplentesAbertoPor(new List<Id>{conta.Id});
        Test.stopTest();

        System.assert(!casos.isEmpty());
    }  
    
    @isTest
    static void obterCasosPorFaturaVindiTest() {
        String idFatura = '6465323';
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Id_externo__c = 'AS-0083';
        
        update assunto; 
		Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        caso.Assunto__c = assunto.Id;
        caso.Status = 'Novo';
        caso.Id_Fatura_Vindi__c = '6465323';
        update caso;

        Test.startTest();
        Case casos = new CaseRepository().obterCasoPor(idFatura);
        Test.stopTest();

        System.assertEquals('6465323', casos.Id_Fatura_Vindi__c);
    }  
    
    @isTest
    static void obterCasoDeInadimplenciaViaIdFatura() {
        Case caso = [SELECT ID,
                        Status,
                        Id_Fatura_Vindi__c,
                		OwnerId,
                        RecordTypeId
                        FROM Case LIMIT 1];
        caso.Id_Fatura_Vindi__c = '12345';
        caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        update caso;
        
        Test.startTest();
        Case caso2 = new CaseRepository().obterCasoDeInadimplenciaViaIdFatura('12345');
        Test.stopTest();
        
        System.assertEquals(caso2.Id_Fatura_Vindi__c, caso.Id_Fatura_Vindi__c);
    }

    @isTest
    static void obterCasoDeCobrancaManualViaIdFaturaTest() {
        Case caso = [SELECT ID,
                        Status,
                        Id_Fatura_Vindi__c,
                		OwnerId,
                        RecordTypeId
                        FROM Case LIMIT 1];
        caso.Id_Fatura_Vindi__c = '12345';
        caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        update caso;
        
        Test.startTest();
        Case caso2 = new CaseRepository().obterCasoDeCobrancaManualViaIdFatura('12345');
        Test.stopTest();
        
        System.assertEquals(caso2.Id_Fatura_Vindi__c, caso.Id_Fatura_Vindi__c);
    }

    @isTest
    static void obterCasoNaoFinalizadoCobrancaManualPor() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Id_externo__c = 'AS-0083';
        
        update assunto; 
		Case casoEncontrado = TestUtils.obterPrimeiroCasoEncontrado();
        casoEncontrado.Assunto__c = assunto.Id;
        casoEncontrado.Status = 'Novo';
        update casoEncontrado;        

        Test.startTest();
        Case caso = new CaseRepository().obterCasoNaoFinalizadoCobrancaManualPor(conta.Id);
        Test.stopTest();

        System.assertEquals(casoEncontrado.CaseNumber, caso.CaseNumber);
    }

    @isTest 
    static void obterCasosNaoFinalizadosCobrancaManualPor() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Set<Id> setAccountId = new Set<Id>();
        setAccountId.add(conta.Id);

        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Id_externo__c = 'AS-0083';
        
        update assunto; 
		Case casoEncontrado = TestUtils.obterPrimeiroCasoEncontrado();
        casoEncontrado.Assunto__c = assunto.Id;
        casoEncontrado.Status = 'Novo';
        update casoEncontrado;         

        Test.startTest();
        List<Case> casos = new CaseRepository().obterCasosNaoFinalizadosCobrancaManualPor(setAccountId);
        Test.stopTest();

        System.assert(!casos.isEmpty());
    }

    @isTest
    static void obterCasosNaoFinalizadosCobrancaManualMesmoProtocolo() {
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];
        assunto.Id_externo__c = 'AS-0083';

        update assunto; 
		Case casoEncontrado = TestUtils.obterPrimeiroCasoEncontrado();
        casoEncontrado.Assunto__c = assunto.Id;
        casoEncontrado.Status = 'Novo';
        update casoEncontrado;  
        
        Case novoCaso = casoEncontrado.clone(false, false, false, false);
        insert novoCaso;

        Test.startTest();
        List<Case> casosMesmoProtocolo = new CaseRepository().obterCasosNaoFinalizadosCobrancaManualMesmoProtocolo(casoEncontrado);
        Test.stopTest();

        System.assert(!casosMesmoProtocolo.isEmpty());
    }

    @isTest
    public static void deveObterCasoRelacionadoPelaAssinaturaGeradaTest() {
        Test.startTest();
        Case caso = new CaseRepository().obterCasoRelacionadoPelaAssinaturaGerada(null);
        Test.stopTest();

        System.assert(caso != null);
    }

    @isTest
    public static void obterCasoRelacionadoMigracaoNovosPlanosTest() {
        Test.startTest();
        Case caso = new CaseRepository().obterCasoRelacionadoMigracaoNovosPlanos(null);
        Test.stopTest();

        System.assert(caso == null);
    }

    @isTest
    public static void obterMotivoPerdaoNoShowPorResgateIdTest() {

        Account conta = [SELECT Id FROM Account LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];

        Administracao_de_Assuntos__c admAssunto = [SELECT Id, Id_externo__c FROM Administracao_de_Assuntos__c LIMIT 1];
        admAssunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.REVISAO_NO_SHOW;
        update admAssunto;

        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Resgate__c resgate = [SELECT Id FROM Resgate__c LIMIT 1];

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = admAssunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Origin = 'Email';
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        caso.MotivoPerdaoNoShow__c = CasePickListsValues.AUTORIZADO_GESTOR;
        caso.Resgate__c = resgate.Id;
        insert caso;

        

        Test.startTest();
            String motivo = new CaseRepository().obterMotivoPerdaoNoShowPorResgateId(resgate.Id);
        Test.stopTest();

        System.assert(motivo == CasePickListsValues.AUTORIZADO_GESTOR);
    }

    @isTest
    public static void obterCasosInativosParaFinalizacaoTest() {
        Test.startTest();
        List<Case> casos = new CaseRepository().obterCasosInativosParaFinalizacao(Date.today());
        Test.stopTest();

        System.assert(casos.isEmpty());
    }

    @isTest
    public static void obterDataDeEncerramentoDoCasoTest() {
        Test.startTest();
        DateTime dt = new CaseRepository().obterDataDeEncerramentoDoCaso('fake_id');
        Test.stopTest();

        System.assertEquals(null, dt);
    }

    @isTest
    public static void obterCasoDeCancelamentoDeReservaEmAbertoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        Case caso = new CaseRepository().obterCasoDeCancelamentoDeReservaEmAberto(conta.Id);
        Test.stopTest();

        System.assertEquals(null, caso);
    }
}
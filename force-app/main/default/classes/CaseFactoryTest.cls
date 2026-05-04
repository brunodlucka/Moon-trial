@IsTest
public class CaseFactoryTest {
    private static Protocolo__c criarProtocolo (Id idDaConta) {
        Protocolo__c protocolo = new Protocolo__c();

        protocolo.Origem__c = 'Telefonia';
        protocolo.Segmentacao_URA__c = 'Central de atendimento';

        protocolo.Conta__c = idDaConta;

        return protocolo;
    }

    private static Administracao_de_Assuntos__c criarAssunto (String nome) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();

        assunto.Segmentacao_URA__c = 'Ouvidoria';
        assunto.Status_inicial__c = 'Finalizado';

        assunto.Name = nome;

        return assunto;
    }
    
    @IsTest
    public static void deveObterCasoDeAtendimento () {
        String nomeDoAssunto = 'Renovação da assinatura';

        Account conta = TestUtils.criarConta(true);
        Protocolo__c protocolo = criarProtocolo(conta.Id);
        Administracao_de_Assuntos__c assunto = criarAssunto(nomeDoAssunto);

        CaseFactory fabrica = new CaseFactory();

        Case caso = fabrica.criarCasoDeAtendimento(conta.Id, protocolo.id, assunto.Id);

        System.assertEquals(caso.Priority, 'Baixa');
        System.assertEquals(caso.Status, 'Finalizado');
        System.assertEquals(caso.Categoria__c, 'Solicitação');
        System.assertEquals(caso.Tipo_de_atendimento__c, 'Receptivo');
        System.assertEquals(caso.Origin, 'URA');

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
    }

    @IsTest
    public static void deveObterCasoDeAlteracaoHospede () {
        String nomeDoAssunto = 'Alteracao de Hospedes';

        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        Administracao_de_Assuntos__c assunto = criarAssunto(nomeDoAssunto);

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Case casoMarcacao = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(false, conta, casoMarcacao, admHotelariaHotel);

        CaseFactory fabrica = new CaseFactory();

        Case caso = fabrica.criarCasoDeAlteracaoHospede (
            conta.Id, 
            protocolo.id, 
            assunto.Id, 
            CasoTipoDeRegistro.GERAL, 
            contato.Id,
            reserva.Id
        );
        System.assertEquals(caso.Status, 'Finalizado');

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
        System.assertEquals(caso.Resgate__c, reserva.Id);
    }
<<<<<<< HEAD
    @isTest
    public static void deveObterCasoPortalFinanceiro() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Protocolo__c protocolo = criarProtocolo(conta.Id);
        Administracao_de_Assuntos__c assunto = criarAssunto('Teste Financeiro');
        insert protocolo;
        insert assunto;

        CaseFactory fabrica = new CaseFactory();

        Test.startTest();
        Case caso = fabrica.criarCasoPortalFinanceiro(conta.Id, contato.Id, protocolo.Id, assunto.Id, 'Financeiro', CasoTipoDeRegistro.GERAL);
        Test.stopTest();

        System.assertEquals(conta.Id, caso.AccountId);
        System.assertEquals(contato.Id, caso.ContactId);
        System.assertEquals(protocolo.Id, caso.Protocolo__c);
        System.assertEquals(assunto.Id, caso.Assunto__c);
        System.assertEquals('Financeiro', caso.Tema__c);
        System.assertEquals(CasoTipoDeRegistro.GERAL, caso.RecordTypeId);
=======

    @IsTest
    public static void deveObterCasoPortalFinanceiro() {
        String nomeDoAssunto = 'Financeiro';
        String tema = 'Boleto';

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Protocolo__c protocolo = criarProtocolo(conta.Id);
        Administracao_de_Assuntos__c assunto = criarAssunto(nomeDoAssunto);
        
        CaseFactory fabrica = new CaseFactory();

        Case caso = fabrica.criarCasoPortalFinanceiro(
            conta.Id, 
            contato.Id, 
            protocolo.Id, 
            assunto.Id, 
            tema, 
            CasoTipoDeRegistro.GERAL
        );

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.ContactId, contato.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
        System.assertEquals(caso.Tema__c, tema);
        System.assertEquals(caso.RecordTypeId, CasoTipoDeRegistro.GERAL);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}
@IsTest
public class CaseFactoryTest {
    private static Account criarConta () {
        Account conta = new Account();
        
        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';
        
        return conta;
    }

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

        Account conta = criarConta();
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

        Account conta = criarConta();
        Contact con = new Contact(
        FirstName='Joe',
        LastName='Smith',
        Phone='11123456789',
        MobilePhone = '11999887766',
        AccountId=conta.Id);
        insert con;

        Protocolo__c protocolo = criarProtocolo(conta.Id);
        Administracao_de_Assuntos__c assunto = criarAssunto(nomeDoAssunto);

        CaseFactory fabrica = new CaseFactory();

        Case caso = fabrica.criarCasoDeAlteracaoHospede(conta.Id, protocolo.id, assunto.Id, CasoTipoDeRegistro.GERAL, con.Id);
        System.assertEquals(caso.Status, 'Finalizado');

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
    }
}
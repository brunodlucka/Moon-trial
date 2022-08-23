@isTest
public class ConsultaCasosBotUseCaseTest {

    @TestSetup
    static void criarDadosTesteConsulta(){
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'QtdDiasParaBuscarCasosFinalizados';
        empresa.Valor__c = '15';
        insert empresa; 

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto1 = TestUtils.criarAssunto(false, direito);
        assunto1.Envio_de_email__c = true;
        assunto1.Nivel_de_atendimento__c = CasePickListsValues.SEGUNDO_NIVEL;
        assunto1.Id_externo__c = 'AS-90000';
        insert assunto1;

        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto1);
        caso1.Data_destino__c = Date.today().addDays(10);

        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto1);
        caso2.Status = CasePickListsValues.FINALIZADO;

        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto1);

        List<Case> casos = new List<Case>{caso1, caso2, caso3};
        insert casos;
    }

    @isTest
    public static void consultarDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        List<Case> casos = [SELECT Id, CaseNumber, Protocolo__r.Name, Categoria__c, Status, Assunto__r.Name, CreatedDate, Data_destino__c, Nivel_de_atendimento__c, isClosed, ClosedDate FROM Case];
        System.debug('casos: ' + casos);
        System.debug('nome protocolo 1: ' + casos[0].Protocolo__r.Name);
        System.debug('nome protocolo 2: ' + casos[1].Protocolo__r.Name);

        Case casoAFinalizar = casos[1];
        casoAFinalizar.Status = 'Finalizado';
        update casoAFinalizar;

        System.debug('status do casoAFinalizar: ' + casoAFinalizar.Status);

        ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasosDTO = new ConsultaCasosBotUseCase().consultarDa(conta);
        System.debug('detalhesCasosDTO: ' + detalhesCasosDTO);

        casoAFinalizar = [SELECT Id, CaseNumber, Protocolo__r.Name, Categoria__c, Status, Assunto__r.Name, CreatedDate, Data_destino__c, Nivel_de_atendimento__c, isClosed, ClosedDate FROM Case WHERE Status = 'Finalizado'];

        System.assertEquals(3, detalhesCasosDTO.casosDTO.size(), 'Deveria retornar 3 casos');

        System.assertEquals(casos[0].Id, detalhesCasosDTO.casosDTO[0].id);
        System.assertEquals(casos[0].CaseNumber, detalhesCasosDTO.casosDTO[0].nome);
        System.assertEquals(casos[0].Protocolo__r.Name, detalhesCasosDTO.casosDTO[0].protocolo);
        System.assertEquals(casos[0].Categoria__c, detalhesCasosDTO.casosDTO[0].categoria);
        System.assertEquals(casos[0].Status, detalhesCasosDTO.casosDTO[0].status);
        System.assertEquals(casos[0].Assunto__r.Name, detalhesCasosDTO.casosDTO[0].assunto);
        System.assertEquals(casos[0].CreatedDate.format().substringBefore(' '), detalhesCasosDTO.casosDTO[0].dataCriacao);
        System.assertEquals(casos[0].Data_destino__c.format().substringBefore(' '), detalhesCasosDTO.casosDTO[0].dataFechamento);
      
        System.assertEquals(casoAFinalizar.Id, detalhesCasosDTO.casosDTO[1].id);
        System.assertEquals(casoAFinalizar.CaseNumber,detalhesCasosDTO.casosDTO[1].nome);
        System.assertEquals(casoAFinalizar.Protocolo__r.Name, detalhesCasosDTO.casosDTO[1].protocolo);
        System.assertEquals(casoAFinalizar.Categoria__c, detalhesCasosDTO.casosDTO[1].categoria);
        System.assertEquals(casoAFinalizar.Status, detalhesCasosDTO.casosDTO[1].status);
        System.assertEquals(casoAFinalizar.Assunto__r.Name, detalhesCasosDTO.casosDTO[1].assunto);
        System.assertEquals(casoAFinalizar.CreatedDate.format().substringBefore(' '), detalhesCasosDTO.casosDTO[1].dataCriacao);
        System.assertEquals(casoAFinalizar.ClosedDate.format().substringBefore(' '), detalhesCasosDTO.casosDTO[1].dataFechamento);

        System.assertEquals('', detalhesCasosDTO.casosDTO[2].dataFechamento);
    }
    
    @isTest
    public static void consultarDaContaUmCasoQueNaoDeveSerEncontradoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Envio_de_email__c, Nivel_de_atendimento__c, Direito__c FROM Administracao_de_Assuntos__c];
        assunto.Envio_de_email__c = false;
        update assunto;
    
        Case casoQueNaoDeveSerEncontrado = TestUtils.criarCaso(false, conta, contato, assunto);

        ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasosDTO = new ConsultaCasosBotUseCase().consultarDa(conta);
    
        System.assertEquals(true, detalhesCasosDTO.casosDTO.isEmpty(), 'A lista de casosDTO deveria estar vazia');
    }

}
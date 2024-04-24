@isTest
public class ConsultaCasosBotControllerTest {

    @TestSetup
    static void makeData() {
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'QtdDiasParaBuscarCasosFinalizados';
        empresa.Valor__c = '15';
        insert empresa; 

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Envio_de_email__c = true;
        assunto.Nivel_de_atendimento__c = CasePickListsValues.SEGUNDO_NIVEL;
        assunto.Id_externo__c = 'AS-9000';
        insert assunto;

        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Data_destino__c = Date.today().addDays(10);

        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.Status = CasePickListsValues.FINALIZADO;

        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);

        List<Case> casos = new List<Case>{caso1, caso2, caso3};
        insert casos;   
    }

    @isTest
    public static void consultarDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada(); 
        List<Case> casos = [SELECT Id, CaseNumber, Protocolo__r.Name, Categoria__c, Status, Assunto__r.Name, CreatedDate, Data_destino__c, Nivel_de_atendimento__c, isClosed, ClosedDate FROM Case];
        
        Case casoAFinalizar = casos[1];
        casoAFinalizar.Status = 'Finalizado';
        update casoAFinalizar;

        ConsultaCasosBotController.BotInputs input = new ConsultaCasosBotController.BotInputs();
        input.idConta = conta.Id;

        List<ConsultaCasosBotController.BotInputs> inputs = new List<ConsultaCasosBotController.BotInputs> { input };

        List<ConsultaCasosBotController.BotOutputs> outputs =  ConsultaCasosBotController.iniciar(inputs);

        // ConsultaCasosBotController.BotOutputs output = outputs[0]; //extraindo elemento da lista de outputs

        casoAFinalizar = [SELECT Id, CaseNumber, Protocolo__r.Name, Categoria__c, Status, Assunto__r.Name, CreatedDate, Data_destino__c, Nivel_de_atendimento__c, isClosed, ClosedDate FROM Case WHERE Status = 'Finalizado'];

        System.assertEquals(3, outputs[0].casosDTO.size(), 'Deveria ter 3 oportunidades');

        // System.assertEquals(casos[0].Id, output.casosDTO[0].id); //fazendo o assert do elemento já extraído da lista

        System.assertEquals(casos[0].Id, outputs[0].casosDTO[0].id);
        System.assertEquals(casos[0].CaseNumber, outputs[0].casosDTO[0].nome);
        System.assertEquals(casos[0].Protocolo__r.Name, outputs[0].casosDTO[0].protocolo);
        System.assertEquals(casos[0].Categoria__c, outputs[0].casosDTO[0].categoria);
        System.assertEquals(casos[0].Status, outputs[0].casosDTO[0].status);
        System.assertEquals(casos[0].Assunto__r.Name, outputs[0].casosDTO[0].assunto);
        System.assertEquals(casos[0].CreatedDate.format().substringBefore(' '), outputs[0].casosDTO[0].dataCriacao);
        System.assertEquals(casos[0].Data_destino__c.format().substringBefore(' '), outputs[0].casosDTO[0].dataFechamento);
      
        System.assertEquals(casoAFinalizar.Id, outputs[0].casosDTO[1].id);
        System.assertEquals(casoAFinalizar.CaseNumber,outputs[0].casosDTO[1].nome);
        System.assertEquals(casoAFinalizar.Protocolo__r.Name, outputs[0].casosDTO[1].protocolo);
        System.assertEquals(casoAFinalizar.Categoria__c, outputs[0].casosDTO[1].categoria);
        System.assertEquals(casoAFinalizar.Status, outputs[0].casosDTO[1].status);
        System.assertEquals(casoAFinalizar.Assunto__r.Name, outputs[0].casosDTO[1].assunto);
        System.assertEquals(casoAFinalizar.CreatedDate.format().substringBefore(' '), outputs[0].casosDTO[1].dataCriacao);
        System.assertEquals(casoAFinalizar.ClosedDate.format().substringBefore(' '), outputs[0].casosDTO[1].dataFechamento);

        System.assertEquals('', outputs[0].casosDTO[2].dataFechamento);       
    }
  
    @isTest
    public static void cenarioExcecaoTest() {
        List<ConsultaCasosBotController.BotInputs> inputs = new List<ConsultaCasosBotController.BotInputs>();
        List<ConsultaCasosBotController.BotOutputs> outputs =  ConsultaCasosBotController.iniciar(inputs);
        System.assert(outputs.isEmpty());

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null);
    }
}
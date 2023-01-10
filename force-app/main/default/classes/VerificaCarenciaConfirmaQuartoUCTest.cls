@isTest
public  class VerificaCarenciaConfirmaQuartoUCTest {
    
    @testSetup 
    static void criarDados() 
    {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.INATIVO;
        insert contratoPai;        
    }

    static VerificaCarenciaConfirmaQuartoController.EntradaDTO configurarEntradaDTO()
    {
        VerificaCarenciaConfirmaQuartoController.CriancaDTO crianca = new VerificaCarenciaConfirmaQuartoController.CriancaDTO();
        crianca.idade = 3;

        VerificaCarenciaConfirmaQuartoController.HospedesDTO hospede = new VerificaCarenciaConfirmaQuartoController.HospedesDTO();
        hospede.adultos = 1;
        hospede.criancas = new List<VerificaCarenciaConfirmaQuartoController.CriancaDTO>{crianca};

        VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa = new VerificaCarenciaConfirmaQuartoController.TarifasDTO();
        tarifa.Adultos = 1;
        tarifa.Criancas = 1;

        VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quarto = new VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO();
        quarto.tarifas = new List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>{tarifa};

        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = new VerificaCarenciaConfirmaQuartoController.EntradaDTO();
        entrada.dataDeCheckIn = Date.today().addDays(10);
        entrada.hospedesDosQuartos = new List<VerificaCarenciaConfirmaQuartoController.HospedesDTO>{hospede};
        entrada.quantidadeDeQuartos = 1;
        entrada.quartosSelecionados = new List<VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO>{quarto};


        return entrada;
    }
    
    static void mockarVindi() 
    {
		Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);        
    }    

    @isTest
    static void consultarCarenciaDeContratoInativoDeveRetornarEmCarenciaTest() 
    {     
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.idDaConta = [SELECT Id FROM Account].Id; 

        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        
        System.assert(emCarencia, 'Deveria retornar True(Está em carência)');
           
    }
    
    @isTest
    static void contratoAtivoQueJaCumpriuCarenciaNaoDeveRetornarEmCarenciaTest() {
		Account conta = [SELECT Id FROM Account]; 
        Contrato_Pai__c contratoPai = [SELECT Id, Status__c, Em_Carencia_Contratual__c FROM Contrato_Pai__c];
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = false;
        update contratoPai;
        
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.idDaConta = conta.Id; 

        Test.startTest();
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        Test.stopTest();
        
        System.assert(!emCarencia, 'Deveria retornar False(Não está em carência)');
           
    }
    
    @isTest
    static void contratoAtivoComCarenciaCumpridaNaVindiNaoDeveRetornarEmCarenciaTest() {
		Account conta = [SELECT Id, Id_Assinatura_Vindi__c FROM Account]; 
        conta.Id_Assinatura_Vindi__c = '566857';
        update conta;
        
        Contrato_Pai__c contratoPai = [SELECT Id, Status__c, Em_Carencia_Contratual__c, Carencia__c FROM Contrato_Pai__c];
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = true;
        contratoPai.Carencia__c = ContratoPaiPickListsValues.UMA_PARCELA;
        update contratoPai;
       
        mockarVindi();

        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();
        entrada.idDaConta = conta.Id; 

        Test.startTest();
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        Test.stopTest();

        System.assert(!emCarencia, 'Deveria retornar False(Não está em carência)');           
    }
    
    @isTest
    static void contratoAtivoComCarenciaNaoCumpridaNaVindiECheckinMenorQueLiberacaoPrevisaoCarenciaDeveRetornarEmCarenciaTest() {
		Account conta = [SELECT Id, Id_Assinatura_Vindi__c FROM Account]; 
        conta.Id_Assinatura_Vindi__c = '566857';
        update conta;
        
        Contrato_Pai__c contratoPai = [SELECT Id, Status__c, Em_Carencia_Contratual__c, Carencia__c FROM Contrato_Pai__c];
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = true;
        contratoPai.Carencia__c = ContratoPaiPickListsValues.TRES_PARCELA;
        update contratoPai;        
        
        mockarVindi();

        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.idDaConta = conta.Id; 

        Test.startTest();
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        Test.stopTest();

        System.assert(emCarencia, 'Deveria retornar TRUE(Está em carência)');
    }

    @isTest
    static void qtdQuartoMenorQtdHospedes() 
    {     
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.quantidadeDeQuartos = 0;
        String msgErro;

        Test.startTest();
        try
        {
            Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        }catch(Exception ex)
        {
            msgErro = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(msgErro, Label.msgQuantidadeDeQuartosSelecionadosInferior, 'MsgErro: '+msgErro);
    }
    
    //@isTest
    static void qtdQuartoMaiorQtdHospedes() 
    {     
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.quantidadeDeQuartos = 3;
        String msgErro;

        Test.startTest();
        try
        {
            Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        }catch(Exception ex)
        {
            msgErro = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(msgErro, Label.msgQuantidadeDeQuartosSelecionadosSuperior, 'MsgErro: '+msgErro);
    }
    
    //@isTest
    static void qtdDeHospedesDiferenteDaPesquisa() 
    {     
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO(); 
        VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa = new VerificaCarenciaConfirmaQuartoController.TarifasDTO();
        tarifa.Adultos = 1;
        tarifa.Criancas = 0;

        VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quarto = new VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO();
        quarto.tarifas = new List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>{tarifa};
        entrada.quartosSelecionados = new List<VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO>{quarto};
        String msgErro;

        Test.startTest();
        try
        {
            Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(entrada);
        }catch(Exception ex)
        {
            msgErro = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(msgErro, Label.msgQuantidadeDeHospedesDiferenteDaPesquisada, 'MsgErro: '+msgErro);
    }
}
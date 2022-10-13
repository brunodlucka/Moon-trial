@isTest
public class VerificaCarenciaConfirmaQuartoCTest 
{
    @testSetup 
    static void criarDados() 
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        
        User usuarioPortal = TestUtils.criarUsuarioPortal(conta, contato, false);
        usuarioPortal.Username = 'testsf2vjkf2@invalidtest.com';
        insert usuarioPortal;
        
        System.runAs(usuarioPortal){
            Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
            contratoPai.Status__c = ContratoPaiPickListsValues.INATIVO;
            insert contratoPai;
        }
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
    
    @isTest
    static void passandoUsuarioComContratoInativoDaComunidadeParaControllerDeveRetornarTrue() {
        User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      

        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(entrada);
        Test.stopTest();
        
        System.assert(resultadoVerificacao.emCarencia, 'Deveria retornar True(Está em carência)');
	}
    
    @isTest
    static void passandoUsuarioComContratoInativoDaOrgParaControllerDeveRetornarTrue() {
        User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        Account acc = [SELECT id FROM Account WHERE id = :user.AccountId];
        Contact c = [SELECT id FROM Contact WHERE AccountId = :user.AccountId];
        
        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, admAssunto);
        
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = configurarEntradaDTO();      
        entrada.idDoCaso = [SELECT Id FROM Case].Id;
        
        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(entrada);
        Test.stopTest();
        
        System.assert(resultadoVerificacao.emCarencia, 'Deveria retornar True(Está em carência)');
	}
    
    @isTest
    static void passandoDataCheckinFormatoIncorretoNaControllerDeveRetornarErro() 
    {
        VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada = new VerificaCarenciaConfirmaQuartoController.EntradaDTO();
                
        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(entrada);
        Test.stopTest();
        
        System.debug(resultadoVerificacao);
        System.assertEquals('ERRO', resultadoVerificacao.Status, 'Deveria retornar um erro(sem dados na Vindi)');
	}
}
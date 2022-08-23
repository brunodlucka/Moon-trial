@isTest
public class OpportunityValidationTest {
 @testSetup static void criarDados(){
        Account conta = TestUtils.criarConta(true);
	 		
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        upsert checkBoxTrigger;
    }
    
    @isTest static void testeAnaliseParaValidacaoComCampoCarenciaNuloTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        insert op;
      
         try
           {
              op.StageName = 'Validação de Dados Bancários';
              update op;
            }
           catch(Exception e) 
           {    
                System.Assert(e.getMessage().contains('Para aprovar um registro é necessário que você preencha os seguintes campos: Parecer do Analista, Carência, Limite de Crédito e Data da Análise na Seção de Informações de Crédito de uma Oportunidade.'));
            }
    }
    
    @isTest static void testeAnaliseParaFechadoPerdidoComCamposRecusaEPendenciaNulosTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = null;
        op.Motivo_da_Pendencia__c = null;
        insert op;
      
         try
           {
              op.StageName = 'Fechado Perdido';
              update op;
            }
           catch(Exception e) 
           {    
                System.Assert(e.getMessage().contains('Para reprovar ou pendenciar uma oportunidade preencha o Motivo da Recusa ou Motivo da Pendência'));
            }
    }
    
    @isTest static void testeAnaliseParaFechadoPerdidoComCamposRecusaEPendenciaPeenchidosTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = 'Outros';
        insert op;
      
         try
           {
              op.StageName = 'Fechado Perdido';
              update op;
            }
           catch(Exception e) 
           {    
                System.Assert(e.getMessage().contains('Você deve preencher somente um dos campos: Motivo da Recusa para reprovar uma oportunidade ou Motivo da Pendência para pendenciar uma oportunidade'));
            }
    }
    
    @isTest static void testeAnaliseParaFechadoPerdidoComCamposRecusaPeenchidoEPendenciaNuloTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = null;
        op.Motivo_do_Insucesso__c = 'Achou caro';
        insert op;
     
        op.StageName = 'Fechado Perdido';
        update op;
        
        List<Opportunity> listaFechadoPerdido = [SELECT ID, StageName FROM Opportunity WHERE StageName = 'Fechado Perdido'];
        System.assertEquals(1, listaFechadoPerdido.size());
    }
    
    @isTest static void testeAnaliseParaFechadoPerdidoComCamposRecusaNuloEPendenciaPreenchidoTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = null;
        op.Motivo_da_Pendencia__c = 'Outros';
        op.Motivo_do_Insucesso__c = 'Achou caro';
        insert op;
           
        op.StageName = 'Fechado Perdido';
        update op;
        
        List<Opportunity> listaFechadoPerdido = [SELECT ID, StageName FROM Opportunity WHERE StageName = 'PENDENTE'];
        System.assertEquals(1, listaFechadoPerdido.size());
    }
    
    @isTest static void testeAnaliseParaPendenteComCamposRecusaEPendenciaPeenchidosTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = 'Outros';
        insert op;
      
         try
           {
			  op.Tipo_de_Pendencia__c = 'Validação de Dados Bancários';
              op.StageName = 'Pendente';
              update op;
            }
           catch(Exception e) 
           {    
                System.AssertEquals('Você deve preencher somente um dos campos: Motivo da Recusa para reprovar uma oportunidade ou Motivo da Pendencia para pendenciar uma oportunidade.',e.getMessage());
            }
    }
    
    @isTest static void testeAnaliseParaPendenteComCamposPendenciaPeenchidoERecusaNuloTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = null;
		op.Motivo_da_Pendencia__c = 'Outros';
        insert op;
    	
		op.Tipo_de_Pendencia__c = 'Validação de Dados Bancários';
        op.StageName = 'Pendente';
        update op;
        
        List<Opportunity> listaOportunidadePendente = [SELECT Id, StageName FROM Opportunity WHERE StageName = 'Pendente'];
        System.assertEquals(1, listaOportunidadePendente.size());
    }
    
    @isTest static void testeAnaliseParaFechadoGanhoComCampoCarenciaNuloTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = 'Outros';     
		op.Carencia__c = null;
        insert op;
      
         try
           {
			  op.Carencia__c = null;
              op.Bypass_Validacao__c = true;
              op.StageName = 'Fechado Ganho';
              update op;
            }
           catch(Exception e) 
           {	
              System.Assert(e.getMessage().contains('Para aprovar um registro é necessário que você preencha os seguintes campos: Parecer do Analista, Carência, Limite de Crédito e Data da Análise na Seção de Informações de Crédito de uma Oportunidade.'));
            }
    }
    
    @isTest static void testeAnaliseParaFechadoGanhoComCampoCarenciaNulo2Test(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = 'Outros';     
		op.Carencia__c = null;
        insert op;
      
         try
           {
        	  op.Ganhar_Opt_Cartao_Credito_via_Aprovacao__c = true;
			  op.Carencia__c = null;
              op.Bypass_Validacao__c = true;
              op.StageName = 'Fechado Ganho';
              update op;
            }
           catch(Exception e) 
           {
               System.Assert(e.getMessage().contains('Para aprovar um registro é necessário que você preencha os seguintes campos: Parecer do Analista, Carência, Limite de Crédito e Data da Análise na Seção de Informações de Crédito de uma Oportunidade.'));
            }
    }
    
    @isTest static void testeAnaliseParaFechadoGanhoCreditoTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        op.StageName = 'Análise de Crédito';
        op.Parecer_do_Analista__c = 'Aprovado';
        op.Limite_de_Credito__c = 100;
        op.Data_da_Analise__c = System.today();
        op.Bypass_Validacao__c = true;
        op.Motivo_da_Recusa__c = 'Divergência Cadastral';
        op.Motivo_da_Pendencia__c = 'Outros';     
		op.Carencia__c = '1 parcela';
        op.Ganhar_Opt_Cartao_Credito_via_Aprovacao__c = true;
        insert op;
      
       Test.startTest();
              op.Bypass_Validacao__c = true;
              op.StageName = 'Fechado Ganho';
              update op;
       Test.stopTest();
         
       List<Opportunity> listaOpt = [SELECT Id, Ganhar_Opt_Cartao_Credito_via_Aprovacao__c FROM Opportunity ];
       System.assertEquals(1, listaOpt.size());
    }
}
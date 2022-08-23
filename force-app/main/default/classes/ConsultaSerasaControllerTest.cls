@isTest
public class ConsultaSerasaControllerTest {

    @testSetup
    public static void obterInformacoesSerasa() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaSerasa';
        request.Endpoint__c = 'https://mqlinuxext.serasa.com.br/Homologa/consultahttps?p=30561992MON@2297';
        request.Content_Type__c = 'text/plain';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        insert request;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);
    }
    
    @IsTest
    public static void excecaoConsutaSerasaTest() {
        String cotacaoIdInexistente = 'a0z050000001ZKQAA2';
        ConsultaSerasaUseCase.DadosSerasaDTO dadosDTO = ConsultaSerasaController.obterInformacoesDoSerasa(cotacaoIdInexistente);

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

    @isTest static void consultarProtestoPefinAcaoJudicialTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaProtestoPefinAcaoJudicialResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '10154';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('GKDNIRC OHSKDH BKNRLH CC JKLEN                              ', dadosSerasa.nomeMae);
        System.assertEquals('NYWTMXO PKNKTH RIE JHUJIG                                             ', dadosSerasa.nome);
        System.assertEquals('CAPAO RICO                    ', dadosSerasa.protestoOrigem);
        System.assertEquals('FWJQYKA         ', dadosSerasa.pefinOrigem);
        System.assertEquals('CAPAO RICO                    ', dadosSerasa.acaoJudidialOrigem);        
    }
    
        @isTest static void consultarCpfNadaConstaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaCpfNadaConsta');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '54821008041';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('Sem Ocorrências', dadosSerasa.acaoJudidialQuant);
        System.assertEquals('NADA CONSTA PARA O CPF CONSULTADO', dadosSerasa.nome);
        System.assertEquals('99', dadosSerasa.subTipo);
    }
    
    @isTest static void consultarRefinTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaRefin');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '173029';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('ZJZQ            ', dadosSerasa.refinOrigem);
        System.assertEquals('20190910', dadosSerasa.refinInicial);
        System.assertEquals('CLIENTE TESTE AABHD                                                   ', dadosSerasa.nome);
    }
    
    @isTest static void consultarChequeTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaCheque');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '75795';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('MARIA DAS DORES                                             ', dadosSerasa.nomeMae);
        System.assertEquals('CLIENTE TESTE AAAHFG                                                  ', dadosSerasa.nome);
        System.assertEquals('ITAU            ', dadosSerasa.chequeSFundoOrigem);
    }
    
    @isTest static void consultarNadaConstaParaCpfConsultadoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaNadaConstaParaCpf');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '187275653';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('20061941', dadosSerasa.dataNasc);
        System.assertEquals('QFPEFZRFR QSFWFSQ JFKRBFJPPPJK ZCWQWFSFWP                             ', dadosSerasa.nome);
        System.assertEquals('Sem Ocorrências', dadosSerasa.falenciaQuant);
        System.assertEquals('Sem Ocorrências', dadosSerasa.protestoQuant);

    }
    
        @isTest static void consultarParticipacaoFalenciaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaParticipacaoFalencia');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '103160';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals('TEREZINHA DE JESUS OLIVEIRA DIAS                            ', dadosSerasa.nomeMae);
        System.assertEquals('ANA PAULA OLIVEIRA DIAS                                               ', dadosSerasa.nome);
        System.assertEquals('GOIANIA         ', dadosSerasa.falenciaOrigem);   
    }
    
        @isTest static void consultarFaseDiferenteDeAnaliseDeCreditoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('SerasaProtestoPefinAcaoJudicialResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Bypass_Validacao__c = true;
        opp.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opp.Data_da_Analise__c = null;
        opp.CPF__c = '10154';
        update opp;
        Test.startTest();
        ConsultaSerasaUseCase.DadosSerasaDTO dadosSerasa = ConsultaSerasaController.obterInformacoesDoSerasa(opp.Id);
        Test.stopTest();
        System.assertEquals(null, dadosSerasa.nomeMae);
        System.assertEquals(null, dadosSerasa.nome);
        
    }
}
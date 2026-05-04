@isTest
public class CartaExpiradaIntegracaoSAPUseCaseTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Valor_inicial__c = 100;
        carta.Data_de_emissao__c = Date.today().addMonths(-3).addDays(-1);
        insert carta;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarPedidoVendaSAP';
        request.Endpoint__c = '/Orders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;

        TriggerFlow__c resgateTrigger = new TriggerFlow__c();
        resgateTrigger.Resgate_Trigger__c = true;
        insert resgateTrigger;
    }

    @isTest 
    public static void executarTeste(){

        Carta_de_Credito__c carta = [SELECT Id, Conta__c FROM Carta_de_Credito__c LIMIT 1];

        Resgate__c resgate = new Resgate__c();
        resgate.ValorTotalDeCreditoExpirado__c = 100;
        resgate.CartaDeCredito__c              = carta.Id;
        resgate.RecordTypeId                   = ResgateTipoDeRegistro.REGISTROS_EXPIRADOS;
        resgate.Status__c                      = ResgatePickListsValues.CONCLUIDO;
        resgate.Conta__c                       = carta.Conta__c;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockPV = new StaticResourceCalloutMock();
        mockPV.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockPV);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        Test.startTest();

            insert resgate;

        Test.stopTest();

        Carta_de_Credito__c cartaAposTeste = [SELECT Id, DocEntryPV__c FROM Carta_de_Credito__c LIMIT 1];

        System.assertEquals(true, cartaAposTeste.DocEntryPV__c != null);
    }

    @isTest
    public static void deveCriarPedidoComControlAccount(){

        Carta_de_Credito__c carta = [SELECT Id, Conta__c FROM Carta_de_Credito__c LIMIT 1];

        Resgate__c resgate = new Resgate__c();
        resgate.ValorTotalDeCreditoExpirado__c = 100;
        resgate.CartaDeCredito__c              = carta.Id;
        resgate.RecordTypeId                   = ResgateTipoDeRegistro.REGISTROS_EXPIRADOS;
        resgate.Status__c                      = ResgatePickListsValues.CONCLUIDO;
        resgate.Conta__c                       = carta.Conta__c;
        insert resgate;

        resgate = [
            SELECT Id, Name, ValorTotalDeCreditoExpirado__c, CartaDeCredito__c,
                   CartaDeCredito__r.Name, CartaDeCredito__r.Data_de_validade__c,
                   Conta__r.Id_SAP__c
            FROM Resgate__c
            WHERE Id = :resgate.Id
            LIMIT 1
        ];

        CartaExpiradaIntegracaoSAPUseCase useCase = new CartaExpiradaIntegracaoSAPUseCase(new List<Id>{ resgate.Id });

        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        Test.startTest();
            PedidoSAPCallout.Pedido pedido = useCase.montarPedidoVendaSAP(resgate);
        Test.stopTest();

        System.assertEquals(
            codeSAP.CartaControlAccount__c,
            pedido.ControlAccount,
            'O ControlAccount do pedido deve ser preenchido com o valor de ParametrosSAP__mdt Code.CartaControlAccount__c'
        );
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

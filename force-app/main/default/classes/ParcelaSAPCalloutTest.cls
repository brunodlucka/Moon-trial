@isTest 
public class ParcelaSAPCalloutTest {

    @TestSetup 
    static void setup(){
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();

        request = new Request_Parameters__c();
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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }


    @isTest
    static void criarParcelaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        ParcelaSAPCallout parcelaSAPCallout  = new ParcelaSAPCallout(log, token);

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
      	parcela.CardCode = 'SFdev-000732';
        parcela.BPL_IDAssignedToInvoice = '1';
        parcela.DocType = 'I';
        parcela.DocDueDate = '2023-04-02';
        parcela.DocDate = '2022-05-13';
        parcela.NumAtCard = 'SUB-';
        parcela.SequenceCode = '-2';
        parcela.ControlAccount = '112010011';
        parcela.SequenceSerial = '655103';

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = '000000';
        item.Quantity = 1;
        item.UnitPrice = 4150.44;
        item.Usage = '22';
        item.AgreementNo = '621703';
        item.AgreementRowNumber = '1';
        item.U_Category = '17';
        item.U_TypeId = '1';
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        Test.startTest();
        ParcelaSAPCallout.Parcela parcelaCriada = parcelaSAPCallout.criarParcela(parcela);
        Test.stopTest();
        System.debug('parcelaCriada: ' + parcelaCriada);

        System.assertEquals('5015660', parcelaCriada.DocEntry);
        System.assertEquals('4319244', parcelaCriada.DocNum);
        System.assertEquals('7245385', parcelaCriada.TransNum);
        System.assertEquals(true, parcelaCriada.criada());
    }
}
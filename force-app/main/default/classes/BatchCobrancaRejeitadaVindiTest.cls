@isTest
public class BatchCobrancaRejeitadaVindiTest {
    
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
    }

    @isTest 
    public static void startTest(){
        Test.startTest();
            BatchCobrancaRejeitadaVindi batchCobrancaRejeitada = new BatchCobrancaRejeitadaVindi();
            Database.executeBatch(batchCobrancaRejeitada);
        Test.stopTest();
    }

    @isTest
    public static List<CobrancaRejeitadaVindi__b> obterCobrancaRejeitadaVindiTeste(){

        List<CobrancaRejeitadaVindi__b> cobrancaRejeitadaVindiLista = new List<CobrancaRejeitadaVindi__b>();

        CobrancaRejeitadaVindi__b cobrancaRejeitadaVindi = new CobrancaRejeitadaVindi__b();
        cobrancaRejeitadaVindi.DataParaCriacaoDoCaso__c = System.today();
        cobrancaRejeitadaVindi.VencimentoDaFatura__c    = System.today();
        cobrancaRejeitadaVindi.MensagemDoGateway__c     = 'Saldo insuficiente!';
        cobrancaRejeitadaVindi.FormaDePagamento__c      = 'Cartão de Crédito';
        cobrancaRejeitadaVindi.DataDaCobranca__c        = System.today();
        cobrancaRejeitadaVindi.IdVindiFatura__c         = '123456';
        cobrancaRejeitadaVindi.ValorDaFatura__c         = 260.2;
        cobrancaRejeitadaVindi.Conta__c                 = [SELECT Id FROM Account LIMIT 1].Id;
        
        cobrancaRejeitadaVindiLista.add(cobrancaRejeitadaVindi);
        return cobrancaRejeitadaVindiLista;
        
    } 
}
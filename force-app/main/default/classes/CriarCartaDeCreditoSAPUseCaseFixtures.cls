@IsTest
public class CriarCartaDeCreditoSAPUseCaseFixtures {
    public static Account criarConta () {
        return TestUtils.criarConta(false);
    }

    public static Case criarCaso (Id idDaConta, Id idDaAssinatura) {
        Case caso = new Case();
    
        caso.AccountId = idDaConta;
        caso.Assinatura__c = idDaAssinatura;
        caso.Assinatura_Gerada__c = idDaAssinatura;

        return caso;
    }
    
    public static SBQQ__Subscription__c criarAssinatura (Id idDaLinhaDeCotacao) {
        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();

        assinatura.Status__c = 'Ativo';
        assinatura.UnitPrice_SAP__c = 200;

        assinatura.SBQQ__Quantity__c = 1;
        assinatura.SBQQ__QuoteLine__c = idDaLinhaDeCotacao;
        assinatura.SBQQ__OriginalQuoteLine__c = idDaLinhaDeCotacao;

        return assinatura;
    }

    public static Product2 criarProduto () {
        Product2 produto = new Product2();

        produto.Name = 'Produto 1';

        return produto;
    }

    public static PricebookEntry criarEntradaDaTabelaDePreco (Id idDoProduto, Id idDaTabelaDePreco) {
        PricebookEntry entradaDaTabelaDePreco = new PricebookEntry();

        entradaDaTabelaDePreco.UnitPrice = 30;

        entradaDaTabelaDePreco.Product2Id = idDoProduto;
        entradaDaTabelaDePreco.Pricebook2Id = idDaTabelaDePreco;

        return entradaDaTabelaDePreco;
    }

    public static SBQQ__QuoteLine__c criarLinhaDeCotacao (Id idDaCotacao, Id idDoProduto, Id idDaEntradaDaTabelaDePreco) {
        SBQQ__QuoteLine__c linhaDeCotacao = new SBQQ__QuoteLine__c();

        linhaDeCotacao.SBQQ__Quantity__c = 1;

        linhaDeCotacao.DocEntry__c = '4637';
        linhaDeCotacao.TransNum__c = '8164';

        linhaDeCotacao.SBQQ__Quote__c = idDaCotacao;
        linhaDeCotacao.SBQQ__Product__c = idDoProduto;
        linhaDeCotacao.SBQQ__PricebookEntryId__c = idDaEntradaDaTabelaDePreco;

        return linhaDeCotacao;
    }

    public static SBQQ__Quote__c criarCotacao () {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();

        return cotacao;
    }

    public static Carta_de_Credito__c criarCartaDeCredito (String origem, Id idDoCaso, Id idDaConta, Id idDaAssinatura) {
        Carta_de_Credito__c cartaDeCredito = new Carta_de_Credito__c();

        cartaDeCredito.Valor_Inicial__c = 500;
        cartaDeCredito.Valor_Pago__c = 1000;
        cartaDeCredito.Data_de_emissao__c = Date.newInstance(2022, 01, 01);

        cartaDeCredito.Origem__c = origem;
        cartaDeCredito.DocEntry_para_diarias_utilzadas__c = '43637';
        cartaDeCredito.TransNum_para_diarias_utilzadas__c = '435637';
        cartaDeCredito.DocEntry_para_multa__c = '43640';
        cartaDeCredito.TransNum_para_multa__c = '435650';
        cartaDeCredito.Valor_diarias_utilizadas__c = 800;
        cartaDeCredito.Valor_total_multas__c = 500;
		
        cartaDeCredito.AssinaturaCancelada__c = idDaAssinatura;
        cartaDeCredito.Caso__c = idDoCaso;
        cartaDeCredito.Conta__c = idDaConta;
        cartaDeCredito.ReconcileAmount_SAP__c = 500;

        return cartaDeCredito;
    }

    public class CorpoDaRespostaCriarCartaDeCreditoStub implements CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface {
        public Integer obterDocEntry () {
            return 645193;
        }

        public Integer obterDocNum () {
            return 218054;
        }

        public Integer obterTransNum () {
            return 4860660;
        }
    }

    public class CriarCartaDeCreditoSAPCalloutStub implements CriarCartaDeCreditoSAPCallout.CalloutInterface {
        public CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface criar (CriarCartaDeCreditoSAPCallout.ComandoInterface comando) {
            return new CorpoDaRespostaCriarCartaDeCreditoStub();
        }
        public CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface criar (CriarCartaDeCreditoSAPCallout.ComandoInterface comando, Integer usage) {
            return new CorpoDaRespostaCriarCartaDeCreditoStub();
        }
    }

    public class ReconciliacaoSAPCallotStub implements ReconciliacaoSAPCallOut.CalloutInterface {
        public void criar (ReconciliacaoSAPCallOut.ComandoInterface comando) {}
        public Boolean criarComRetorno (ReconciliacaoSAPCallOut.ComandoInterface comando) { return false; }
    }
}
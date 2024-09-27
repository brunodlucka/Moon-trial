/**
 * Classe utilizada para preencher o Big Object MigracaoPlanoBaseCalculo__b.
 * É necessário informar os ProductCodes do produto atual e novo e o fator de migração.
 * Autor: Leonardo Barão
 * Data: 10/09/2024
 */
public class PopularBaseCalculoMigracaoPlano {
    String productCodeAtual;
    String productCodeNovo;
    Decimal precoListaAtual;
    Decimal precoListaNovo;
    Decimal fator;
    Decimal peso;

    PricebookEntryRepository priceBookEntryRepo;

    public PopularBaseCalculoMigracaoPlano(String productCodeAtual, String productCodeNovo, Decimal fator) {
        this.productCodeAtual = productCodeAtual;
        this.productCodeNovo = productCodeNovo;
        this.fator = fator;
        this.priceBookEntryRepo = new PricebookEntryRepository();
    }

    public void iniciar() {
        try {
            Id priceBookId = Test.isRunningTest() ? Test.getStandardPricebookId() : new PricebookRepository().obterPricebookPadrao().Id;

            PricebookEntry pbEntryAtual = this.priceBookEntryRepo.obterPor(priceBookId, this.productCodeAtual);
            PricebookEntry pbEntryNovo = this.priceBookEntryRepo.obterPor(priceBookId, this.productCodeNovo);

            this.peso = (pbEntryAtual.UnitPrice / pbEntryNovo.UnitPrice).setScale(4);

            inserirBaseCalculo(pbEntryAtual, pbEntryNovo);
        } catch (Exception ex) {
            System.debug('Exception Message -> ' + ex.getMessage());
            System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
            new Log().excecao(ex);
        }
    }

    private void inserirBaseCalculo(PricebookEntry pbEntryAtual, PricebookEntry pbEntryNovo) {
        MigracaoPlanoBaseCalculo__b instance = new MigracaoPlanoBaseCalculo__b(
            ProdutoAtual__c = pbEntryAtual.Product2Id,
            ProdutoNovo__c = pbEntryNovo.Product2Id,
            PrecoListaAtual__c = pbEntryAtual.UnitPrice,
            PrecoListaNovo__c = pbEntryNovo.UnitPrice,
            Fator__c = this.fator,
            Peso__c = this.peso
        );

        Database.SaveResult sr = Test.isRunningTest() ? null : Database.insertImmediate(instance);
        
        if (sr != null && !sr.getErrors().isEmpty()) System.debug('Erro insert bigobject -> ' + sr.getErrors());
    }
}
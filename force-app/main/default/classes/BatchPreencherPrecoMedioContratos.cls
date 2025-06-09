// Batch criada para ser utilizada no contexto da Migração ReSAP e termos o valor de preco medio dos contratos, assim como a quantidade.
// A lógica segue como é feito na criação dos contratos, porém agora armazenando esses valores.

global class BatchPreencherPrecoMedioContratos implements Database.Batchable<SObject>{

    String query;

    public BatchPreencherPrecoMedioContratos(String query) {
        this.query = query;
    }

    public BatchPreencherPrecoMedioContratos(){}

    global Database.QueryLocator start(Database.BatchableContext bc) {

        if (query == null) {
            return Database.getQueryLocator('SELECT Conta__c, Assinatura__r.SBQQ__Contract__c, Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c from Item_de_manutencao__c where RecordType.Name = \'Migração item de produto Vindi\' and ValorEmAberto__c > 0');            
        }
        
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> scope){

        QuoteRepository quoteRepo = new QuoteRepository();
        AccountRepository accountRepo = new AccountRepository();
        QuoteLineRepository linhaRepo = new QuoteLineRepository();
        Log log = new Log();

        try{

            List<Contract> contratosParaAtualizar = new List<Contract>();

            for (Item_de_manutencao__c item : scope) {

                Integer qtdItemReserva = 0;
                Decimal valorItemReserva = 0;
                Decimal valorItemReservaSemDesconto = 0;

                Account conta = accountRepo.obterPorId(item.Conta__c);

                if (conta?.Id_Assinatura_Vindi__c != null) {
                    SBQQ__Quote__c cotacao = quoteRepo.obterPorId(item.Assinatura__r.SBQQ__Contract__r.SBQQ__Quote__c);
                    List<SBQQ__QuoteLine__c> linhasCotacao = linhaRepo.obterPorCotacao(new List<String> { cotacao.Id });

                    for (SBQQ__QuoteLine__c linha : linhasCotacao) {

                        if (linha.SBQQ__Product__r.Name == 'Taxa de Adesăo') {
                            continue;
                        }

                        qtdItemReserva += linha.SBQQ__Quantity__c.intValue();
                        valorItemReserva += linha.SBQQ__NetTotal__c;
                        valorItemReservaSemDesconto += linha.SBQQ__ListTotal__c;
                    }

                    Decimal unitPrice = (valorItemReserva / qtdItemReserva);
                    Decimal unitPriceSemDesc = (valorItemReservaSemDesconto / qtdItemReserva);

                    Contract contratoParaAtualizar = new Contract();
                    contratoParaAtualizar.Id = item.Assinatura__r.SBQQ__Contract__c;
                    contratoParaAtualizar.UnitPriceMigracao__c = unitPrice;
                    contratoParaAtualizar.UnitPriceSemDescontoMigracao__c = unitPriceSemDesc;
                    contratoParaAtualizar.QuantidadeMigracao__c = qtdItemReserva;

                    contratosParaAtualizar.add(contratoParaAtualizar);
                }

            }

            if(contratosParaAtualizar.size() > 0) update contratosParaAtualizar;

            } catch(Exception ex) {
                log.excecaoSemSalvar(ex);
            } finally {
                log.salvar();
            }

    }

    public void finish(Database.BatchableContext bc){

    }

}
public class IntegrarIMTaxaMultaNoSAP {
    Log log;
    TokenSAP token;

    List<Item_de_manutencao__c> itens;

    public IntegrarIMTaxaMultaNoSAP(List<Item_de_manutencao__c> itens) {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        
        this.itens = itens;
    }

    public void executar() {
        List<Log__c> logsGerados = new List<Log__c>();

        for (Item_de_manutencao__c item : itens) {
            this.log.logs.clear();

            if (itemDeMultaNaoCompensatoria(item)) callMultaUseCase(item);
            else callTaxaUseCase(item);

            this.log.setContaId(item.Conta__c);
            logsGerados.addAll(this.log.logs);
        }

        insert logsGerados;
        update itens;
    }

    private void callMultaUseCase(Item_de_manutencao__c item) {
        GerarParcelaMultaSAPUseCase.ParametrosEntrada params = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        params.log = this.log;
        params.token = this.token;
        params.assinatura = item.Assinatura__r;
        params.itemMulta = item;
        GerarParcelaMultaSAPUseCase useCase = new GerarParcelaMultaSAPUseCase(params);

        if (item.DataCriacaoVindi__c != null)
            useCase.setDataCriacaoParcela(item.DataCriacaoVindi__c);
            
        useCase.iniciar();
    }

    private void callTaxaUseCase(Item_de_manutencao__c item) {
        GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada params = new GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada();
        params.log = this.log;
        params.assinatura = item.Assinatura__r;
        params.itemDeManutencao = item;
        GerarParcelaTaxaProrrogacaoSAPUseCase useCase = new GerarParcelaTaxaProrrogacaoSAPUseCase(params);

        if (item.DataCriacaoVindi__c != null) {
            useCase.setDataCriacaoParcela(item.DataCriacaoVindi__c);
        } else {
            params.casoProrrogacao = item.Caso__r;
            params.mesesProrrogados = item.Caso__r.Quant_de_meses_prorrogados__c.intValue();
            useCase = new GerarParcelaTaxaProrrogacaoSAPUseCase(params);
        }

        useCase.iniciar();
    }

    private Boolean itemDeMultaNaoCompensatoria(Item_de_manutencao__c item) {
        return item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
    }
}
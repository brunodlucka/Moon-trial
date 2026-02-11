// Batch responsável por criar Resgate para as cartas de crédito expiradas
public without sharing class BatchCartaDeCreditoExpirada implements Database.Batchable<sObject> {

    private String query;

    public BatchCartaDeCreditoExpirada(String query) {
        this.query = query;
    }

    public BatchCartaDeCreditoExpirada() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (query == null){
            query = 'SELECT Id, CriadoResgatePorExpiracao__c, Valor_disponivel__c, Conta__c FROM Carta_de_Credito__c WHERE Data_de_validade__c >= 2026-01-01 AND CriadoResgatePorExpiracao__c = false ' +
            'AND Valor_disponivel__c > 0 AND Status__c = ' + '\'' + CartaDeCreditoPickListsValues.EXPIRADA + '\'';
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Carta_de_Credito__c> cartasDeCreditoLista){

        List<Resgate__c> resgatesParaCriar = new List<Resgate__c>();
        List<Carta_de_Credito__c> cartasParaAtualizar = new List<Carta_de_Credito__c>();

        ResgateRepository resgateRepo = new ResgateRepository();
        CartaDeCreditoRepository cartaDeCreditoRepo = new CartaDeCreditoRepository();

        for (Carta_de_Credito__c carta : cartasDeCreditoLista) {

            Resgate__c resgate = new Resgate__c();
                       resgate.ValorTotalDeCreditoExpirado__c = carta.Valor_disponivel__c;
                       resgate.CartaDeCredito__c              = carta.Id;
                       resgate.RecordTypeId                   = ResgateTipoDeRegistro.REGISTROS_EXPIRADOS;
                       resgate.Status__c                      = ResgatePickListsValues.CONCLUIDO;
                       resgate.Conta__c                       = carta.Conta__c;
            
            resgatesParaCriar.add(resgate);

            Carta_de_Credito__c cartaParaAtualizar = new Carta_de_Credito__c();
                                cartaParaAtualizar.Id = carta.Id;
                                cartaParaAtualizar.CriadoResgatePorExpiracao__c = true;

            cartasParaAtualizar.add(cartaParaAtualizar);

        }

        if(resgatesParaCriar.size() > 0) resgateRepo.cadastrar(resgatesParaCriar);
        if(cartasParaAtualizar.size() > 0) cartaDeCreditoRepo.atualizar(cartasParaAtualizar);

    }

    public void finish(Database.BatchableContext bc) {}
}
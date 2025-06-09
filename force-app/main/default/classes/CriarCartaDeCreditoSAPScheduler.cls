/**
 * Classe de JOB que realiza chamada da UseCase de integração de carta de crédito no SAP.
 * Autor: Leonardo Barão
 * Data: 17/04/2025
 */
public class CriarCartaDeCreditoSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    Log log;
    TokenSAP token;

    CartaDeCreditoRepository cartaRepo;
    Boolean migracao = false;

    public CriarCartaDeCreditoSAPScheduler() {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.cartaRepo = new CartaDeCreditoRepository();
    }

    public CriarCartaDeCreditoSAPScheduler(Boolean migracao) {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.cartaRepo = new CartaDeCreditoRepository();
        this.migracao = migracao;
    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 50);
    }

    public List<Carta_de_Credito__c> start(Database.BatchableContext bc) {

        if(this.migracao){
            return [
                SELECT Id, 
                    Name,
                    Valor_inicial__c,
                    Valor_resgatado__c,
                    Valor_disponivel__c,
                    Data_de_emissao__c,
                    Data_de_validade__c,
                    ReconcileAmount_SAP__c,
                    Caso__r.Assunto_do_Caso__c,
                    Conta__r.Name, 
                    Conta__r.Id_SAP__c,
                    Conta__r.Id_SAP_txt__c,
                    Conta__r.BillingCity,
                    Conta__r.BillingStreet,
                    Conta__r.BillingState,
                    Conta__r.BillingPostalCode,
                    Conta__r.Celular__c,
                    Conta__r.Id_Vindi__c,
                    Conta__r.Numero_do_Documento_2__c,
                    Caso__r.Assinatura__r.UnitPrice_SAP__c,
                    Caso__r.Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    Caso__r.Assinatura__r.SBQQ__Product__r.Categoria_SAP__c, 
                    DocEntry_SAP__c,
                    TransNum_SAP__c,
                    TransNum_para_diarias_utilzadas__c,
                    Criado_No_SAP__c,
                    Origem__c
                FROM Carta_de_Credito__c 
                WHERE Valor_disponivel__c > 0 AND Data_de_validade__c >= 2025-06-01 AND Valor_disponivel__c > 0 AND Conta__r.Type = 'Cliente' AND DocEntry_SAP__c = null AND Criado_No_SAP__c = false LIMIT 50
            ];
        }else {
            return this.cartaRepo.obterCartasSemVinculoSAP();
        }
        
    }

    public void execute(Database.BatchableContext bc, List<Carta_de_Credito__c> cartas) {
        System.debug('Cartas Size::: ' + cartas.size());
        List<Log__c> logs = new List<Log__c>();

        for (Carta_de_Credito__c carta : cartas) {
            System.debug('Iniciando integração da carta de crédito -> ' + carta.Name);
            this.log.logs.clear();

            try {
                System.debug('Entrei no try');
                new CriarCartaDeCreditoSAPUseCase(carta, this.log, this.token).executar();
            } catch (Exception ex) {
                System.debug('Falha na integração da carta de crédito -> ' + carta.Name);
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(carta.Conta__c);
                logs.addAll(this.log.logs);
            }
        }

        update cartas;
        insert logs;
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Finalizou JOB de criar carta de crédito no SAP.');
    }
}
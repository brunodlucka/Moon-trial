/**
 * Classe mãe utilizada para integração dos pedidos de compra e venda no SAP. 
 * Autor: Leonardo Barão
 * Data: 17/04/2023
 */
public abstract class GerarPedidoReservaSAPAbstract {
    
    protected List<Resgate__c> resgates;
    protected AccountRepository contaRepo;
    protected AssetRepository assetRepo;
    protected SubscriptionRepository assinaturaRepo;
    protected ResgateRepository resgateRepo;
    protected Log log;
    protected List<Resgate__c> resgatesAAtualizar;

    protected PedidoSAPCallout pedidoSAPCallout;
    protected final String COSTING_CODE_VENDA = '11212200';
    protected final String COSTING_CODE_COMPRA = '11212500';
    protected final String CONVERSAO = 'Reserva Omnibees';
    protected final String USAGE_MARCACAO_RESERVA = '28';
    protected final String USAGE_COMPRA = '39';
    protected final String USAGE_COMPRA_HOTEL_POOL = '37';
    protected final String UM = '1';
    protected final String DOC_TYPE = 'I';
    protected final String NUM_AT_CARD = 'Conversão de diárias da Assinatura Nº';

    public GerarPedidoReservaSAPAbstract(List<Resgate__c> resgates) {
        this.resgates = resgates;
        this.log = new Log();
        this.contaRepo = new AccountRepository();
        this.assinaturaRepo = new SubscriptionRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
    }

    public abstract void executar();

    protected abstract void gerarPedidosDo(Resgate__c resgate);

    protected Set<Id> obterAssinaturaIds(List<Asset> ativos) {
        Set<Id> ids = new Set<Id>();
        for(Asset ativo : ativos) {
            Id assinaturaId = ativo.SBQQ__CurrentSubscription__c;
            ids.add(assinaturaId);
        }
        return ids;
    }

    protected Boolean hotelPool(Resgate__c resgate) {
        return resgate.Administracao_Hotelaria__r.Pool__c;
    }

    protected Map<Id, List<Asset>> obterDiariasUtilizadasPorAssinaturaId(List<Asset> diariasUtilizadas) {
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = new Map<Id, List<Asset>>();
        for(Asset diaria : diariasUtilizadas) {
            if(diariasUtilizadasPorAssinaturaIdMap.containsKey(diaria.SBQQ__CurrentSubscription__c)) {
                diariasUtilizadasPorAssinaturaIdMap.get(diaria.SBQQ__CurrentSubscription__c).add(diaria);
            } else {
                diariasUtilizadasPorAssinaturaIdMap.put(diaria.SBQQ__CurrentSubscription__c, new List<Asset>{diaria});
            }
        }
        return diariasUtilizadasPorAssinaturaIdMap;
    }

    protected Decimal calcularValorUnitarioDiaria(Resgate__c resgate, Integer totalDiarias) {
        return resgate.Valor__c / totalDiarias;
    }
}
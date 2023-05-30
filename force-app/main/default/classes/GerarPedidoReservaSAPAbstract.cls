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
    protected List<Asset> ativosAAtualizar;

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
        this.ativosAAtualizar = new List<Asset>();
    }

    public abstract void executar();

    protected abstract void gerarPedidosDo(Resgate__c resgate);

    protected Set<Id> obterAssinaturaIds(List<Asset> ativos) {
        Set<Id> ids = new Set<Id>();
        for(Asset ativo : ativos) {
            if (String.isEmpty(ativo.DocEntry__c)) {
                Id assinaturaId = ativo.SBQQ__CurrentSubscription__c;
                ids.add(assinaturaId);
            }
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

    protected PedidoSAPCallout.Pedido montarPedidoDeVenda(Account conta, SBQQ__Subscription__c assinatura, Resgate__c resgate, List<Asset> ativosPorAssinatura, Integer AgreementRowNumber) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = conta.Id_SAP__c;

        String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
        String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
        pedido.SequenceSerial = sequenceSerial;

        for (Asset ativo : ativosPorAssinatura) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Usage = USAGE_MARCACAO_RESERVA;
            item.Quantity = 1;
            item.UnitPrice = assinatura.SBQQ__ListPrice__c;
            item.LineTotal = item.UnitPrice;
            item.CostingCode = COSTING_CODE_VENDA;
            item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
            item.AgreementRowNumber = String.valueOf(AgreementRowNumber);
            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.U_BookingId = resgate.Name.substringAfter('RGT-');
            item.U_TypeId = UM;
            itens.add(item);
        }

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_MARCACAO_RESERVA;
        pedido.TaxExtension = taxExtension;

        return montarPedido(assinatura, resgate, pedido, itens);
    }

    protected PedidoSAPCallout.Pedido montarPedido(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
        pedido.DocDueDate = String.valueOf(resgate.Check_out__c); 
        pedido.DocDate = String.valueOf(Datetime.now()); 
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c+'. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);
        pedido.U_Mon_Resgate = resgate.Name;

        pedido.DocumentLines = itens;

        return pedido;
    }    

    protected PedidoSAPCallout.Pedido montarPedidoCompra(List<SBQQ__Subscription__c> lstAssinaturas, Resgate__c resgate, Map<Id, List<Asset>> diariasUtilizadasPorAssinatura) {
        // total de ativos (diarias) por assinatura
        Integer totalDiarias = 0;
        for (Id key : diariasUtilizadasPorAssinatura.keySet()) {
            List<Asset> ativos = diariasUtilizadasPorAssinatura.get(key);
            totalDiarias += ativos.size();
        }

        // total de diarias omnibees
        Date dataCheckIn = Date.newInstance(resgate.Check_in__c.year(), resgate.Check_in__c.month(), resgate.Check_in__c.day());
        Date dataCheckOut = Date.newInstance(resgate.Check_out__c.year(), resgate.Check_out__c.month(), resgate.Check_out__c.day());
        Integer totalDiariasOmnibees = dataCheckIn.daysBetween(dataCheckOut);

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();        
        pedido.CardCode = resgate.Administracao_Hotelaria__r.Name; 
        pedido.Comments = 'Reserva Omnibees de ' + totalDiariasOmnibees + ' diárias';
        pedido.DocDueDate = String.valueOf(resgate.Check_out__c); 
        pedido.DocDate = String.valueOf(Datetime.now()); 
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c + '. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(lstAssinaturas[0].SBQQ__Product__r.Control_Account__c);
        pedido.U_Mon_Resgate = resgate.Name;

        String usage;
        Decimal valorUnitarioDiaria;

        if (hotelPool(resgate)) {
            usage = USAGE_COMPRA_HOTEL_POOL;
            valorUnitarioDiaria = 1.00;
        } else {
            usage = USAGE_COMPRA;
            valorUnitarioDiaria = calcularValorUnitarioDiaria(resgate, totalDiarias);
        }

        for (SBQQ__Subscription__c assinatura : lstAssinaturas) {
            List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinatura.get(assinatura.Id);

            for (Asset ativo : ativosPorAssinatura) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Quantity = 1;
                item.FreeText = CONVERSAO;
                item.Usage = usage;
                item.UnitPrice = valorUnitarioDiaria;
                item.LineTotal = item.UnitPrice;
                item.CostingCode = COSTING_CODE_COMPRA;
                item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
                item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_TypeId = UM;
                itens.add(item);
            }
        }

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = usage;
        pedido.TaxExtension = taxExtension;
        pedido.DocumentLines = itens;

        return pedido;
    }
}
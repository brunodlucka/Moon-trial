/**
 * Classe mãe utilizada para integração dos pedidos de compra e venda para resgates de ressarcimento e conversão no SAP. 
 * Autor: Leonardo Barão
 * Data: 02/06/2023
 */
public abstract class GerarPedidoSAPAbstract {
    protected List<Resgate__c> resgates;

    protected final String COSTING_CODE_VENDA = '11212200';
    protected final String COSTING_CODE_COMPRA = '11212500';
    protected final String CONVERSAO = 'Conversão';
    protected final String RESSARCIMENTO = 'Ressarcimento de hotel não conveniado';
    protected final String USAGE_VENDA = '16';
    protected final String USAGE_COMPRA = '40';
    protected final String USAGE_VENDA_RESERVA = '39';
    protected final String USAGE_COMPRA_RESERVA = '36';
    protected final String UM = '1';
    protected final String DOC_TYPE = 'I';
    protected final String NUM_AT_CARD = 'Conversão de diárias da Assinatura Nº';
    protected final String NUM_AT_CARD_RESSARCIMENTO = 'Ressarcimento de hotel não coveniado. Resgate SF Nº';
    protected final String USAGE_VENDA_RESSARCIMENTO = '28';
    protected final String USAGE_COMPRA_RESSARCIMENTO = '36';
    protected final String USAGE_VENDA_CONVERSAO = '16';
    protected final String USAGE_COMPRA_CONVERSAO = '40';

    protected ResgateRepository resgateRepo;
    protected SubscriptionRepository subscriptionRepo;
    protected AssetRepository assetRepo;
    protected ItemdeResgateRepository itemResgateRepo;

    protected PedidoSAPCallout pedidoSAPCallout;

    protected Map<Id, List<Asset>> diariasUtilizadasPorResgateMap;
    protected Map<Id, List<Item_de_resgate__c>> itensPorResgateMap;
    protected Map<Id, SBQQ__Subscription__c> assinaturasPorIdMap;
    protected List<Asset> diariasUtilizadas;
    protected List<Item_de_resgate__c> itensDeResgate;
    
    protected Log log;
    
    protected List<Resgate__c> resgatesAAtualizar;
    protected List<Asset> ativosAAtualizar;

    public GerarPedidoSAPAbstract(List<Resgate__c> resgates) {
        this.log = new Log();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();
        this.resgates = resgates;
    }

    public abstract void executar();

    protected abstract void gerarPedidosDo(Resgate__c resgate);

    private PedidoSAPCallout.Pedido montarPedidoConversao(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, PedidoSAPCallout.ItemPedido item) {
        pedido.DocDueDate = String.valueOf(Date.today());
        pedido.DocDate = String.valueOf(Date.today());
        pedido.NumAtCard = NUM_AT_CARD + assinatura.Name.substringAfter('SUB-');
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);      
        pedido.U_Mon_Resgate = resgate.Name;    

        item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
        item.U_ConvertionId = resgate.IdSAP__c;
        item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>{item};
        return pedido;
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaConversao(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
        String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
        pedido.SequenceSerial = sequenceSerial;
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_VENDA_CONVERSAO;
        pedido.TaxExtension = taxExtension;

        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.Usage = USAGE_VENDA_CONVERSAO;
        item.Quantity = totalDiarias;
        item.UnitPrice = assinatura.SBQQ__ListPrice__c;
        item.LineTotal = item.UnitPrice * item.Quantity;
        item.CostingCode = COSTING_CODE_VENDA;
        item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;

        return montarPedidoConversao(assinatura, resgate, pedido, item);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraConversao(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_COMPRA_CONVERSAO;
        pedido.TaxExtension = taxExtension;

        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.Quantity = 1;
        item.FreeText = CONVERSAO;
        item.Usage = USAGE_COMPRA_CONVERSAO;
        item.UnitPrice = valorUnitarioDiaria(assinatura, totalDiarias);
        item.LineTotal = valorUnitarioDiaria(assinatura, totalDiarias);
        item.CostingCode = COSTING_CODE_COMPRA;

        return montarPedidoConversao(assinatura, resgate, pedido, item);
    }

    private PedidoSAPCallout.Pedido montarPedidoRessarcimento(Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
        List<Item_de_resgate__c> itesDoResgate = itensPorResgateMap.get(resgate.id);
        pedido.DocDueDate = String.valueOf(itesDoResgate[0].Check_out__c); 
        pedido.DocDate = String.valueOf(itesDoResgate[0].Check_in__c); 
        pedido.NumAtCard = NUM_AT_CARD_RESSARCIMENTO + resgate.Name.substringAfter('RGT-');
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.U_Mon_Resgate = resgate.Name;
        pedido.DocumentLines = itens;
        return pedido;
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaRessarcimento(SBQQ__Subscription__c assinatura, List<Asset> diariasUtilizadas, Resgate__c resgate) {
        Integer agreementRowNumber = 1;
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        pedido.SequenceSerial = assinatura.SBQQ__Contract__r.ContractNumber.substringAfter('CF');
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_VENDA_RESSARCIMENTO;
        pedido.TaxExtension = taxExtension;

        for(Asset ativo : diariasUtilizadas) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.Quantity = 1;
            item.UnitPrice = assinatura.SBQQ__ListPrice__c;
            item.LineTotal = item.UnitPrice;
            item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
            item.Usage = USAGE_VENDA_RESSARCIMENTO;
            item.U_BookingId = resgate.Name.substringAfter('RGT-');
            item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.CostingCode = COSTING_CODE_VENDA;
            item.U_TypeId = UM;
            item.AgreementRowNumber = String.valueOf(AgreementRowNumber);
            itens.add(item);

            agreementRowNumber += 1;
        }

        return montarPedidoRessarcimento(resgate, pedido, itens);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraRessarcimento(Resgate__c resgate, List<Asset> diariasUtilizadas) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParaHotelNaoConveniado(); 
        pedido.ControlAccount = String.valueOf(diariasUtilizadas.get(0).Product2.Control_Account__c);
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_COMPRA_RESSARCIMENTO;
        pedido.TaxExtension = taxExtension;

        for (Asset ativo : diariasUtilizadas) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.ItemCode = ativo.Product2.IdSAP__c;
            item.Quantity = 1;
            item.FreeText = RESSARCIMENTO;
            item.Usage = USAGE_COMPRA_RESSARCIMENTO;
            item.U_BookingId = resgate.Name.substringAfter('RGT-');
            item.U_Category = ativo.Product2.Categoria_SAP__c;
            item.UnitPrice = valorUnitarioDiariaReembolso(resgate, diariasUtilizadas.size());
            item.LineTotal = item.UnitPrice;
            item.CostingCode = COSTING_CODE_VENDA;
            item.U_TypeId = UM;
            itens.add(item);
        }

        return montarPedidoRessarcimento(resgate, pedido, itens);
    }

    private Decimal valorUnitarioDiariaReembolso(Resgate__c resgate, Integer totalDiarias) {return resgate.Valor_de_reembolso__c / totalDiarias;}

    private Decimal valorUnitarioDiaria(SBQQ__Subscription__c assinatura, Integer totalDiarias) {return assinatura.SBQQ__Product__r.Valor_Maximo__c * totalDiarias;}

    protected List<Id> getResgatesIds() {
        List<Id> resgatesIds = new List<Id>();
        for(Resgate__c resgate : this.resgates) {
            resgatesIds.add(resgate.Id);
        }
        return resgatesIds;
    }

    protected Set<Id> getAssinaturasIds() {
        Set<Id> assinaturasIds = new Set<Id>();
        for(Asset diaria : this.diariasUtilizadas) {
            assinaturasIds.add(diaria.SBQQ__CurrentSubscription__c);
        }
        return assinaturasIds;
    }

    protected Map<Id, List<Asset>> obterDiariasUtilizadasPorResgate() {
        Map<Id, List<Asset>> diariasUtilizadasPorResgateMap = new Map<Id, List<Asset>>();
        for(Asset diaria : this.diariasUtilizadas) {
            if(diariasUtilizadasPorResgateMap.containsKey(diaria.Resgate__c)) {
                diariasUtilizadasPorResgateMap.get(diaria.Resgate__c).add(diaria);
            } else {
                diariasUtilizadasPorResgateMap.put(diaria.Resgate__c, new List<Asset>{diaria});
            }
        }
        return diariasUtilizadasPorResgateMap;
    }

    protected Map<Id, List<Item_de_resgate__c>> obterItensPorResgate() {
        Map<Id, List<Item_de_resgate__c>> itensPorResgateMap = new Map<Id, List<Item_de_resgate__c>>();
        for(Item_de_resgate__c item : this.itensDeResgate) {
            if(itensPorResgateMap.containsKey(item.Resgate__c)) {
                itensPorResgateMap.get(item.Resgate__c).add(item);
            } else {
                itensPorResgateMap.put(item.Resgate__c, new List<Item_de_resgate__c>{item});
            }
        }
        return itensPorResgateMap;
    }

    protected Map<Id, List<Asset>> obterDiariasUtilizadasPorAssinatura(List<Asset> diariasUtilizadas) {
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = new Map<Id, List<Asset>>();
        for(Asset diaria : diariasUtilizadas) {
            if(diariasUtilizadasPorAssinaturaMap.containsKey(diaria.SBQQ__CurrentSubscription__c)) {
                diariasUtilizadasPorAssinaturaMap.get(diaria.SBQQ__CurrentSubscription__c).add(diaria);
            } else {
                diariasUtilizadasPorAssinaturaMap.put(diaria.SBQQ__CurrentSubscription__c, new List<Asset>{diaria});
            }
        }
        return diariasUtilizadasPorAssinaturaMap;
    }

    protected Set<Id> obterAssinaturaIdsParaGerarPV(List<Asset> diariasUtilizadas) {
        Set<Id> assinaturaIdsPV = new Set<Id>();
        for(Asset diaria : diariasUtilizadas) {
            if (String.isEmpty(diaria.DocEntry__c)) {
                assinaturaIdsPV.add(diaria.SBQQ__CurrentSubscription__c);
            }
        }
        return assinaturaIdsPV;
    }

    protected Set<Id> obterAssinaturaIdsParaGerarPC(List<Asset> diariasUtilizadas) {
        Set<Id> assinaturaIdsPC = new Set<Id>();
        for(Asset diaria : diariasUtilizadas) {
            if (String.isEmpty(diaria.DocEntry_PC__c)) {
                assinaturaIdsPC.add(diaria.SBQQ__CurrentSubscription__c);
            }
        }
        return assinaturaIdsPC;
    }

    protected Boolean isRessarcimento(Resgate__c resgate) {
        return resgate.RecordTypeId == ResgateTipoDeRegistro.RESSARCIMENTO;
    }
}
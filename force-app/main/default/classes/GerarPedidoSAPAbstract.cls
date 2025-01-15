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
    protected final String NUM_AT_CARD = 'Conversão de diárias do Resgate SF Nº';
    protected final String NUM_AT_CARD_RESSARCIMENTO = 'Ressarcimento de hotel não coveniado. Resgate SF Nº';
    protected final String USAGE_RESSARCIMENTO = '36';
    protected final String USAGE_VENDA_CONVERSAO = '16';
    protected final String USAGE_COMPRA_CONVERSAO = '40';

    protected ResgateRepository resgateRepo;
    protected SubscriptionRepository subscriptionRepo;
    protected AssetRepository assetRepo;
    protected ItemdeResgateRepository itemResgateRepo;
    protected AccountRepository accountRepo;

    protected PedidoSAPCallout pedidoSAPCallout;

    protected Map<Id, List<Asset>> diariasUtilizadasPorResgateMap;
    protected Map<Id, List<Item_de_resgate__c>> itensPorResgateMap;
    protected Map<Id, SBQQ__Subscription__c> assinaturasPorIdMap;
    protected List<Asset> diariasUtilizadas;
    protected List<Item_de_resgate__c> itensDeResgate;
    
    protected Log log;
    
    protected List<Resgate__c> resgatesAAtualizar;
    protected List<Asset> ativosAAtualizar;
    protected Account contaParaAtualizar;

    public GerarPedidoSAPAbstract(List<Resgate__c> resgates) {
        this.log = new Log();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.accountRepo = new AccountRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();
        this.resgates = resgates;
    }

    public GerarPedidoSAPAbstract(Id resgateId) {
        this.log = new Log();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.accountRepo = new AccountRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();
        this.resgates = new List<Resgate__c> { this.resgateRepo.obterPorId(resgateId) };
    }

    public abstract void executar();

    protected abstract void gerarPedidosDo(Resgate__c resgate);

    private PedidoSAPCallout.Pedido montarPedidoConversao(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
        pedido.DocDueDate = String.valueOf(Date.today());
        pedido.DocDate = String.valueOf(Date.today());
        pedido.NumAtCard = NUM_AT_CARD + resgate.Name.substringAfter('RGT-');
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);      
        pedido.U_Mon_Resgate = resgate.Name;

        for (PedidoSAPCallout.ItemPedido item : itens) {
            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.U_ConvertionId = resgate.IdSAP__c;
            item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.U_TypeId = UM;
        }

        pedido.DocumentLines = itens;
        return pedido;
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaConversao(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPV) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
        String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
        pedido.SequenceSerial = sequenceSerial;
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_VENDA_CONVERSAO;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();

        for (Id subId : mapAtivosPV.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPV.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Usage = USAGE_VENDA_CONVERSAO;
                item.Quantity = totalDiarias;
                item.UnitPrice = ativoSub.Valor_de_resgate__c;
                item.LineTotal = ativoSub.Valor_de_resgate__c * item.Quantity;
                item.CostingCode = COSTING_CODE_VENDA;
                item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                item.AgreementRowNumber = UM;

                itens.add(item);
            }
        }

        return montarPedidoConversao(assinatura, resgate, pedido, itens);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraConversao(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPC) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_COMPRA_CONVERSAO;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();

        Decimal valorTotalPagoPeloCliente = 0;
        Decimal valorTotalResgateRateado = 0;

        for (Id subId : mapAtivosPC.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPC.get(subId);
            for (Asset ativoSub : ativosDaAssinatura) {
                valorTotalPagoPeloCliente += ativoSub.Valor_de_resgate__c ?? 0;
            }
        }

        for (Id subId : mapAtivosPC.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPC.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Quantity = 1;
                item.FreeText = CONVERSAO;
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? '19' : USAGE_COMPRA_CONVERSAO;
                item.UnitPrice = calcularValorUnitarioDiaria(resgate.Valor__c, valorTotalPagoPeloCliente, ativoSub.Valor_de_resgate__c);
                item.LineTotal = item.UnitPrice;
                item.CostingCode = COSTING_CODE_COMPRA;
                itens.add(item);

                valorTotalResgateRateado += item.UnitPrice;
            }
        }

        //apenas inclui no ultimo item a diferença
        // se no exemplo a reserva der 1000,00 e o valor somando der 1000,01, o valor vai ser somado negativo 0,01
        // o mesmo acontece se jogar para baixo por se no exemplo der 999,98, o valor somado e posito 0,02
        // isso minimiza o erro de rateio no arredondamento
        if(resgate.Valor__c - valorTotalResgateRateado != 0) {
            itens.get(itens.size() -1).UnitPrice += resgate.Valor__c - valorTotalResgateRateado;
        }

        return montarPedidoConversao(assinatura, resgate, pedido, itens);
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

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaRessarcimento(List<SBQQ__Subscription__c> assinaturas, Map<Id, List<Asset>> mapAtivosPV, Resgate__c resgate) {
        SBQQ__Subscription__c subPadrao = assinaturas[0];

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = subPadrao.SBQQ__Account__r.Id_SAP_txt__c ?? subPadrao.SBQQ__Account__r.Id_SAP__c;
        pedido.SequenceSerial = subPadrao.SBQQ__Contract__r.ContractNumber.substringAfter('CF');
        pedido.ControlAccount = subPadrao.SBQQ__Product__r.Control_Account__c.toString();

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_RESSARCIMENTO;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        Integer agreementRowNumber = 1;

        for (Id subId : mapAtivosPV.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPV.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.Quantity = 1;
                item.UnitPrice = ativoSub.SBQQ__CurrentSubscription__r.SBQQ__ListPrice__c;
                item.LineTotal = item.UnitPrice;
                item.Usage = USAGE_RESSARCIMENTO;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_Category = ativoSub.Product2.Categoria_SAP__c;
                item.CostingCode = COSTING_CODE_VENDA;
                item.U_TypeId = UM;

                if (ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Contract__r.Status == ContratoFilhoPickListsValues.ATIVO) {
                    item.AgreementNo = ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                    item.AgreementRowNumber = agreementRowNumber.toString();
                }

                itens.add(item);
    
                agreementRowNumber++;
            }
        }

        return montarPedidoRessarcimento(resgate, pedido, itens);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraRessarcimento(Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPC, Integer totalDiarias, String cardCodeFornecedor) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = cardCodeFornecedor; 

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_RESSARCIMENTO;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();

        Decimal valorTotalPagoPeloCliente = 0;
        Decimal valorTotalResgateRateado = 0;

        for (Id subId : mapAtivosPC.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPC.get(subId);
            for (Asset ativoSub : ativosDaAssinatura) {
                valorTotalPagoPeloCliente += ativoSub.Valor_de_resgate__c ?? 0;
            }
        }
        
        for (Id subId : mapAtivosPC.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPC.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {
                if (String.isEmpty(pedido.CardCode)) ativoSub.Product2.Control_Account__c.toString();

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.Quantity = 1;
                item.FreeText = RESSARCIMENTO;
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? '19' : USAGE_RESSARCIMENTO;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_Category = ativoSub.Product2.Categoria_SAP__c;
                item.UnitPrice = calcularValorUnitarioDiaria(resgate.Valor__c, valorTotalPagoPeloCliente, ativoSub.Valor_de_resgate__c);
                item.LineTotal = item.UnitPrice;
                item.CostingCode = COSTING_CODE_VENDA;
                item.U_TypeId = UM;
                itens.add(item);

                valorTotalResgateRateado += item.UnitPrice;
            }
        }

        //apenas inclui no ultimo item a diferença
        // se no exemplo a reserva der 1000,00 e o valor somando der 1000,01, o valor vai ser somado negativo 0,01
        // o mesmo acontece se jogar para baixo por se no exemplo der 999,98, o valor somado e posito 0,02
        // isso minimiza o erro de rateio no arredondamento
        if(resgate.Valor__c - valorTotalResgateRateado != 0) {
            itens.get(itens.size() -1).UnitPrice += resgate.Valor__c - valorTotalResgateRateado;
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

    protected Decimal calcularValorUnitarioDiaria(Decimal valorDoResgate, Decimal valorTotalLiquido, Decimal valorDiariaLiquida ) {

        if (valorTotalLiquido != null && valorTotalLiquido > 0) {
            Decimal valorUnitario =  (valorDiariaLiquida / valorTotalLiquido) * (valorDoResgate);

            return valorUnitario.setScale(2, RoundingMode.DOWN);
        }

        return 0;
    }

    protected PedidoSAPCallout.Pedido obterPedidoJaCriado(String path, String uMonResgate, String cardCode) {
        String filtro = String.format('$filter=U_Mon_Resgate eq \'\'{0}\'\' and CardCode eq \'\'{1}\'\' and Cancelled eq \'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate desc&$top=1', 
                                        new List<String> { uMonResgate, cardCode });
        
        PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(filtro, path);

        if (pedidoResponse != null && !pedidoResponse.value.isEmpty())
            return pedidoResponse.value[0];

        return null;
    }
}
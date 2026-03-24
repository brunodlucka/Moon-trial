/**
 * Classe mãe utilizada para integração dos pedidos de compra e venda para resgates de ressarcimento e conversão no SAP. 
 * Autor: Leonardo Barão
 * Data: 02/06/2023
 */
public abstract class GerarPedidoSAPAbstract {
    protected List<Resgate__c> resgates;

    protected final String CONVERSAO = 'Conversão';
    protected final String RESSARCIMENTO = 'Ressarcimento de hotel não conveniado';
    protected final String UM = '1';
    protected final String DOC_TYPE = 'I';
    protected final String NUM_AT_CARD_CONVERSAO_PV = System.Label.textoParaPVDeConversao;
    protected final String NUM_AT_CARD_CONVERSAO_PC = System.Label.textoParaPCDeConversao;
    protected final String NUM_AT_CARD_RESSARCIMENTO_PV = System.Label.textoParaPVDeRessarcimento;
    protected final String NUM_AT_CARD_RESSARCIMENTO_PC = System.Label.textoParaPCDeRessarcimento;

    protected ResgateRepository resgateRepo;
    protected SubscriptionRepository subscriptionRepo;
    protected AssetRepository assetRepo;
    protected ItemdeResgateRepository itemResgateRepo;
    protected AccountRepository accountRepo;
    protected CaseRepository caseRepo;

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

    protected ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

    protected ParametrosSAP__mdt prazosSAP;
    protected ParametrosSAP__mdt usagesSAP; 

    public GerarPedidoSAPAbstract(List<Resgate__c> resgates) {
        this.log = new Log();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.accountRepo = new AccountRepository();
        this.caseRepo = new CaseRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();
        this.resgates = resgates;
        
        this.prazosSAP = ParametrosSAP__mdt.getInstance('PrazoPadrao');
        this.usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    }

    public GerarPedidoSAPAbstract(Id resgateId) {
        this.log = new Log();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.accountRepo = new AccountRepository();
        this.caseRepo = new CaseRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();
        this.resgates = new List<Resgate__c> { this.resgateRepo.obterPorId(resgateId) };

        this.prazosSAP = ParametrosSAP__mdt.getInstance('PrazoPadrao');
        this.usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    }

    public abstract void executar();

    protected abstract void gerarPedidosDo(Resgate__c resgate);

    private PedidoSAPCallout.Pedido montarPedidoConversao(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, String dataEncerramentoCaso) {
        pedido.TaxDate = dataEncerramentoCaso;
        pedido.DocDate = String.valueOf(Date.today());
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = formatarControlAccount(String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c));      
        pedido.U_Mon_Resgate = resgate.Name;

        return pedido;
    }

    private String formatarControlAccount(String controlAccount){

        String controlAccountFormatada;

        if (controlAccount != null && controlAccount.length() >= 9) {
            String parte1 = controlAccount.substring(0, 1);
            String parte2 = controlAccount.substring(1, 3);
            String parte3 = controlAccount.substring(3, 5);
            String parte4 = controlAccount.substring(5, 7);
            String parte5 = controlAccount.substring(7, 9);
            
            controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
        }

        return controlAccountFormatada;
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaConversao(SBQQ__Subscription__c assinatura, Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPV, String dataEncerramentoCaso) {

        String usageBonificado = String.valueOf(usagesSAP.PedidoDeVendaBonificacao__c.intValue());
        String mainUsage       = String.valueOf(usagesSAP.PedidoDeVendaConversao__c.intValue());

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
        String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
        pedido.SequenceSerial = sequenceSerial;
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = mainUsage;
        pedido.TaxExtension = taxExtension;

        Integer prazoHotelaria = resgate.Administracao_Hotelaria__r?.PrazoPagamento__c != null ? Integer.valueOf(resgate.Administracao_Hotelaria__r.PrazoPagamento__c) : null;
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPVConversao__c);

        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoHotelaria ?? prazoPadrao));
        pedido.NumAtCard = resgate.Name + ' ' + NUM_AT_CARD_CONVERSAO_PV;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();

        for (Id subId : mapAtivosPV.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPV.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? usageBonificado : mainUsage;
                item.Quantity = 1;
                item.UnitPrice = ativoSub.ValorDeUtilizacao__c;
                item.LineTotal = ativoSub.ValorDeUtilizacao__c * item.Quantity;
                item.CostingCode = codeSAP?.VendaCostingCode__c;
                item.U_AssetCode = ativoSub.Id;
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.U_ConvertionId = resgate.IdSAP__c;
                item.CostingCode2 = ativoSub.Product2.Categoria_SAP__c;
                item.U_Mon_Resgate = resgate.Name;
                item.U_TypeId = UM;

                if (ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Contract__r.Status == ContratoFilhoPickListsValues.ATIVO) {
                    item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                    item.AgreementRowNumber = UM;
                }
                itens.add(item);
            }
        }

        pedido.DocumentLines = itens;

        return montarPedidoConversao(assinatura, resgate, pedido, dataEncerramentoCaso);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraConversao(SBQQ__Subscription__c assinatura, Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPC, String dataEncerramentoCaso) {

        String usageBonificado = String.valueOf(usagesSAP.PedidoDeCompraBonificacao__c.intValue());
        String mainUsage       = String.valueOf(usagesSAP.PedidoDeCompraConversao__c.intValue());

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = mainUsage;
        pedido.TaxExtension = taxExtension;

        Integer prazoHotelaria = resgate.Administracao_Hotelaria__r?.PrazoPagamento__c != null ? Integer.valueOf(resgate.Administracao_Hotelaria__r.PrazoPagamento__c) : null;
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPCConversao__c);

        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoHotelaria ?? prazoPadrao));
        pedido.NumAtCard = resgate.Name + ' ' + NUM_AT_CARD_CONVERSAO_PC;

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

                Decimal valorUnitarioDiaria;
                valorUnitarioDiaria = calcularValorUnitarioDiaria(resgate, valorTotalPagoPeloCliente, ativoSub.Valor_de_resgate__c);
                valorTotalResgateRateado += valorUnitarioDiaria;

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Quantity = 1;
                item.FreeText = CONVERSAO;
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? usageBonificado : mainUsage;
                item.UnitPrice = valorUnitarioDiaria;
                item.LineTotal = item.UnitPrice;
                item.CostingCode = codeSAP?.CompraCostingCode__c;
                item.U_AssetCode = ativoSub.Id;
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.U_Mon_Resgate = resgate.Name;
                item.U_ConvertionId = resgate.IdSAP__c;
                item.CostingCode2 = ativoSub.Product2.Categoria_SAP__c;
                item.U_TypeId = UM;
                itens.add(item);
            }
        }

        pedido.DocumentLines = itens;

        //apenas inclui no ultimo item a diferença
        // se no exemplo a reserva der 1000,00 e o valor somando der 1000,01, o valor vai ser somado negativo 0,01
        // o mesmo acontece se jogar para baixo por se no exemplo der 999,98, o valor somado e posito 0,02
        // isso minimiza o erro de rateio no arredondamento
        if(resgate.ValorDeUtilizacao__c - valorTotalResgateRateado != 0) {
            itens.get(itens.size() -1).UnitPrice += resgate.ValorDeUtilizacao__c - valorTotalResgateRateado;
            itens.get(itens.size() -1).LineTotal = itens.get(itens.size() -1).UnitPrice;
        }

        return montarPedidoConversao(assinatura, resgate, pedido, dataEncerramentoCaso);
    }

    private PedidoSAPCallout.Pedido montarPedidoRessarcimento(Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens, String dataEncerramentoCaso) {
        List<Item_de_resgate__c> itesDoResgate = itensPorResgateMap.get(resgate.id);
        pedido.TaxDate = dataEncerramentoCaso;
        pedido.DocDate = String.valueOf(Date.today());
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.U_Mon_Resgate = resgate.Name;
        pedido.DocumentLines = itens;
        return pedido;
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVendaRessarcimento(List<SBQQ__Subscription__c> assinaturas, Map<Id, List<Asset>> mapAtivosPV, Resgate__c resgate, String dataEncerramentoCaso) {

        String usageBonificado = String.valueOf(usagesSAP.PedidoDeVendaBonificacao__c.intValue());
        String mainUsage       = String.valueOf(usagesSAP.PedidoDeVendaRessarcimento__c.intValue());

        SBQQ__Subscription__c subPadrao = assinaturas[0];

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = subPadrao.SBQQ__Account__r.Id_SAP_txt__c ?? subPadrao.SBQQ__Account__r.Id_SAP__c;
        pedido.SequenceSerial = subPadrao.SBQQ__Contract__r.ContractNumber.substringAfter('CF');
        pedido.ControlAccount = formatarControlAccount(subPadrao.SBQQ__Product__r.Control_Account__c.toString());

        Integer prazoHotelaria = resgate.Administracao_Hotelaria__r?.PrazoPagamento__c != null ? Integer.valueOf(resgate.Administracao_Hotelaria__r.PrazoPagamento__c) : null;
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPVRessarcimento__c);

        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoHotelaria ?? prazoPadrao));
        pedido.NumAtCard = resgate.Name + ' ' + NUM_AT_CARD_RESSARCIMENTO_PV;

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = mainUsage;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        Integer agreementRowNumber = 1;

        for (Id subId : mapAtivosPV.keySet()) {
            List<Asset> ativosDaAssinatura = mapAtivosPV.get(subId);
            
            for (Asset ativoSub : ativosDaAssinatura) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.Quantity = 1;
                item.UnitPrice = ativoSub.ValorDeUtilizacao__c;
                item.LineTotal = item.UnitPrice;
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? usageBonificado : mainUsage;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.CostingCode2 = ativoSub.Product2.Categoria_SAP__c;
                item.CostingCode = codeSAP?.VendaCostingCode__c;
                item.U_Mon_Resgate = resgate.Name;
                item.U_TypeId = UM;
                item.U_AssetCode = ativoSub.Id;

                if (ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Contract__r.Status == ContratoFilhoPickListsValues.ATIVO) {
                    item.AgreementNo = ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                    item.AgreementRowNumber = agreementRowNumber.toString();
                }

                itens.add(item);
    
                agreementRowNumber++;
            }
        }

        return montarPedidoRessarcimento(resgate, pedido, itens, dataEncerramentoCaso);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeCompraRessarcimento(Resgate__c resgate, Map<Id, List<Asset>> mapAtivosPC, Integer totalDiarias, String cardCodeFornecedor, String dataEncerramentoCaso) {

        String usageBonificado = String.valueOf(usagesSAP.PedidoDeCompraBonificacao__c.intValue());
        String mainUsage       = String.valueOf(usagesSAP.PedidoDeCompraRessarcimento__c.intValue());

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = cardCodeFornecedor; 

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = mainUsage;
        pedido.TaxExtension = taxExtension;

        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPCRessarcimento__c);

        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoPadrao));
        pedido.NumAtCard = resgate.Name + ' ' + NUM_AT_CARD_RESSARCIMENTO_PC;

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

                Decimal valorUnitarioDiaria;
                valorUnitarioDiaria = calcularValorUnitarioDiaria(resgate, valorTotalPagoPeloCliente, ativoSub.Valor_de_resgate__c);
                valorTotalResgateRateado += valorUnitarioDiaria;

                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = ativoSub.Product2.IdSAP__c;
                item.Quantity = 1;
                item.FreeText = RESSARCIMENTO;
                item.Usage = ativoSub.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativoSub.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? usageBonificado : mainUsage;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.CostingCode2 = ativoSub.Product2.Categoria_SAP__c;
                item.UnitPrice = valorUnitarioDiaria;
                item.LineTotal = item.UnitPrice;
                item.U_Mon_Resgate = resgate.Name;
                item.CostingCode = codeSAP?.VendaCostingCode__c;
                item.U_TypeId = UM;
                item.U_AssetCode = ativoSub.Id;
                itens.add(item);

            }
        }

        //apenas inclui no ultimo item a diferença
        // se no exemplo a reserva der 1000,00 e o valor somando der 1000,01, o valor vai ser somado negativo 0,01
        // o mesmo acontece se jogar para baixo por se no exemplo der 999,98, o valor somado e posito 0,02
        // isso minimiza o erro de rateio no arredondamento
        if(resgate.ValorDeUtilizacao__c - valorTotalResgateRateado != 0) {
            itens.get(itens.size() -1).UnitPrice += resgate.ValorDeUtilizacao__c - valorTotalResgateRateado;
            itens.get(itens.size() -1).LineTotal = itens.get(itens.size() -1).UnitPrice;
        }

        return montarPedidoRessarcimento(resgate, pedido, itens, dataEncerramentoCaso);
    }

    protected Decimal calcularValorUnitarioDiaria(Resgate__c resgate, Decimal valorTotalLiquido, Decimal valorDiariaLiquida ) {

        if (valorTotalLiquido != null && valorTotalLiquido > 0) {
            Decimal valorUnitario =  (valorDiariaLiquida / valorTotalLiquido) * (resgate.ValorDeUtilizacao__c);

            return valorUnitario.setScale(2, RoundingMode.DOWN);
        }

        return 0;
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
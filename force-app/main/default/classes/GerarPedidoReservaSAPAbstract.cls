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
    protected ProductRepository productRepo;
    protected CaseRepository caseRepo;
    protected Log log;
    protected List<Resgate__c> resgatesAAtualizar;
    protected List<Asset> ativosAAtualizar;
    
    protected Product2 produtoComplemento;

    protected PedidoSAPCallout pedidoSAPCallout;
    protected final String CONVERSAO = 'Reserva Omnibees';
    protected final String UM = '1';
    protected final String DOC_TYPE = 'I';
    protected final String NUM_AT_CARD_PV = System.Label.textoParaPVDeReserva;
    protected final String NUM_AT_CARD_PC = System.Label.textoParaPCDeReserva;

    protected ParametrosSAP__mdt codeSAP;
    protected ParametrosSAP__mdt prazosSAP;
    protected ParametrosSAP__mdt usagesSAP;
    
    // Variáveis para o fluxo de No-Show
    Boolean noShow = false;
    Boolean autorizadoGestor = false;
    Decimal valorDeComplementoRetido;
    Decimal valorInicialDaMulta;
    Decimal valorFinalRetidoDeMulta;

    public GerarPedidoReservaSAPAbstract(List<Resgate__c> resgates) {
        this.resgates = resgates;
        this.log = new Log();
        this.contaRepo = new AccountRepository();
        this.assinaturaRepo = new SubscriptionRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.productRepo = new ProductRepository();
        this.caseRepo = new CaseRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
        this.ativosAAtualizar = new List<Asset>();

        this.codeSAP = ParametrosSAP__mdt.getInstance('Code');
        this.prazosSAP = ParametrosSAP__mdt.getInstance('PrazoPadrao');
        this.usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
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

    protected Decimal calcularValorUnitarioDiaria(Resgate__c resgate, Decimal valorTotalLiquido, Decimal valorDiariaLiquida ) {
        // agora esse valor vai gerar um valor rateado com o valor pago por diária no cliente
        Decimal valorSemComplemento = resgate.ValorComplementoSemMargem__c ?? 0;

        if (valorTotalLiquido != null && valorTotalLiquido > 0) {
            Decimal valorUnitario =  (valorDiariaLiquida / valorTotalLiquido) * (resgate.Valor__c - valorSemComplemento);

            return valorUnitario.setScale(2, RoundingMode.DOWN);
        }

        return 0;
    }

    protected Decimal calcularValorUnitarioNoShowParcial(Decimal valorMultaHotel, Integer totalAtivos) {
        if (valorMultaHotel == null || totalAtivos == null || totalAtivos == 0) return 0;
        return (valorMultaHotel / totalAtivos).setScale(2, RoundingMode.HALF_UP);
    }

    protected PedidoSAPCallout.Pedido montarPedidoDeVenda(
        Account conta, 
        List<SBQQ__Subscription__c> lstAssinaturas, 
        Resgate__c resgate, 
        Map<Id, List<Asset>> diariasUtilizadasPorAssinatura
    ) {

        String usageComplemento = String.valueOf(usagesSAP.PedidoDeVendaComplemento__c.intValue());
        String usageBonificado  = String.valueOf(usagesSAP.PedidoDeVendaBonificacao__c.intValue());
        String usageNoShow      = String.valueOf(usagesSAP.PedidoDeVendaPerdaoNoShow__c.intValue());
        String mainUsage        = String.valueOf(usagesSAP.PedidoDeVendaReserva__c.intValue());

        String usageItem = resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL ? usageNoShow : mainUsage;
        
        // utilizando primeira assinatura para informações de cabeçalho do pedido (atender desejo GFA de enviar apenas 1 PV por reserva)
        SBQQ__Subscription__c subPadrao = lstAssinaturas[0];

        Integer prazoHotelaria = resgate.Administracao_Hotelaria__r?.PrazoPagamento__c != null ? Integer.valueOf(resgate.Administracao_Hotelaria__r.PrazoPagamento__c) : null;
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPVReserva__c);

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
        pedido.SequenceSerial = subPadrao.SBQQ__Contract__r.ContractNumber;
        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoHotelaria ?? prazoPadrao));
        pedido.TaxDate = resgate.Check_out__c.format('yyyy-MM-dd'); 
        pedido.DocDate = String.ValueOf(Date.Today());
        pedido.NumAtCard = resgate.Name + ' - ' + resgate.Numero_da_reserva__c + ' ' + NUM_AT_CARD_PV;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = formatarControlAccount(String.valueOf(subPadrao.SBQQ__Product__r.Control_Account__c));
        pedido.U_Mon_Resgate = resgate.Name;

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = mainUsage;
        pedido.TaxExtension = taxExtension;

        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();

        // se tiver complemento, insere o primeiro item no PV
        if (resgate.ValorComplemento__c != null) {
                String tipo = this.noShow == true ? 'NoShow Venda' : 'Venda';
                itens.add(montarItemDeComplemento(resgate, tipo, usageComplemento, usageBonificado));
            }

        for (SBQQ__Subscription__c assinatura : lstAssinaturas) {
            List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinatura.get(assinatura.Id) ?? new List<Asset>();
            Integer AgreementRowNumber = 1;

            for (Asset ativo : ativosPorAssinatura) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Usage = ativo.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c || ativo.SBQQ__CurrentSubscription__r.SBQQ__Discount__c == 100 ? usageBonificado : usageItem;
                item.Quantity = 1;
                item.UnitPrice = ativo.ValorDeUtilizacao__c;
                item.LineTotal = item.UnitPrice;
                item.CostingCode = codeSAP.VendaCostingCode__c;
                item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
                item.CostingCode2 = assinatura.SBQQ__Product__r.Categoria_SAP__c;
                item.U_AssetCode = ativo.Id;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_Mon_Reserva = resgate.Numero_da_reserva__c;
                item.U_Mon_Resgate = resgate.Name;
                item.U_TypeId = UM;

                if (assinatura.SBQQ__Contract__r.Status == ContratoFilhoPickListsValues.ATIVO) {
                    item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                    item.AgreementRowNumber = String.valueOf(AgreementRowNumber);
                }

                itens.add(item);

                AgreementRowNumber++;
            }
        }

        pedido.DocumentLines = itens;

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

    protected PedidoSAPCallout.Pedido montarPedidoCompra(
        List<SBQQ__Subscription__c> lstAssinaturas,
        Resgate__c resgate,
        Map<Id, List<Asset>> diariasUtilizadasPorAssinatura
    ) {

        String usageComplemento = String.valueOf(usagesSAP.PedidoDeCompraComplemento__c.intValue());
        String usageBonificado  = String.valueOf(usagesSAP.PedidoDeCompraBonificacao__c.intValue());
        String usageNoShow      = String.valueOf(usagesSAP.PedidoDeCompraPerdaoNoShow__c.intValue());
        String usageHotelPool   = String.valueOf(usagesSAP.PedidoDeCompraHotelPool__c.intValue());
        String mainUsage        = String.valueOf(usagesSAP.PedidoDeCompraReserva__c.intValue());
        
        Decimal valorTotalPagoPeloCliente = 0;
        Integer totalDiariasUtilizadas = 0;

        for (Id key : diariasUtilizadasPorAssinatura.keySet()) {
            List<Asset> ativos = diariasUtilizadasPorAssinatura.get(key);
            
            for(Asset ativo : ativos) {
                totalDiariasUtilizadas++;
                valorTotalPagoPeloCliente += ativo.Valor_de_resgate__c ?? 0;
            }
        }

        Date checkIn = resgate.Check_in__c.date();
        Date checkOut = resgate.Check_out__c.date();
        Integer totalNoites = checkIn.daysBetween(checkOut);

        Integer prazoHotelaria = resgate.Administracao_Hotelaria__r?.PrazoPagamento__c != null ? Integer.valueOf(resgate.Administracao_Hotelaria__r.PrazoPagamento__c) : null;
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoPVReserva__c);

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();        
        pedido.CardCode = resgate.Administracao_Hotelaria__r.CardCodeSAPFormula__c;
        pedido.Comments = 'Reserva Omnibees de ' + totalNoites + ' diárias';
        pedido.DocDueDate = String.ValueOf(Date.Today().addDays(prazoHotelaria ?? prazoPadrao));
        pedido.TaxDate = resgate.Check_out__c.format('yyyy-MM-dd'); 
        pedido.DocDate = String.ValueOf(Date.Today());
        pedido.NumAtCard = resgate.Name + ' - ' + resgate.Numero_da_reserva__c + ' ' + NUM_AT_CARD_PC;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = formatarControlAccount(String.valueOf(lstAssinaturas[0].SBQQ__Product__r.Control_Account__c));
        pedido.U_Mon_Resgate = resgate.Name;

        String usage;
        if (hotelPool(resgate)) {
            usage = usageHotelPool;
        } else {
            usage = resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL ? usageNoShow : mainUsage;
        }

        Decimal valorTotalResgateRateado = 0;
        Decimal valorBonificacaoDoGestor = 0;

        if (this.valorInicialDaMulta != null && this.valorFinalRetidoDeMulta != null) {
            valorBonificacaoDoGestor = valorInicialDaMulta - valorFinalRetidoDeMulta;
        }

        Boolean noShowPerdaoTotal = noShowPerdaoTotal(resgate);

        // No fluxo de No-Show, ValorComplementoSemMargem__c no resgate contém o valor ORIGINAL
        // do complemento da reserva (antes da revisão), não o valor RETIDO na revisão.
        // Por isso, para o No-Show derivamos o complemento sem margem a partir de valorDeComplementoRetido
        // (que é o complemento retido COM margem, repassado pelo use case).
        // Para fluxos normais (sem no-show), usamos ValorComplementoSemMargem__c normalmente.
        Decimal valorSemComplemento;
        if (this.noShow && this.valorDeComplementoRetido != null && this.valorDeComplementoRetido > 0) {
            Decimal margem = ParametrosReserva__mdt.getInstance('ComplementoReserva')?.Margem__c ?? 0;
            valorSemComplemento = (this.valorDeComplementoRetido / (1 + margem / 100)).setScale(2, RoundingMode.HALF_DOWN);
        } else {
            valorSemComplemento = resgate.ValorComplementoSemMargem__c ?? 0;
        }

        // Item de Complemento
        if (resgate.ValorComplemento__c != null || this.valorDeComplementoRetido > 0) {
            String tipo = this.noShow == true ? 'NoShow Compra' : 'Compra';
            itens.add(montarItemDeComplemento(resgate, tipo, usageComplemento, usageBonificado));
        }

        // Itens dos Ativos
        if (!lstAssinaturas.isEmpty() && !noShowPerdaoTotal) {
            
            for (SBQQ__Subscription__c assinatura : lstAssinaturas) {
    
                List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinatura.get(assinatura.Id);
    
                for (Asset ativo : ativosPorAssinatura) {
    
                    Decimal valorUnitarioDiaria;
                    if (hotelPool(resgate)) {
                        valorUnitarioDiaria = 1.00;
                    } else {
                        if (resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL) {
                            Decimal valorBaseParaRateio = autorizadoGestor ? this.valorFinalRetidoDeMulta - valorSemComplemento : this.valorInicialDaMulta;
                            valorUnitarioDiaria = calcularValorUnitarioNoShowParcial(valorBaseParaRateio, totalDiariasUtilizadas);
                        } else {
                            valorUnitarioDiaria = calcularValorUnitarioDiaria(resgate, valorTotalPagoPeloCliente, ativo.Valor_de_resgate__c);
                        }
                        valorTotalResgateRateado += valorUnitarioDiaria;
                    }
    
                    PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                    item.Quantity = 1;
                    item.FreeText = CONVERSAO;
                    item.Usage = assinatura.AssinaturaBonificada__c || assinatura.SBQQ__Discount__c == 100 ? usageBonificado : usage;
                    item.UnitPrice = valorUnitarioDiaria;
                    item.LineTotal = item.UnitPrice;
                    item.CostingCode = autorizadoGestor ? codeSAP.CompraNoShowCostingCode__c : codeSAP.CompraCostingCode__c;
                    item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
                    item.CostingCode2 = assinatura.SBQQ__Product__r.Categoria_SAP__c;
                    item.U_BookingId = resgate.Name.substringAfter('RGT-');
                    item.U_Mon_Reserva = resgate.Numero_da_reserva__c;
                    item.U_Mon_Resgate = resgate.Name;
                    item.U_TypeId = UM;
                    item.U_AssetCode = ativo.Id;
                    itens.add(item);
                }
            }
        }

        // Item da Aprovação por Gestor
        if (autorizadoGestor) {
            itens.add(montarItemDeBonificacaoDoGestor(resgate, valorBonificacaoDoGestor));
        }
        
        //apenas inclui no ultimo item a diferença
        // se no exemplo a reserva der 1000,00 e o valor somando der 1000,01, o valor vai ser somado negativo 0,01
        // o mesmo acontece se jogar para baixo por se no exemplo der 999,98, o valor somado e posito 0,02

        if (resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL && this.valorInicialDaMulta != null) {
            Decimal valorAlvoRateio = autorizadoGestor ? this.valorFinalRetidoDeMulta - valorSemComplemento : this.valorInicialDaMulta;
            if (valorTotalResgateRateado > 0 && valorAlvoRateio - valorTotalResgateRateado != 0) {
                Integer indexRateio = autorizadoGestor && itens.size() >= 2 ? itens.size() - 2 : itens.size() - 1;
                itens.get(indexRateio).UnitPrice += valorAlvoRateio - valorTotalResgateRateado;
                itens.get(indexRateio).LineTotal = itens.get(indexRateio).UnitPrice;
            }
        } else if (valorTotalResgateRateado > 0) {
            if(resgate.Valor__c - valorSemComplemento - valorTotalResgateRateado != 0) {
                itens.get(itens.size() -1).UnitPrice += resgate.Valor__c - valorSemComplemento - valorTotalResgateRateado;
                itens.get(itens.size() -1).LineTotal = itens.get(itens.size() -1).UnitPrice;
            }
        }

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = usage;
        pedido.TaxExtension = taxExtension;
        pedido.DocumentLines = itens;

        return pedido;
    }

    protected void setarDadosDeNoShow(
        Boolean noShow,
        Boolean autorizadoGestor,
        Decimal valorDeComplementoRetido,
        Decimal valorInicialDaMulta,
        Decimal valorFinalRetidoDeMulta
    ) {
        this.noShow = noShow;
        this.autorizadoGestor = autorizadoGestor;
        this.valorDeComplementoRetido = valorDeComplementoRetido;
        this.valorInicialDaMulta = valorInicialDaMulta;
        this.valorFinalRetidoDeMulta = valorFinalRetidoDeMulta;
    }

    protected Boolean noShowPerdaoTotal(Resgate__c resgate) {
        return autorizadoGestor && resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL;
    }

    private PedidoSAPCallout.ItemPedido montarItemDeComplemento(
        Resgate__c resgate, 
        String tipo, 
        String usageComplemento, 
        String usageBonificado
    ) {

        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.Usage = resgate.QuantidadeParcelasComplemento__c > 0 ? usageComplemento : usageBonificado;
        item.Quantity = 1;
        item.ItemCode = this.produtoComplemento.IdSAP__c;
        item.U_BookingId = resgate.Name.substringAfter('RGT-');
        item.U_TypeId = UM;
        item.CostingCode2 = this.produtoComplemento.Categoria_SAP__c;
        item.U_AssetCode = resgate.Id;
        item.U_Mon_Reserva = resgate.Numero_da_reserva__c;
        item.U_Mon_Resgate = resgate.Name;

        switch on tipo {

            when 'Venda' {
                item.UnitPrice = resgate.ValorComplemento__c;
                item.LineTotal = resgate.ValorComplemento__c;
                item.CostingCode = codeSAP.VendaCostingCode__c;                
            }
            when 'Compra' {
                item.UnitPrice = resgate.ValorComplementoSemMargem__c;
                item.LineTotal = resgate.ValorComplementoSemMargem__c;
                item.CostingCode = autorizadoGestor ? codeSAP.CompraNoShowCostingCode__c : codeSAP.CompraCostingCode__c;
            }
            when 'NoShow Venda' {
                item.UnitPrice = this.valorDeComplementoRetido;
                item.LineTotal = this.valorDeComplementoRetido;
                item.CostingCode = codeSAP.CompraNoShowCostingCode__c;
            }
            when 'NoShow Compra' {
                Decimal valorDeMargem = ParametrosReserva__mdt.getInstance('ComplementoReserva')?.Margem__c ?? 0;
                Decimal valorComplementoRetido = this.valorDeComplementoRetido ?? 0;
                Decimal valorDeComplementoRetidoSemMargem = (valorComplementoRetido / (1 + valorDeMargem/100)).setScale(2, RoundingMode.HALF_DOWN); // O valor retido já leva em consideração a margem. No envio do PC, não devemos considerá-la.
                item.UnitPrice = valorDeComplementoRetidoSemMargem;
                item.LineTotal = valorDeComplementoRetidoSemMargem;
                item.CostingCode = codeSAP.CompraNoShowCostingCode__c;
            }
        }

        return item;
    }

    private PedidoSAPCallout.ItemPedido montarItemDeBonificacaoDoGestor(Resgate__c resgate, Decimal valorBonificacaoDoGestor) {

        String usageNoShowDespesa = String.valueOf(usagesSAP.PedidoDeCompraNoShowDespesa__c.intValue());

        PedidoSAPCallout.ItemPedido itemBonificacaoGestor = new PedidoSAPCallout.ItemPedido();
        itemBonificacaoGestor.Usage = usageNoShowDespesa;
        itemBonificacaoGestor.Quantity = 1;
        itemBonificacaoGestor.UnitPrice = valorBonificacaoDoGestor;
        itemBonificacaoGestor.LineTotal = valorBonificacaoDoGestor;
        itemBonificacaoGestor.CostingCode = '31000003';
        itemBonificacaoGestor.ItemCode = '0000115';
        itemBonificacaoGestor.U_BookingId = resgate.Name.substringAfter('RGT-');
        itemBonificacaoGestor.U_TypeId = UM;
        itemBonificacaoGestor.CostingCode2 = '0011';
        itemBonificacaoGestor.U_AssetCode = caseRepo.obterCasoPerdaoNoShowPorResgateId(resgate.Id)?.Id;
        itemBonificacaoGestor.U_Mon_Reserva = resgate.Numero_da_reserva__c;
        itemBonificacaoGestor.U_Mon_Resgate = resgate.Name;

        return itemBonificacaoGestor;
    }
}
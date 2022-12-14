public class GerarPedidoReservaSAPUseCase {

    List<Resgate__c> resgates;
    AccountRepository contaRepo;
    AssetRepository assetRepo;
    SubscriptionRepository assinaturaRepo;
    ResgateRepository resgateRepo;
    Log log;
    List<Resgate__c> resgatesAAtualizar;

    private PedidoSAPCallout pedidoSAPCallout;
    public static final String COSTING_CODE_VENDA = '11212200';
    public static final String COSTING_CODE_COMPRA = '11212500';
    public static final String CONVERSAO = 'Reserva Omnibees';
    public static final String USAGE_MARCACAO_RESERVA = '28';
    public static final String USAGE_COMPRA = '39';
    public static final String UM = '1';
    public static final String DOC_TYPE = 'I';
    public static final String NUM_AT_CARD = 'Conversão de diárias da Assinatura Nº';

    public GerarPedidoReservaSAPUseCase(List<Resgate__c> resgates) {
        this.resgates = resgates;
        this.log = new Log();
        this.contaRepo = new AccountRepository();
        this.assinaturaRepo = new SubscriptionRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(log);
        this.resgatesAAtualizar = new List<Resgate__c>();
    }

    public void executar() {
        Resgate__c resgateDaIteracao;
        try {
            for(Resgate__c resgate : this.resgates) {
                resgateDaIteracao = resgate;
                gerarPedidosDo(resgate);
            }
            this.log.salvar();

            if(!this.resgatesAAtualizar.isEmpty()) {
                this.resgateRepo.atualizar(this.resgatesAAtualizar);
            }

        } catch (Exception ex) {
            new Log().excecao(ex, resgateDaIteracao);
        }
    }

    private void gerarPedidosDo(Resgate__c resgate) {
        Boolean criouTodosOsPedidos = true;
        Integer AgreementRowNumber = 1;

        Account conta = contaRepo.obterPorId(resgate.Conta__c);
        List<Asset> ativos = assetRepo.obterPorResgates(new List<String>{resgate.id}, new List<String>{AssetPickListsValues.UTILIZADO, AssetPickListsValues.CANCELADO});
        Set<Id> assinaturaIds = obterAssinaturaIds(ativos);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = obterDiariasUtilizadasPorAssinaturaId(ativos);
        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinaturaIdMap.get(assinatura.Id);
            pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVenda(conta, assinatura, resgate, ativosPorAssinatura, AgreementRowNumber));

            this.log.setResgateId(resgate.Id);

            if(!pedido.pedidoCriado()) {
                criouTodosOsPedidos = false;
                break;
            }
            AgreementRowNumber += 1;
        }

        if(!pedido.pedidoCriado()) {
            return;
        }

        // SBQQ__Subscription__c assinaturaComMenorPreco = assinaturas[0]; //Primeira assinatura da lista corresponde a assinatura com plano com menor preço
        // Integer totalDiarias = diariasUtilizadasPorAssinaturaIdMap.get(assinaturaComMenorPreco.Id).size();
        // List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinaturaIdMap.get(assinaturaComMenorPreco.Id);
        //pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompra(assinaturaComMenorPreco, totalDiarias, resgate, ativosPorAssinatura));
        pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoCompra(assinaturas, resgate, diariasUtilizadasPorAssinaturaIdMap));

        this.log.setResgateId(resgate.Id);

        if(!pedido.pedidoCriado()) {
            criouTodosOsPedidos = false;
        }

        if(criouTodosOsPedidos) {
            Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
            resgateAAtualizar.CriadoNoSAP__c = true;
            this.resgatesAAtualizar.add(resgateAAtualizar);
        }
    }


    private static Set<Id> obterAssinaturaIds(List<Asset> ativos) {
        Set<Id> ids = new Set<Id>();
        for(Asset ativo : ativos) {
            Id assinaturaId = ativo.SBQQ__CurrentSubscription__c;
            ids.add(assinaturaId);
        }
        return ids;
    }

    private PedidoSAPCallout.Pedido montarPedidoDeVenda(Account conta, SBQQ__Subscription__c assinatura, Resgate__c resgate, List<Asset> ativosPorAssinatura, Integer AgreementRowNumber) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = conta.Id_SAP__c;
        pedido.SequenceSerial = assinatura.SBQQ__Contract__r.ContractNumber.substringAfter('CF');

        for(Asset ativo : ativosPorAssinatura) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Usage = USAGE_MARCACAO_RESERVA;
            item.Quantity = 1;
            item.UnitPrice = assinatura.SBQQ__NetPrice__c;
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
        taxExtension.MainUsage = USAGE_COMPRA;
        pedido.TaxExtension = taxExtension;

        return montarPedido(assinatura, resgate, pedido, itens);
    }

    private PedidoSAPCallout.Pedido montarPedido(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
        pedido.DocDueDate = String.valueOf(resgate.Check_out__c); 
        pedido.DocDate = String.valueOf(Datetime.now()); 
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c+'. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);

        pedido.DocumentLines = itens;
        return pedido;
    }

    private PedidoSAPCallout.Pedido montarPedidoDeCompra(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate, List<Asset> ativosPorAssinatura) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = resgate.Administracao_Hotelaria__r.Name; 
        pedido.Comments = 'Reserva Omnibees de ' + totalDiarias + ' diárias';

        for(Asset ativo : ativosPorAssinatura) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Quantity = 1;
            item.FreeText = CONVERSAO;
            item.Usage = USAGE_COMPRA;
            item.UnitPrice = valorUnitarioDiaria(resgate, totalDiarias);
            item.LineTotal = item.UnitPrice;
            item.CostingCode = COSTING_CODE_COMPRA;
            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.U_BookingId = resgate.Name.substringAfter('RGT-');
            item.U_TypeId = UM;
            itens.add(item);
        }

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_COMPRA;
        pedido.TaxExtension = taxExtension;

        return montarPedido(assinatura, resgate, pedido, itens);
    }

    private PedidoSAPCallout.Pedido montarPedidoCompra(List<SBQQ__Subscription__c> lstAssinaturas, Resgate__c resgate, Map<Id, List<Asset>> diariasUtilizadasPorAssinatura) {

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
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c+'. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(lstAssinaturas[0].SBQQ__Product__r.Control_Account__c);

        for (SBQQ__Subscription__c assinatura : lstAssinaturas) {
            List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinatura.get(assinatura.Id);

            for (Asset ativo : ativosPorAssinatura) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.Quantity = 1;
                item.FreeText = CONVERSAO;
                item.Usage = USAGE_COMPRA;
                item.UnitPrice = valorUnitarioDiaria(resgate, totalDiarias);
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
        taxExtension.MainUsage = USAGE_COMPRA;
        pedido.TaxExtension = taxExtension;
        pedido.DocumentLines = itens;

        return pedido;
    }

    private Map<Id, List<Asset>> obterDiariasUtilizadasPorAssinaturaId(List<Asset> diariasUtilizadas) {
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

    private Decimal valorUnitarioDiaria(Resgate__c resgate, Integer totalDiarias) {return resgate.Valor__c / totalDiarias;}
}
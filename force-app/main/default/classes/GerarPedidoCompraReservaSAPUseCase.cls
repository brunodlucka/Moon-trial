/**
 * Classe filha utilizada para integração de pedido de compra no SAP. 
 * Autor: Leonardo Barão
 * Data: 17/04/2023
 */
public class GerarPedidoCompraReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    private List<Resgate__c> resgatesAAtualizar;

    public GerarPedidoCompraReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
        this.resgatesAAtualizar = new List<Resgate__c>();
    }

    public override void executar() {
        Resgate__c resgateDaIteracao;
        try {
            for (Resgate__c resgate : this.resgates) {
                resgateDaIteracao = resgate;
                gerarPedidosDo(resgate);
            }
            
            this.log.salvar();

            if (!this.resgatesAAtualizar.isEmpty()) {
                this.resgateRepo.atualizar(this.resgatesAAtualizar);
            }

        } catch (Exception ex) {
            new Log().excecao(ex, resgateDaIteracao);
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
        List<Asset> ativos = assetRepo.obterPorResgates(new List<String>{resgate.id}, new List<String>{AssetPickListsValues.UTILIZADO, AssetPickListsValues.CANCELADO});
        Set<Id> assinaturaIds = obterAssinaturaIds(ativos);

        // se tiver assinatura sem DocEntry, aborta o processo para pedido de compra
        if (assinaturaIds.size() == 0 && ativos.size() > 0) {
            Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = obterDiariasUtilizadasPorAssinaturaId(ativos);
            List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(diariasUtilizadasPorAssinaturaIdMap.keySet());
            PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
    
            pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoCompra(assinaturas, resgate, diariasUtilizadasPorAssinaturaIdMap));
    
            this.log.setResgateId(resgate.Id);

            System.debug('Resgate para criar PC: ' + resgate.Name +  
                         ' DocEntry: ' + pedido.DocEntry);
    
            if (pedido.pedidoCriado()) {
                Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
                resgateAAtualizar.CriadoNoSAP__c = true;
                this.resgatesAAtualizar.add(resgateAAtualizar);
            }
        }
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
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c + '. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(lstAssinaturas[0].SBQQ__Product__r.Control_Account__c);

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
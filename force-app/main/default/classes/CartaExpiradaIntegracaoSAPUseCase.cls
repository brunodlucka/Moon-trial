//Classe responsável por integrar com o SAP os Pedidos de Venda de Cartas de Crédito expiradas.
public class CartaExpiradaIntegracaoSAPUseCase implements Queueable, Database.AllowsCallouts {

    List<Resgate__c> resgatesCriados;
    List<Id> Ids;
    Log log;
    TokenSAP token;
    public PedidoSAPCallout pedidoSAPCallout;

    public CartaExpiradaIntegracaoSAPUseCase(List<Resgate__c> resgatesCriados) {
        this.resgatesCriados = resgatesCriados;
    }

    public CartaExpiradaIntegracaoSAPUseCase(List<Id> Ids) {
        this.Ids = Ids;
        this.log = new Log();
        this.token = new TokenSAP(log);
        this.pedidoSAPCallout = new PedidoSAPCallout(log, token);
    }

    public void executar() {

        List<Id> resgatesIds = new List<Id>();
        
        for(Resgate__c resgate : this.resgatesCriados) {
            if(resgateDeCartaExpirada(resgate)){
                resgatesIds.add(resgate.Id);
            }
        }

        if(resgatesIds.size() > 0) System.enqueueJob(new CartaExpiradaIntegracaoSAPUseCase(resgatesIds));
        
    }

    // method enqueue
    public void execute(QueueableContext context){

        ResgateRepository resgateRepo = new ResgateRepository();
        CartaDeCreditoRepository cartaDeCreditoRepo = new CartaDeCreditoRepository();

        List<Resgate__c> resgatesParaIntegrar = new List<Resgate__c>();
        List<Resgate__c> resgatesParaAtualizar = new List<Resgate__c>();
        List<Carta_de_Credito__c> cartasParaAtualizar = new List<Carta_de_Credito__c>();

        try {
            resgatesParaIntegrar = resgateRepo.obterDadosParaIntegracaoDeCartaExpirada(this.Ids);

            for (Resgate__c resgate : resgatesParaIntegrar) {
                PedidoSAPCallout.Pedido pedidoVenda = criarPedidoVendaSAP(resgate);

                if (pedidoVenda.pedidoCriado()){

                    Carta_de_Credito__c carta = new Carta_de_Credito__c(Id = resgate.CartaDeCredito__c);
                    carta.DocEntryPV__c = pedidoVenda.DocEntry;
                    cartasParaAtualizar.add(carta);

                    Resgate__c resgateParaAtualizar = new Resgate__c(Id = resgate.Id);
                    resgateParaAtualizar.CriadoNoSAP__c = true;
                    resgatesParaAtualizar.add(resgateParaAtualizar);
                }
            }

            if(resgatesParaAtualizar.size() > 0) resgateRepo.atualizar(resgatesParaAtualizar);
            if(cartasParaAtualizar.size() > 0) cartaDeCreditoRepo.atualizar(cartasParaAtualizar); 

        } catch (Exception ex) {
            new Log().excecao(ex);
        }finally{
            log.salvar();
        }
    }

    public PedidoSAPCallout.Pedido criarPedidoVendaSAP(Resgate__c resgate) {
        PedidoSAPCallout.Pedido pedido = montarPedidoVendaSAP(resgate);
        return pedidoSAPCallout.criarPedidoVenda(pedido);
    }

    @TestVisible
    private PedidoSAPCallout.Pedido montarPedidoVendaSAP(Resgate__c resgate) {

        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        String usage = String.valueOf(usagesSAP.PedidoDeVendaCartaExpirada__c.intValue());
        String usageItem = String.valueOf(usagesSAP.PedidoDeVendaItemCartaExpirada__c.intValue());

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.DocType = 'I';
        pedido.BPL_IDAssignedToInvoice = '1';
        pedido.CardCode = resgate.Conta__r.Id_SAP__c;
        pedido.DocDueDate = String.ValueOf(Date.Today());
        pedido.DocDate = String.ValueOf(resgate.CartaDeCredito__r.Data_de_validade__c);
        pedido.NumAtCard = resgate.Name + ' - ' + resgate.CartaDeCredito__r.Name + ' - ' + 'Carta de Crédito Expirada.';
        pedido.U_Mon_Resgate = resgate.Name;
        pedido.ControlAccount = codeSAP.CartaControlAccount__c;

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = usage;
        pedido.TaxExtension = taxExtension;

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>();
        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.Usage = usageItem;
        item.U_TypeId = '1';
        item.CostingCode = codeSAP.VendaCostingCode__c;
        item.AgreementRowNumber = '1';
        item.Quantity = 1;
        item.UnitPrice = resgate.ValorTotalDeCreditoExpirado__c;
        item.LineTotal = item.UnitPrice;
        item.ItemCode = codeSAP.CartaExpiradaItemCode__c;
        item.U_Mon_Resgate = resgate.Name;
        item.CostingCode2 = '';
        item.AgreementNo = '';
        item.U_AssetCode = resgate.CartaDeCredito__c;
        pedido.DocumentLines.add(item);

        return pedido;
    }

    public Boolean resgateDeCartaExpirada(Resgate__c resgate){
        return resgate.CartaDeCredito__c != null && resgate.RecordTypeId == ResgateTipoDeRegistro.REGISTROS_EXPIRADOS && resgate.Status__c == ResgatePickListsValues.CONCLUIDO;
    }
}
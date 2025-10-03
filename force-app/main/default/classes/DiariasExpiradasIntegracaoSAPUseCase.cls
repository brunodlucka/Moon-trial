//Classe responsável por integrar com o SAP os Pedidos de Venda de Diárias expiradas.
public class DiariasExpiradasIntegracaoSAPUseCase implements Queueable, Database.AllowsCallouts {

    List<Resgate__c> resgatesCriados;
    List<Id> Ids;
    Log log;
    TokenSAP token;
    PedidoSAPCallout pedidoSAPCallout;

    public DiariasExpiradasIntegracaoSAPUseCase(List<Resgate__c> resgatesCriados) {
        this.resgatesCriados = resgatesCriados;
    }

    public DiariasExpiradasIntegracaoSAPUseCase(List<Id> Ids) {
        this.Ids = Ids;
        this.log = new Log();
        this.token = new TokenSAP(log);
        this.pedidoSAPCallout = new PedidoSAPCallout(log, token);
    }

    public void executar() {

        List<Id> resgatesIds = new List<Id>();
        
        for(Resgate__c resgate : this.resgatesCriados) {
            if(resgateDeDiariasExpiradas(resgate)){
                resgatesIds.add(resgate.Id);
            }
        }
        if(resgatesIds.size() > 0) System.enqueueJob(new DiariasExpiradasIntegracaoSAPUseCase(resgatesIds));
    }

    // method enqueue
    public void execute(QueueableContext context){

        ResgateRepository resgateRepo = new ResgateRepository();
        AssetRepository diariasRepo = new AssetRepository();

        List<Resgate__c> resgatesParaIntegrar = new List<Resgate__c>();
        List<Resgate__c> resgatesParaAtualizar = new List<Resgate__c>();
        List<Asset> diariasParaAtualizar = new List<Asset>();

        Map<Id, String> resgateDocEntryMap = new Map<Id, String>();

        try {
            resgatesParaIntegrar = resgateRepo.obterDadosParaIntegracaoDeDiariasExpirada(this.Ids);

            List<String> status = new List<String>{AssetPickListsValues.EXPIRADO};
            List<Asset> ativos = diariasRepo.obterPorResgates(this.Ids, status);
            Map<Id, List<Asset>> resgateAtivosMap = new Map<Id, List<Asset>>();

            for (Asset ativo : ativos) {
                if(resgateAtivosMap.containsKey(ativo.Resgate__c)){
                    resgateAtivosMap.get(ativo.Resgate__c).add(ativo);
                }else {
                    resgateAtivosMap.put(ativo.Resgate__c, new List<Asset>{ativo});
                }
            }

            for (Resgate__c resgate : resgatesParaIntegrar) {
                PedidoSAPCallout.Pedido pedidoVenda = criarPedidoVendaSAP(resgate, resgateAtivosMap.get(resgate.Id));

                if (pedidoVenda.pedidoCriado()){

                    resgateDocEntryMap.put(resgate.Id, pedidoVenda.DocEntry);

                    Resgate__c resgateParaAtualizar = new Resgate__c(Id = resgate.Id);
                    resgateParaAtualizar.CriadoNoSAP__c = true;
                    resgatesParaAtualizar.add(resgateParaAtualizar);
                }
            }

            if(!resgateDocEntryMap.isEmpty()){

                for (Asset ativo : ativos) {
                    Asset ativoParaAtualizar = new Asset(Id = ativo.Id);
                    ativoParaAtualizar.DocEntry__c = resgateDocEntryMap.get(ativo.Resgate__c);
                    diariasParaAtualizar.add(ativoParaAtualizar);
                }

                if(resgatesParaAtualizar.size() > 0) resgateRepo.atualizar(resgatesParaAtualizar);
                if(diariasParaAtualizar.size() > 0) diariasRepo.atualizar(diariasParaAtualizar);
            }

           

        } catch (Exception ex) {
            new Log().excecao(ex);
        }finally{
            log.salvar();
        }


    }

    public PedidoSAPCallout.Pedido criarPedidoVendaSAP(Resgate__c resgate, List<Asset> ativos) {

        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        String usage = String.valueOf(usagesSAP.PedidoDeVendaDiariasExpiradas__c.intValue());
        String usageBonificacao = String.valueOf(usagesSAP.PedidoDeVendaBonificacaoExpirada__c.intValue());

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.DocType = 'I';
        pedido.BPL_IDAssignedToInvoice = '1';
        pedido.CardCode = resgate.Conta__r.Id_SAP__c;
        pedido.DocDueDate = String.ValueOf(Date.Today());
        pedido.NumAtCard = resgate.Name + ' - ' + 'Diárias Expiradas.';
        pedido.U_Mon_Resgate = resgate.Name;

        Date biggestDate = null;
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = usage;
        pedido.TaxExtension = taxExtension;

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>();

        for (Asset ativo : ativos) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Usage = ativo.SBQQ__CurrentSubscription__r.AssinaturaBonificada__c ? usageBonificacao : usage;
            item.U_TypeId = '1';
            item.CostingCode = codeSAP.VendaCostingCode__c;
            item.AgreementRowNumber = '1';
            item.Quantity = 1;
            item.UnitPrice = ativo.Preco_liquido__c;
            item.LineTotal = item.UnitPrice;
            item.ItemCode = codeSAP.DiariaExpiradaItemCode__c;
            item.CostingCode2 = ativo.Product2.Categoria_SAP__c;
            item.U_Mon_Resgate = resgate.Name;
            item.AgreementNo = '';
            item.U_AssetCode = ativo.Id;
            pedido.DocumentLines.add(item);
            if(
                ativo.Data_Validade_Fim__c != null && 
                (biggestDate == null || ativo.Data_Validade_Fim__c > biggestDate)
            ){
                biggestDate = ativo.Data_Validade_Fim__c;
            }
        }
        pedido.DocDate = String.ValueOf(biggestDate);

        return pedidoSAPCallout.criarPedidoVenda(pedido);
    }

    public Boolean resgateDeDiariasExpiradas(Resgate__c resgate){
        return resgate.CartaDeCredito__c == null && resgate.RecordTypeId == ResgateTipoDeRegistro.REGISTROS_EXPIRADOS && resgate.Status__c == ResgatePickListsValues.CONCLUIDO 
            && resgate.ValorTotalAtivosExpirados__c > 0;
    }
}
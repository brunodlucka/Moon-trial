public class GerarPedidoCompraRessarcimentoSAP extends GerarPedidoSAPAbstract {
    public GerarPedidoCompraRessarcimentoSAP(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        Resgate__c resgateDaIteracao;

        try {
            this.diariasUtilizadas = this.assetRepo.obterPorResgates(getResgatesIds(), new List<String>{AssetPickListsValues.CONVERTIDO});
            this.diariasUtilizadasPorResgateMap = obterDiariasUtilizadasPorResgate();
            this.itensDeResgate = this.itemResgateRepo.obterPorResgates(getResgatesIds());
            this.itensPorResgateMap = obterItensPorResgate();
            this.assinaturasPorIdMap = new Map<Id, SBQQ__Subscription__c>(this.subscriptionRepo.obterPorId(getAssinaturasIds()));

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
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);

        if (diariasUtilizadasPorAssinaturaMap.size() > 0) {
            PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraRessarcimento(resgate, diariasUtilizadas));

            this.log.setResgateId(resgate.Id);
    
            System.debug('Resgate de ressarcimento para criar PC: ' + resgate.Name +  
                         ' DocEntry: ' + pedido.DocEntry);
    
            if (pedido.pedidoCriado()) {
                Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
                resgateAAtualizar.CriadoNoSAP__c = true;
                this.resgatesAAtualizar.add(resgateAAtualizar);
            }
        }
    }
}
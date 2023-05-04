/**
 * Classe filha utilizada para integração de pedido de compra no SAP. 
 * Autor: Leonardo Barão
 * Data: 17/04/2023
 */
public class GerarPedidoCompraReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    public GerarPedidoCompraReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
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
}
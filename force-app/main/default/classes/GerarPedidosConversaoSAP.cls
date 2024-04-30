public class GerarPedidosConversaoSAP extends GerarPedidoSAPAbstract {
    public GerarPedidosConversaoSAP(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        Resgate__c resgateDaIteracao;

        try {
            this.diariasUtilizadas = this.assetRepo.obterPorResgates(getResgatesIds(), new List<String> { AssetPickListsValues.EM_CONVERSAO });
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

            if (!this.ativosAAtualizar.isEmpty()) {
                this.assetRepo.atualizar(this.ativosAAtualizar);
            }
        } catch (Exception ex) {
            new Log().excecao(ex, resgateDaIteracao);
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
        Boolean criouTodosOsPedidos = true;
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Set<Id> assinaturaIdsPV = obterAssinaturaIdsParaGerarPV(diariasUtilizadas);
        Set<Id> assinaturaIdsPC = obterAssinaturaIdsParaGerarPC(diariasUtilizadas);
        Map<Id, Asset> mapAtivosAtualizados = new Map<Id, Asset>();
        
        for (Id assinaturaId : assinaturaIdsPV) {
            SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
            Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
            List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

            PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaConversao(assinatura, totalDiarias, resgate));

            if (!pedido.pedidoCriado()) {
                criouTodosOsPedidos = false;
            }

            this.log.setResgateId(resgate.Id);

            System.debug('Resgate de conversão para criar PV: ' + resgate.Name + 
                         ' Assinatura: ' + assinatura.Name + 
                         ' DocEntry: ' + pedido.DocEntry);

            for (Asset ativo : diariasUtilizadasDaAssinatura) {
                Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                ativoAAtualizar.DocEntry__c = pedido.DocEntry;
                mapAtivosAtualizados.put(ativo.Id, ativoAAtualizar);
            }                             
        }

        if (criouTodosOsPedidos && diariasUtilizadasPorAssinaturaMap.size() > 0) {
            for (Id assinaturaId : assinaturaIdsPC) {
                SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
                Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
                List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

                PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraConversao(assinatura, totalDiarias, resgate));

                if (!pedido.pedidoCriado()) {
                    criouTodosOsPedidos = false;
                }

                this.log.setResgateId(resgate.Id);
        
                System.debug('Resgate de conversão para criar PC: ' + resgate.Name + 
                                ' Assinatura: ' + assinatura.Name + 
                                ' DocEntry: ' + pedido.DocEntry);
        
                for (Asset ativo : diariasUtilizadasDaAssinatura) {
                    if (mapAtivosAtualizados.get(ativo.Id) != null) {
                        mapAtivosAtualizados.get(ativo.Id).DocEntry_PC__c = pedido.DocEntry;
                        continue;
                    }

                    Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                    ativoAAtualizar.DocEntry_PC__c = pedido.DocEntry;
                    mapAtivosAtualizados.put(ativoAAtualizar.Id, ativoAAtualizar);
                }
            }
        }

        for (Asset ativoAAtualizar : mapAtivosAtualizados.values()) {
            ativoAAtualizar.Status = AssetPickListsValues.CONVERTIDO;
            ativoAAtualizar.Data_de_Utilizacao__c = Date.today();
            this.ativosAAtualizar.add(ativoAAtualizar);
        }

        Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
        resgateAAtualizar.CriadoNoSAP__c = criouTodosOsPedidos;
        this.resgatesAAtualizar.add(resgateAAtualizar);
    }
}
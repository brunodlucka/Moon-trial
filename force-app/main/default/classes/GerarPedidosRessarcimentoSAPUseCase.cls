public class GerarPedidosRessarcimentoSAPUseCase extends GerarPedidoSAPAbstract implements Queueable, Database.AllowsCallouts {
    private Map<Id, Resgate__c> oldRecordMap;

    public GerarPedidosRessarcimentoSAPUseCase(List<Resgate__c> resgates, Map<Id, Resgate__c> oldRecordMap) {
        super(resgates);
        this.oldRecordMap = oldRecordMap;
    }

    public GerarPedidosRessarcimentoSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        List<Resgate__c> resgates = new List<Resgate__c>();

        for (Resgate__c resgate : this.resgates) {
            if (concluiuResgate(resgate, this.oldRecordMap)) {
                resgates.add(resgate);
            }
        }

        if (!resgates.isEmpty()) {
            System.enqueueJob(new GerarPedidosRessarcimentoSAPUseCase(resgates));
        }
    }

    private Boolean concluiuResgate(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CONCLUIDO &&
            resgate.Status__c == ResgatePickListsValues.CONCLUIDO && 
            resgate.RecordTypeId == ResgateTipoDeRegistro.RESSARCIMENTO;
    }

    // method enqueue
    public void execute(QueueableContext context) {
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
        
        for (Id assinaturaId : assinaturaIdsPV) {
            SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
            Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
            List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

            PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaRessarcimento(assinatura, diariasUtilizadasDaAssinatura, resgate));

            if (!pedido.pedidoCriado()) {
                criouTodosOsPedidos = false;
            }

            this.log.setResgateId(resgate.Id);

            System.debug('Resgate de ressarcimento para criar PV: ' + resgate.Name + 
                         ' Assinatura: ' + assinatura.Name + 
                         ' DocEntry: ' + pedido.DocEntry);

            for (Asset ativo : diariasUtilizadasDaAssinatura) {
                Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                ativoAAtualizar.DocEntry__c = pedido.DocEntry;
                this.ativosAAtualizar.add(ativoAAtualizar);
            }                         
        }

        if (criouTodosOsPedidos && diariasUtilizadasPorAssinaturaMap.size() > 0) {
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
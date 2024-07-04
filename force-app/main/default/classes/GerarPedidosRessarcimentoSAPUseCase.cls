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

    public void executarAutomatico() {
        if (!this.resgates.isEmpty()) {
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
        try {
            this.diariasUtilizadas = this.assetRepo.obterPorResgates(getResgatesIds(), new List<String> { AssetPickListsValues.CONVERTIDO });

            if (this.diariasUtilizadas.isEmpty()) { throw new GenericException('Resgate de ressarcimento não possui diárias vinculadas para realizar integração.'); }

            this.diariasUtilizadasPorResgateMap = obterDiariasUtilizadasPorResgate();
            this.itensDeResgate = this.itemResgateRepo.obterPorResgates(getResgatesIds());
            this.itensPorResgateMap = obterItensPorResgate();
            this.assinaturasPorIdMap = new Map<Id, SBQQ__Subscription__c>(this.subscriptionRepo.obterPorId(getAssinaturasIds()));

            List<Log__c> logsGerados = new List<Log__c>();

            for (Resgate__c resgate : this.resgates) {
                this.log.logs.clear();

                // se o resgate do loop não possui diárias vinculadas, pula pra próxima
                if (!this.diariasUtilizadasPorResgateMap.containsKey(resgate.Id)) { continue; }

                try {
                    gerarPedidosDo(resgate);
                } catch (Exception ex) {
                    this.log.excecaoSemSalvar(ex);
                } finally {
                    this.log.setContaId(resgate.Conta__c);
                    this.log.setResgateId(resgate.Id);    
                    logsGerados.addAll(this.log.logs); 
                }
            }

            this.log.logs = logsGerados;
            this.log.salvar();

            if (!this.resgatesAAtualizar.isEmpty()) {
                this.resgateRepo.atualizar(this.resgatesAAtualizar);
            }

            if (!this.ativosAAtualizar.isEmpty()) {
                this.assetRepo.atualizar(this.ativosAAtualizar);
            }
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
        Boolean criouTodosOsPedidos = true;
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Set<Id> assinaturaIdsPV = obterAssinaturaIdsParaGerarPV(diariasUtilizadas);
        Map<Id, Asset> mapAtivosAtualizados = new Map<Id, Asset>();
        
        for (Id assinaturaId : assinaturaIdsPV) {
            SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
            Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
            List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

            PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaRessarcimento(assinatura, diariasUtilizadasDaAssinatura, resgate));

            if (!pedido.pedidoCriado()) {
                criouTodosOsPedidos = false;
            }

            System.debug('Resgate de ressarcimento para criar PV: ' + resgate.Name + 
                         ' Assinatura: ' + assinatura.Name + 
                         ' DocEntry: ' + pedido.DocEntry);

            for (Asset ativo : diariasUtilizadasDaAssinatura) {
                Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                ativoAAtualizar.DocEntry__c = pedido.DocEntry;
                mapAtivosAtualizados.put(ativo.Id, ativoAAtualizar);
            }                         
        }

        if (criouTodosOsPedidos && !diariasUtilizadas.isEmpty()) {
            List<Asset> diariasUtilizadasSemDocEntryPC = new List<Asset>();

            for (Asset ativoUtilizado : diariasUtilizadas) {
                if (String.isEmpty(ativoUtilizado.DocEntry_PC__c)) {
                    diariasUtilizadasSemDocEntryPC.add(ativoUtilizado);
                }
            }

            if (!diariasUtilizadasSemDocEntryPC.isEmpty()) {
                PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraRessarcimento(resgate, diariasUtilizadasSemDocEntryPC));
        
                System.debug('Resgate de ressarcimento para criar PC: ' + resgate.Name +  
                             ' DocEntry: ' + pedido.DocEntry);

                for (Asset ativoPC : diariasUtilizadasSemDocEntryPC) {
                    if (mapAtivosAtualizados.get(ativoPC.Id) != null) {
                        mapAtivosAtualizados.get(ativoPC.Id).DocEntry_PC__c = pedido.DocEntry;
                        continue;
                    }

                    Asset ativoAAtualizar = new Asset(Id = ativoPC.Id);
                    ativoAAtualizar.DocEntry_PC__c = pedido.DocEntry;
                    mapAtivosAtualizados.put(ativoAAtualizar.Id, ativoAAtualizar);
                }                             
            }
        }

        if (!mapAtivosAtualizados.isEmpty()) {
            this.ativosAAtualizar.addAll(mapAtivosAtualizados.values());
        }

        Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
        resgateAAtualizar.CriadoNoSAP__c = true;
        this.resgatesAAtualizar.add(resgateAAtualizar);
    }
}
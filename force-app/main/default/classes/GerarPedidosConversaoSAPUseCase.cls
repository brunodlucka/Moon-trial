public class GerarPedidosConversaoSAPUseCase extends GerarPedidoSAPAbstract implements Queueable, Database.AllowsCallouts  {
    private Map<Id, Resgate__c> oldRecordMap;
    Map<Id, List<Asset>> mapAtivosPV = new Map<Id, List<Asset>>();
    Map<Id, List<Asset>> mapAtivosPC = new Map<Id, List<Asset>>();

    public GerarPedidosConversaoSAPUseCase(List<Resgate__c> resgates, Map<Id, Resgate__c> oldRecordMap) {
        super(resgates);
        this.oldRecordMap = oldRecordMap;
    }

    public GerarPedidosConversaoSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        List<Id> resgateIds = new List<Id>();

        for (Resgate__c resgate : this.resgates) {
            if (concluiuResgate(resgate, this.oldRecordMap)) {
                resgateIds.add(resgate.Id);
            }
        }

        if (!resgateIds.isEmpty()) {
            List<Resgate__c> resgates = this.resgateRepo.obterPorIds(resgateIds);
            System.enqueueJob(new GerarPedidosConversaoSAPUseCase(resgates));
        }
    }

    public void executarAutomatico() {
        if (!this.resgates.isEmpty()) {
            System.enqueueJob(new GerarPedidosConversaoSAPUseCase(resgates));
        }
    }

    private Boolean concluiuResgate(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CONCLUIDO &&
            resgate.Status__c == ResgatePickListsValues.CONCLUIDO && 
            resgate.RecordTypeId == ResgateTipoDeRegistro.CONVERSAO;
    }

    // method enqueue
    public void execute(QueueableContext context) {
        try {
            this.diariasUtilizadas = this.assetRepo.obterPorResgates(getResgatesIds(), new List<String> { AssetPickListsValues.EM_CONVERSAO });

            if (this.diariasUtilizadas.isEmpty()) { throw new GenericException('Resgate de conversão de diárias não possui diárias vinculadas para realizar integração.'); }
            
            this.diariasUtilizadasPorResgateMap = obterDiariasUtilizadasPorResgate();
            this.assinaturasPorIdMap = new Map<Id, SBQQ__Subscription__c>(this.subscriptionRepo.obterPorId(getAssinaturasIds()));

            List<Log__c> logsGerados = new List<Log__c>();

            for (Resgate__c resgate : this.resgates) {
                this.log.logs.clear();

                // se o resgate do loop não possui diárias vinculadas, pula pra próxima
                if (!this.diariasUtilizadasPorResgateMap.containsKey(resgate.Id)) { continue; }

                try {
                    gerarPedidosDo(resgate);
                } catch (Exception ex) {
                    System.debug('ex.getMessage() ---> ' + ex.getMessage());
                    System.debug('ex.getStackTraceString() ---> ' + ex.getStackTraceString());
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

        String docEntryPV;
        String docEntryPC;

        Boolean ocorreuFalhaPC = false;
        Boolean ocorreuFalhaPV = false;

        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Map<Id, Asset> mapAtivosAtualizados = new Map<Id, Asset>();

        Integer totalDiarias = diariasUtilizadas.size();
        SBQQ__Subscription__c Assinatura = this.assinaturasPorIdMap.values()[0];
        String cardCodeConta = resgate.Conta__r.Id_SAP_txt__c ?? resgate.Conta__r.Id_SAP__c;
        String cardCodePC = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();
        DateTime dataEncerramentoCaso = this.caseRepo.obterDataDeEncerramentoDoCaso(resgate.Caso__c);
        String dataEncerramentoCasoFormatada = dataEncerramentoCaso != null ? dataEncerramentoCaso.format('yyyy-MM-dd') : null;

        preencherMapsDeAtivos(diariasUtilizadasPorAssinaturaMap);

        try {

            if (!mapAtivosPC.isEmpty()) {

                PedidoSAPCallout.Pedido pedidoCompra = obterPedidoJaCriado('/PurchaseOrders?', resgate.Name, cardCodePC);
                
                if (pedidoCompra == null)
                    pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraConversao(assinatura, totalDiarias, resgate, mapAtivosPC, dataEncerramentoCasoFormatada));
                    
                if (pedidoCompra.pedidoCriado()) docEntryPC = pedidoCompra.DocEntry;
                else ocorreuFalhaPC = true;
            }

        } catch (Exception ex) {
            
            System.debug('ex.getMessage() ---> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() ---> ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
            ocorreuFalhaPC = true;
        }

        try {

            if (!mapAtivosPV.isEmpty()) {
                PedidoSAPCallout.Pedido pedidoVenda = obterPedidoJaCriado('/Orders?', resgate.Name, cardCodeConta);

                if (pedidoVenda == null)
                    pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaConversao(assinatura, totalDiarias, resgate, mapAtivosPV, dataEncerramentoCasoFormatada));

                if (pedidoVenda.pedidoCriado()) docEntryPV = pedidoVenda.DocEntry;
                else ocorreuFalhaPV = true;
            }

        } catch (Exception ex) {
            
            System.debug('ex.getMessage() ---> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() ---> ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
            ocorreuFalhaPV = true;
        }

        for (Asset ativo : diariasUtilizadas) {
            if (String.isEmpty(ativo.DocEntry__c) && String.isNotEmpty(docEntryPV)) {
                ativo.DocEntry__c = docEntryPV;
                ativo.Status = AssetPickListsValues.CONVERTIDO;
                ativo.Data_de_Utilizacao__c = Date.today();
            }
            if (String.isEmpty(ativo.DocEntry_PC__c) && String.isNotEmpty(docEntryPC)) {
                ativo.DocEntry_PC__c = docEntryPC;
                ativo.Status = AssetPickListsValues.CONVERTIDO;
                ativo.Data_de_Utilizacao__c = Date.today();
            }

            this.ativosAAtualizar.add(ativo);
        }

        Resgate__c resgateAAtualizar = new Resgate__c(
            Id = resgate.Id,
            CriadoNoSAP__c = !ocorreuFalhaPV && !ocorreuFalhaPC
        );

        this.resgatesAAtualizar.add(resgateAAtualizar);
    }

    private void preencherMapsDeAtivos(Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap) {
        for (Id subId : diariasUtilizadasPorAssinaturaMap.keySet()) {
            List<Asset> ativosDoMap = diariasUtilizadasPorAssinaturaMap.get(subId);
            
            List<Asset> ativosPV = new List<Asset>();
            List<Asset> ativosPC = new List<Asset>();

            for (Asset ativo : ativosDoMap) {
                if (ativo.DocEntry__c == null) ativosPV.add(ativo);
                if (ativo.DocEntry_PC__c == null) ativosPC.add(ativo);
            }

            if (!ativosPV.isEmpty()) mapAtivosPV.put(subId, ativosPV);
            if (!ativosPC.isEmpty()) mapAtivosPC.put(subId, ativosPC);
        }
    }
}
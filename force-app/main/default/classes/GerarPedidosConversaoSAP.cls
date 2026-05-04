public class GerarPedidosConversaoSAP extends GerarPedidoSAPAbstract {
<<<<<<< HEAD

    Map<Id, List<Asset>> mapAtivosPV = new Map<Id, List<Asset>>();
    Map<Id, List<Asset>> mapAtivosPC = new Map<Id, List<Asset>>();

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
<<<<<<< HEAD
        String docEntryPV;
        String docEntryPC;

        Boolean ocorreuFalhaPC = false;
        Boolean ocorreuFalhaPV = false;

        Boolean criouTodosOsPedidos = true;
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Map<Id, Asset> mapAtivosAtualizados = new Map<Id, Asset>();

        Integer totalDiarias = diariasUtilizadas.size();
        SBQQ__Subscription__c Assinatura = this.assinaturasPorIdMap.values()[0];
        String cardCodeConta = resgate.Conta__r.Id_SAP_txt__c ?? resgate.Conta__r.Id_SAP__c;
        String cardCodePC = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();

        preencherMapsDeAtivos(diariasUtilizadasPorAssinaturaMap);

        try {

            if (!mapAtivosPC.isEmpty()) {

                PedidoSAPCallout.Pedido pedidoCompra = obterPedidoJaCriado('/PurchaseOrders?', resgate.Name, cardCodePC);
                
                if (pedidoCompra == null)
                    pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraConversao(assinatura, totalDiarias, resgate, mapAtivosPC));
                    
                if (pedidoCompra.pedidoCriado()) docEntryPC = pedidoCompra.DocEntry;
                else ocorreuFalhaPC = true;
            }

        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
            ocorreuFalhaPC = true;
        }

        try {

            if (!mapAtivosPV.isEmpty()) {
                PedidoSAPCallout.Pedido pedidoVenda = obterPedidoJaCriado('/Orders?', resgate.Name, cardCodeConta);

                if (pedidoVenda == null)
                    pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaConversao(assinatura, totalDiarias, resgate, mapAtivosPV));

                if (pedidoVenda.pedidoCriado()) docEntryPV = pedidoVenda.DocEntry;
                else ocorreuFalhaPV = true;
            }

        } catch (Exception ex) { 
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
=======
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
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
}
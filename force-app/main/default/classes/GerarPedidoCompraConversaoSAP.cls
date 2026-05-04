public class GerarPedidoCompraConversaoSAP extends GerarPedidoSAPAbstract {
<<<<<<< HEAD

    Map<Id, List<Asset>> mapAtivosPC = new Map<Id, List<Asset>>();

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public GerarPedidoCompraConversaoSAP(List<Resgate__c> resgates) {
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

            if (!this.ativosAAtualizar.isEmpty()) {
                this.assetRepo.atualizar(this.ativosAAtualizar);
            }
        } catch (Exception ex) {
            new Log().excecao(ex, resgateDaIteracao);
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
<<<<<<< HEAD

        String docEntryPC;
        Boolean ocorreuFalhaPC = false;

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Set<Id> assinaturaIdsPC = obterAssinaturaIdsParaGerarPC(diariasUtilizadas);

<<<<<<< HEAD
        Integer totalDiarias = diariasUtilizadas.size();
        SBQQ__Subscription__c Assinatura = this.assinaturasPorIdMap.values()[0];
        String cardCodePC = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();

        preencherMapDeAtivos(diariasUtilizadasPorAssinaturaMap);

        if (!mapAtivosPC.isEmpty()) {

            PedidoSAPCallout.Pedido pedidoCompra = obterPedidoJaCriado('/PurchaseOrders?', resgate.Name, cardCodePC);
            
            if (pedidoCompra == null)
                pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraConversao(assinatura, totalDiarias, resgate, mapAtivosPC));
                
            if (pedidoCompra.pedidoCriado()) docEntryPC = pedidoCompra.DocEntry;
            else ocorreuFalhaPC = true;
        }

        for (Asset ativo : diariasUtilizadas) {

            if (String.isEmpty(ativo.DocEntry_PC__c) && String.isNotEmpty(docEntryPC)) {
                ativo.DocEntry_PC__c = docEntryPC;
                ativo.Status = AssetPickListsValues.CONVERTIDO;
                ativo.Data_de_Utilizacao__c = Date.today();
            }

            this.ativosAAtualizar.add(ativo);
        }

    }

    private void preencherMapDeAtivos(Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap) {
        for (Id subId : diariasUtilizadasPorAssinaturaMap.keySet()) {
            List<Asset> ativosDoMap = diariasUtilizadasPorAssinaturaMap.get(subId);
            
            List<Asset> ativosPC = new List<Asset>();

            for (Asset ativo : ativosDoMap) {
                if (ativo.DocEntry_PC__c == null) ativosPC.add(ativo);
            }

            if (!ativosPC.isEmpty()) mapAtivosPC.put(subId, ativosPC);
=======
        if (diariasUtilizadasPorAssinaturaMap.size() > 0) {
            for (Id assinaturaId : assinaturaIdsPC) {
                SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
                Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
                List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

                PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraConversao(assinatura, totalDiarias, resgate));

                this.log.setResgateId(resgate.Id);
        
                System.debug('Resgate de conversão para criar PC: ' + resgate.Name + 
                                ' Assinatura: ' + assinatura.Name + 
                                ' DocEntry: ' + pedido.DocEntry);
        
                for (Asset ativo : diariasUtilizadasDaAssinatura) {
                    Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                    ativoAAtualizar.DocEntry_PC__c = pedido.DocEntry;
                    ativoAAtualizar.Status = AssetPickListsValues.CONVERTIDO;
                    ativoAAtualizar.Data_de_Utilizacao__c = Date.today();
                    this.ativosAAtualizar.add(ativoAAtualizar);
                }
            }
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        }
    }
}
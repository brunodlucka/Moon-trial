public class GerarPedidoVendaConversaoSAP extends GerarPedidoSAPAbstract {
<<<<<<< HEAD

    Map<Id, List<Asset>> mapAtivosPV = new Map<Id, List<Asset>>();

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public GerarPedidoVendaConversaoSAP(List<Resgate__c> resgates) {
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

        String docEntryPV;
        Boolean ocorreuFalhaPV = false;

        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Set<Id> assinaturaIdsPV = obterAssinaturaIdsParaGerarPV(diariasUtilizadas);

        Integer totalDiarias = diariasUtilizadas.size();
        SBQQ__Subscription__c Assinatura = this.assinaturasPorIdMap.values()[0];
        String cardCodeConta = resgate.Conta__r.Id_SAP_txt__c ?? resgate.Conta__r.Id_SAP__c;

        preencherMapDeAtivos(diariasUtilizadasPorAssinaturaMap);

        if (!mapAtivosPV.isEmpty()) {
            PedidoSAPCallout.Pedido pedidoVenda = obterPedidoJaCriado('/Orders?', resgate.Name, cardCodeConta);

            if (pedidoVenda == null)
                pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaConversao(assinatura, totalDiarias, resgate, mapAtivosPV));

            if (pedidoVenda.pedidoCriado()) docEntryPV = pedidoVenda.DocEntry;
            else ocorreuFalhaPV = true;
        }

        if(!ocorreuFalhaPV){
            for (Asset ativo : diariasUtilizadas) {
                if (String.isEmpty(ativo.DocEntry__c) && String.isNotEmpty(docEntryPV)) {
                    ativo.DocEntry__c = docEntryPV;
                    ativo.Status = AssetPickListsValues.CONVERTIDO;
                    ativo.Data_de_Utilizacao__c = Date.today();
                }
                this.ativosAAtualizar.add(ativo);
            }
        }

    }

    private void preencherMapDeAtivos(Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap) {
        for (Id subId : diariasUtilizadasPorAssinaturaMap.keySet()) {
            List<Asset> ativosDoMap = diariasUtilizadasPorAssinaturaMap.get(subId);
            
            List<Asset> ativosPV = new List<Asset>();

            for (Asset ativo : ativosDoMap) {
                if (ativo.DocEntry__c == null) ativosPV.add(ativo);
            }

            if (!ativosPV.isEmpty()) mapAtivosPV.put(subId, ativosPV);
=======
        List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
        Set<Id> assinaturaIdsPV = obterAssinaturaIdsParaGerarPV(diariasUtilizadas);
        
        for (Id assinaturaId : assinaturaIdsPV) {
            SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
            Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();
            List<Asset> diariasUtilizadasDaAssinatura = diariasUtilizadasPorAssinaturaMap.get(assinaturaId);

            PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaConversao(assinatura, totalDiarias, resgate));

            this.log.setResgateId(resgate.Id);

            System.debug('Resgate de conversão para criar PV: ' + resgate.Name + 
                         ' Assinatura: ' + assinatura.Name + 
                         ' DocEntry: ' + pedido.DocEntry);

            for (Asset ativo : diariasUtilizadasDaAssinatura) {
                Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                ativoAAtualizar.DocEntry__c = pedido.DocEntry;
                ativoAAtualizar.Status = AssetPickListsValues.CONVERTIDO;
                ativoAAtualizar.Data_de_Utilizacao__c = Date.today();
                this.ativosAAtualizar.add(ativoAAtualizar);
            }                         
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        }
    }
}
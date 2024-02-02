public class GerarPedidoReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    public GerarPedidoReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        Resgate__c resgateDaIteracao;
        try {
            for (Resgate__c resgate : this.resgates) {
                resgateDaIteracao = resgate;
                gerarPedidosDo(resgate);
            }

            if (!this.resgatesAAtualizar.isEmpty()) {
                this.resgateRepo.atualizar(this.resgatesAAtualizar);
            }
            if (!this.ativosAAtualizar.isEmpty()) {
                this.assetRepo.atualizar(this.ativosAAtualizar);
            }
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.salvar();
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
       try {
        Boolean criouTodosOsPedidos = true;
        Integer AgreementRowNumber = 1;

        Account conta = contaRepo.obterPorId(resgate.Conta__c);
        List<Asset> ativos = assetRepo.obterPorResgates(new List<String>{resgate.id}, new List<String>{AssetPickListsValues.UTILIZADO, AssetPickListsValues.CANCELADO});
        Set<Id> assinaturaIds = obterAssinaturaIds(ativos);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = obterDiariasUtilizadasPorAssinaturaId(ativos);
        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();

        for (SBQQ__Subscription__c assinatura : assinaturas) {
            List<Asset> ativosPorAssinatura = diariasUtilizadasPorAssinaturaIdMap.get(assinatura.Id);
            pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVenda(conta, assinatura, resgate, ativosPorAssinatura, AgreementRowNumber));

            if (!pedido.pedidoCriado()) {
                criouTodosOsPedidos = false;
            }

            this.log.setResgateId(resgate.Id);

            System.debug('Resgate para criar PV: ' + resgate.Name + 
                         ' Assinatura: ' + assinatura.Name + 
                         ' DocEntry: ' + pedido.DocEntry);

            for (Asset ativo : ativosPorAssinatura) {
                Asset ativoAAtualizar = new Asset(Id = ativo.Id);
                ativoAAtualizar.DocEntry__c = pedido.DocEntry;
                this.ativosAAtualizar.add(ativoAAtualizar);
            }

            AgreementRowNumber += 1;
        }

        if (criouTodosOsPedidos && diariasUtilizadasPorAssinaturaIdMap.size() > 0) {
            assinaturas = assinaturaRepo.obterPorId(diariasUtilizadasPorAssinaturaIdMap.keySet());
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
       } catch (Exception ex) {
        this.log.excecaoSemSalvar(ex);
    } finally {
        this.log.setContaId(resgate?.Conta__c);
        this.log.setResgateId(resgate?.Id);
        this.log.salvar();
    }
    }
}
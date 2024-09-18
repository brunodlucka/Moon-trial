public class GerarPedidoReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    public GerarPedidoReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
    }

    public override void executar() {
        // Forçar execução de 1 resgate por transação
        Resgate__c resgate = this.resgates[0];

        try {
            if (resgate.ValorComplemento__c != null) {
                String produtoDinamico = resgate.QuantidadeParcelasComplemento__c > 0 ? 'COMPLEMENTO_RESERVA' : 'COMPLEMENTO_BONIFICADO';
                this.produtoComplemento = this.productRepo.obterPorProductCode(produtoDinamico);
            }

            gerarPedidosDo(resgate);
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(resgate.Conta__c);
            this.log.setResgateId(resgate.Id);    
            this.log.salvar();
        }

        if (!this.resgatesAAtualizar.isEmpty()) {
            this.resgateRepo.atualizar(this.resgatesAAtualizar);
        }
        if (!this.ativosAAtualizar.isEmpty()) {
            this.assetRepo.atualizar(this.ativosAAtualizar);
        }
    }

    protected override void gerarPedidosDo(Resgate__c resgate) {
        Account conta = contaRepo.obterPorId(resgate.Conta__c);
        List<Asset> ativos = assetRepo.obterPorResgates(new List<String>{resgate.id}, new List<String>{AssetPickListsValues.UTILIZADO, AssetPickListsValues.CANCELADO});
        Set<Id> assinaturaIds = obterAssinaturaIds(ativos);
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = obterDiariasUtilizadasPorAssinaturaId(ativos);
        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);

        PedidoSAPCallout.Pedido pedidoVenda = new PedidoSAPCallout.Pedido();
        PedidoSAPCallout.Pedido pedidoCompra = new PedidoSAPCallout.Pedido();

        if (diariasUtilizadasPorAssinaturaIdMap.size() > 0) {
            // CRIAÇÃO DE UM UNICO PEDIDO DE VENDA PARA A RESERVA (DIARIAS RELACIONADAS + COMPLEMENTO)
            pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVenda(conta, assinaturas, resgate, diariasUtilizadasPorAssinaturaIdMap));

            if (pedidoVenda.pedidoCriado()) {
                if (resgate.ValorComplemento__c != null) inserirRetornoPedidoComplementoSAP(pedidoVenda, resgate.Id, true);

                // CRIAÇÃO DE UM UNICO PEDIDO DE COMPRA PARA A RESERVA (DIARIAS RELACIONADAS + COMPLEMENTO)
                pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoCompra(assinaturas, resgate, diariasUtilizadasPorAssinaturaIdMap));

                if (pedidoCompra.pedidoCriado()) {
                    if (resgate.ValorComplemento__c != null) inserirRetornoPedidoComplementoSAP(pedidoCompra, resgate.Id, false);
                }
            } 

            for (Asset ativo : ativos) {
                Asset ativoAAtualizar = new Asset(
                    Id = ativo.Id,
                    DocEntry__c = pedidoVenda.DocEntry,
                    DocEntry_PC__c = pedidoCompra.DocEntry
                );
                this.ativosAAtualizar.add(ativoAAtualizar);
            }

            if (pedidoVenda.pedidoCriado() && pedidoCompra.pedidoCriado()) {
                Resgate__c resgateAAtualizar = new Resgate__c(
                    Id = resgate.Id,
                    CriadoNoSAP__c = true
                );
                this.resgatesAAtualizar.add(resgateAAtualizar);
            }
        }
    }

    private void inserirRetornoPedidoComplementoSAP(PedidoSAPCallout.Pedido pedido, Id resgateId, Boolean venda) {
        ComplementoSAP__b itemDoc = new ComplementoSAP__b(
            Resgate__c = resgateId,
            TipoDocumento__c = venda ? TipoDocumentoSAPPickListValues.PEDIDO_VENDA : TipoDocumentoSAPPickListValues.PEDIDO_COMPRA,
            DocEntry__c = pedido.DocEntry,
            DocNum__c = pedido.DocNum,
            TransNum__c = pedido.TransNum
        );
        
        if (!Test.isRunningTest()) { Database.insertImmediate(itemDoc); } 
    }
}
/**
 * Classe filha utilizada para integração de pedido de venda no SAP. 
 * Autor: Leonardo Barão
 * Data: 17/04/2023
 */
public class GerarPedidoVendaReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    public GerarPedidoVendaReservaSAPUseCase(List<Resgate__c> resgates) {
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

            if (!this.ativosAAtualizar.isEmpty()) {
                this.assetRepo.atualizar(this.ativosAAtualizar);
            }
        } catch (Exception ex) {
            new Log().excecao(ex, resgateDaIteracao);
        }
    }    

    protected override void gerarPedidosDo(Resgate__c resgate) {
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
    }
}
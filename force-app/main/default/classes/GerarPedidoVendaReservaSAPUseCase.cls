/**
 * Classe filha utilizada para integração de pedido de venda no SAP. 
 * Autor: Leonardo Barão
 * Data: 17/04/2023
 */
public class GerarPedidoVendaReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    private List<Asset> ativosAAtualizar;

    public GerarPedidoVendaReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
        this.ativosAAtualizar = new List<Asset>();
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

    private PedidoSAPCallout.Pedido montarPedidoDeVenda(Account conta, SBQQ__Subscription__c assinatura, Resgate__c resgate, List<Asset> ativosPorAssinatura, Integer AgreementRowNumber) {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
        pedido.CardCode = conta.Id_SAP__c;

        String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
        String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
        pedido.SequenceSerial = sequenceSerial;

        for (Asset ativo : ativosPorAssinatura) {
            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Usage = USAGE_MARCACAO_RESERVA;
            item.Quantity = 1;
            item.UnitPrice = assinatura.SBQQ__ListPrice__c;
            item.LineTotal = item.UnitPrice;
            item.CostingCode = COSTING_CODE_VENDA;
            item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
            item.AgreementRowNumber = String.valueOf(AgreementRowNumber);
            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
            item.U_BookingId = resgate.Name.substringAfter('RGT-');
            item.U_TypeId = UM;
            itens.add(item);
        }

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = USAGE_MARCACAO_RESERVA;
        pedido.TaxExtension = taxExtension;

        return montarPedido(assinatura, resgate, pedido, itens);
    }

    private PedidoSAPCallout.Pedido montarPedido(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
        pedido.DocDueDate = String.valueOf(resgate.Check_out__c); 
        pedido.DocDate = String.valueOf(Datetime.now()); 
        pedido.NumAtCard = 'Texto livre - Omnibees número = ' + resgate.Numero_da_reserva__c+'. Resgate número = ' + resgate.Name;
        pedido.BPL_IDAssignedToInvoice = UM;
        pedido.DocType = DOC_TYPE;
        pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);

        pedido.DocumentLines = itens;

        return pedido;
    }    
}
public class RevisaoDeNoShowUseCase {

    String jsonNoShow;
    ResgateRepository resgateRepo;
    AssetRepository assetRepo;

    public RevisaoDeNoShowUseCase(String jsonNoShow) {
        this.jsonNoShow = jsonNoShow;
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        System.debug('construtor >> jsonNoShow >> ' + jsonNoShow);        
    }

    public void iniciar() {

        System.debug('iniciar >> jsonNoShow >> ' + jsonNoShow);
        DetalhesAssinaturaDTO detalhes = (DetalhesAssinaturaDTO) JSON.deserialize(jsonNoShow, DetalhesAssinaturaDTO.class);

        String resgateId = detalhes.resgateId;

        if(String.isEmpty(resgateId)) return;

        Resgate__c resgate = resgateRepo.obterPorId(resgateId);

        atualizarAtivosEResgate(detalhes, resgate);

    }

    public void atualizarAtivosEResgate(DetalhesAssinaturaDTO detalhes, Resgate__c resgate){

        Integer totalAtivos = 0;
        Map<String, Integer> assinaturaQuantidadeDeAtivos = new Map<String, Integer>();

        List<Asset> ativos = assetRepo.obterAtivosVinculadosAoResgate(resgate.Id);
        List<Asset> ativosParaAtualizar = new List<Asset>();
        List<String> assinaturaIds = new List<String>();

        String docEntryPV = ativos[0].DocEntry__c;
        String docEntryPC = ativos[0].DocEntry_PC__c;
        Boolean aposCheckout = (resgate.Check_out__c > System.today());

        for (AtribuirDiariasUseCase.AssinaturaDTO detalhe : detalhes.assinaturasDTO) {
            assinaturaQuantidadeDeAtivos.put(detalhe.nomeAssinatura, detalhe.diariasAUtilizar);
            totalAtivos += detalhe.diariasAUtilizar;
        }

        for (Asset ativo : ativos) {

            assinaturaIds.add(ativo.SBQQ__CurrentSubscription__c);

            Asset ativoParaAtualizar = new Asset();
            ativoParaAtualizar.Id = ativo.Id;
            ativoParaAtualizar.DocEntry__c = null;
            ativoParaAtualizar.DocEntry_PC__c = null;

            if (assinaturaQuantidadeDeAtivos.get(ativo.SBQQ__CurrentSubscription__r.Name) == 0) {
                
                ativoParaAtualizar.Status = AssetPickListsValues.DISPONIVEL;
                ativoParaAtualizar.Resgate__c = null;
                ativoParaAtualizar.Data_de_Utilizacao__c = null;

            }else {
                assinaturaQuantidadeDeAtivos.put(ativo.SBQQ__CurrentSubscription__r.Name, assinaturaQuantidadeDeAtivos.get(ativo.SBQQ__CurrentSubscription__r.Name) - 1);
            }
            ativosParaAtualizar.add(ativoParaAtualizar);
        }

        Resgate__c resgateParaAtualizar = new Resgate__c();
        resgateParaAtualizar.Id = resgate.Id;
        resgateParaAtualizar.Status__c = totalAtivos == 0 ? ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL : ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL;
        resgateParaAtualizar.CriadoNoSAP__c = false;

        System.debug('resgateParaAtualizar --> ' + resgateParaAtualizar);

        resgateRepo.atualizar(resgateParaAtualizar);
        if(ativosParaAtualizar.size() > 0) assetRepo.atualizar(ativosParaAtualizar);

        if(aposCheckout){
            realizarProcessosSAP(docEntryPC, docEntryPV, resgate.Id, assinaturaIds);
        }   
    }

    @future(callout=true)
    public static void realizarProcessosSAP(String docEntryPC, String docEntryPV, String resgateId, List<String> assinaturaIds){

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);

        CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout = new CriarCartaDeCreditoSAPCallout(log, token);
        PedidoSAPCallout pedidoCallout = new PedidoSAPCallout(log, token);

        SubscriptionRepository assinaturaRepo = new SubscriptionRepository();
        ResgateRepository resgateRepo = new ResgateRepository();

        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);
        SBQQ__Subscription__c subPadrao = assinaturas[0];


        PedidoSAPCallout.Pedido pedidoVenda = pedidoCallout.consultarPedidoVendaComDocEntry(docEntryPV);
        if (pedidoVenda.DocEntry != null) {

            Decimal saldo = 0;

            for (PedidoSAPCallout.ItemPedido item : pedidoVenda.DocumentLines) {
                saldo += item.LineTotal;
            }
            
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicaoPV = montarRequisicaoCreditNotes(subPadrao, saldo, docEntryPV);
            creditNotesSAPCAllout.criarCreditNotes(requisicaoPV);
        }


        PedidoSAPCallout.Pedido pedidoCompra = pedidoCallout.consultarPedidoCompraComDocEntry(docEntryPC);
        if (pedidoCompra.DocEntry != null) {

            Decimal saldo = 0;

            for (PedidoSAPCallout.ItemPedido item : pedidoCompra.DocumentLines) {
                saldo += item.LineTotal;
            }
            
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicaoPC = montarRequisicaoCreditNotes(subPadrao, saldo, docEntryPC);
            creditNotesSAPCAllout.criarCreditNotes(requisicaoPC);
        }
        
        List<Resgate__c> resgates = resgateRepo.obterResgateDeReservasMontrealPorId(resgateId);
        if (resgates.size() > 0) new GerarPedidoReservaSAPUseCase(resgates).executar();

    }

    private static CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao montarRequisicaoCreditNotes(SBQQ__Subscription__c subPadrao, Decimal saldo, String docEntry){
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicao = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

        requisicao.CardCode = subPadrao.SBQQ__Account__r.Id_SAP_txt__c ?? subPadrao.SBQQ__Account__r.Id_SAP__c;
        requisicao.ControlAccount = String.valueOf(subPadrao.SBQQ__Product__r.Control_Account__c);
        requisicao.DocDate = String.valueOf(Date.today());
        requisicao.DocDueDate = String.valueOf(Date.today());

        item.UnitPrice = saldo;
        item.BaseType = '13';
        item.BaseEntry = docEntry;
        item.BaseLine = '0';
        item.FreeText = 'Pedido zerado por perdão de no show.';
        requisicao.DocumentLines.add(item);

        return requisicao;
    }

    public class DetalhesAssinaturaDTO {
        public List<AtribuirDiariasUseCase.AssinaturaDTO> assinaturasDTO {get; set;}
        public String resgateId {get; set;}
    }
}
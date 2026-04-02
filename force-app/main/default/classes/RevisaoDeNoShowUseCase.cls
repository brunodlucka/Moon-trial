public class RevisaoDeNoShowUseCase {

    String jsonNoShow;

    ResgateRepository resgateRepo;
    AssetRepository assetRepo;
    CaseRepository caseRepo;
    CartaDeCreditoRepository cartaRepo;

    public RevisaoDeNoShowUseCase(String jsonNoShow) {
        this.jsonNoShow = jsonNoShow;
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.caseRepo = new CaseRepository();
        this.cartaRepo = new CartaDeCreditoRepository();        
    }

    public void iniciar() {

        DetalhesAssinaturaDTO detalhes = (DetalhesAssinaturaDTO) JSON.deserialize(jsonNoShow, DetalhesAssinaturaDTO.class);

        String resgateId = detalhes.resgateId;
        String caseId = detalhes.caseId;

        if(String.isEmpty(resgateId)) return;

        Resgate__c resgateDaReserva = resgateRepo.obterPorId(resgateId);
        Carta_de_Credito__c cartaDeCredito = cartaRepo.obterCartaDeCreditoPorIdDeCaso(caseId);

        Decimal valorInicialDaMulta = caseRepo.obterPorId(caseId).ValorDeMultaCobrado__c;
        Decimal valorFinalRetidoDeMulta = Decimal.valueOf(detalhes.valorTotalMulta);

        atualizarAtivosEResgate(detalhes, resgateDaReserva, cartaDeCredito, valorInicialDaMulta, valorFinalRetidoDeMulta);
    }

    public void atualizarAtivosEResgate(DetalhesAssinaturaDTO detalhes, Resgate__c resgate, Carta_de_Credito__c cartaDeCredito, Decimal valorInicialDaMulta, Decimal valorFinalRetidoDeMulta){

        Integer totalAtivos = 0;
        Map<String, Integer> assinaturaQuantidadeDeAtivos = new Map<String, Integer>();

        List<Asset> ativos = assetRepo.obterAtivosVinculadosAoResgate(resgate.Id);
        List<Asset> ativosParaAtualizar = new List<Asset>();
        List<String> assinaturaIds = new List<String>();

        String docEntryPV = ativos[0].DocEntry__c;
        String docEntryPC = ativos[0].DocEntry_PC__c;
        Boolean aposCheckout = (System.today() > resgate.Check_out__c);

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

        resgateRepo.atualizar(resgateParaAtualizar);
        if(ativosParaAtualizar.size() > 0) assetRepo.atualizar(ativosParaAtualizar);

        String cartaId;
        Decimal valorDeComplementoRetido = resgate.ValorComplemento__c != null ? resgate.ValorComplemento__c : 0;
        Decimal valorDeComplementoRestante = 0;

        if (cartaDeCredito != null) {
            cartaId = cartaDeCredito.Id;
            valorDeComplementoRetido = (resgate.ValorComplemento__c != null ? resgate.ValorComplemento__c : 0) - (cartaDeCredito.Valor_inicial__c != null ? cartaDeCredito.Valor_inicial__c : 0);
            valorDeComplementoRestante = cartaDeCredito.Valor_inicial__c != null ? cartaDeCredito.Valor_inicial__c : 0;
        }

        if(aposCheckout || valorDeComplementoRetido > 0){
            realizarProcessosSAP(docEntryPC, docEntryPV, resgate.Id, assinaturaIds, aposCheckout, valorDeComplementoRetido, valorDeComplementoRestante, cartaId, valorInicialDaMulta, valorFinalRetidoDeMulta);
        }
    }

    @future(callout=true)
    public static void realizarProcessosSAP(
        String docEntryPC,
        String docEntryPV,
        String resgateId,
        List<String> assinaturaIds,
        Boolean aposCheckout,
        Decimal valorDeComplementoRetido,
        Decimal valorDeComplementoRestante,
        String cartaId,
        Decimal valorInicialDaMulta,
        Decimal valorFinalRetidoDeMulta
    ) {

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);

        PedidoSAPCallout pedidoCallout = new PedidoSAPCallout(log, token);
        CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout = new CriarCartaDeCreditoSAPCallout(log, token);

        SubscriptionRepository assinaturaRepo = new SubscriptionRepository();
        ResgateRepository resgateRepo = new ResgateRepository();
        CaseRepository caseRepo = new CaseRepository();

        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);
        SBQQ__Subscription__c subPadrao = assinaturas[0];

        try {

            CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface retornoCarta;

            if(valorDeComplementoRestante > 0){
                retornoCarta = criarCartaDeCredito(subPadrao, valorDeComplementoRestante, creditNotesSAPCAllout);
            }

            if(aposCheckout){
                
                List<Resgate__c> resgates = resgateRepo.obterResgateDeReservasMontrealPorId(resgateId);

                String motivoDoPerdao = caseRepo.obterMotivoPerdaoNoShowPorResgateId(resgates[0].Id);

                Boolean cancelouPC = pedidoCallout.cancelarPedidoCompra(docEntryPC);
                Boolean cancelouPV = pedidoCallout.cancelarPedidoVenda(docEntryPV);                
    
                if (
                    resgates.size() > 0 && 
                    !(
                        resgates[0].Status__c == ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL &&
                        motivoDoPerdao == CasePickListsValues.AUTORIZADO_HOTEL
                    )
                ) {
                    new GerarPedidoReservaSAPUseCase(
                        resgates,
                        true, 
                        valorDeComplementoRetido, 
                        valorInicialDaMulta,
                        valorFinalRetidoDeMulta,
                        assinaturaIds
                    ).executar();
                }
            }

            if(cartaId != null && retornoCarta != null){

                CartaDeCreditoRepository cartaCreditoRepo = new CartaDeCreditoRepository();

                if (retornoCarta.obterDocEntry() != null) {
                    Carta_de_Credito__c cartaCredito = new Carta_de_Credito__c();
                    cartaCredito.Id = cartaId;
                    cartaCredito.DocEntry_SAP__c = retornoCarta.obterDocEntry().toString();
                    cartaCredito.TransNum_SAP__c = retornoCarta.obterTransNum().toString();
                    cartaCredito.Criado_No_SAP__c = true;
    
                    cartaCreditoRepo.atualizar(cartaCredito);
                }
            }
            
        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
        } finally{
            log.setContaId(subPadrao.SBQQ__Account__c);
            log.setResgateId(resgateId);    
            log.salvar();
        }

    }

    public static CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface criarCartaDeCredito(SBQQ__Subscription__c assinatura, Decimal saldo, CriarCartaDeCreditoSAPCallout creditNotesSAPCAllout){
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requestCartaSaldoComplemento = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao itemSaldoComplemento = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        requestCartaSaldoComplemento.CardCode = assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? assinatura.SBQQ__Account__r.Id_SAP__c;
        requestCartaSaldoComplemento.ControlAccount = formatarControlAccount(String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c));
        requestCartaSaldoComplemento.DocDate = String.valueOf(Date.today());
        requestCartaSaldoComplemento.DocDueDate = String.valueOf(Date.today());
        requestCartaSaldoComplemento.JournalMemo = 'Saldo restante de Complemento após Revisão de multa de No-Show.';

        itemSaldoComplemento.UnitPrice = saldo;
        itemSaldoComplemento.ItemCode = codeSAP.NotaDeEntradaItemCode__c;
        itemSaldoComplemento.FreeText = 'Saldo restante de Complemento após Revisão de multa de No-Show.';
        requestCartaSaldoComplemento.DocumentLines.add(itemSaldoComplemento);

        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = creditNotesSAPCAllout.criarCreditNotes(requestCartaSaldoComplemento);
        return response;
    }

    private static String formatarControlAccount(String controlAccount){

        String controlAccountFormatada;

        if (controlAccount != null && controlAccount.length() >= 9) {
            String parte1 = controlAccount.substring(0, 1);
            String parte2 = controlAccount.substring(1, 3);
            String parte3 = controlAccount.substring(3, 5);
            String parte4 = controlAccount.substring(5, 7);
            String parte5 = controlAccount.substring(7, 9);
            
            controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
        }

        return controlAccountFormatada;
    }

    public class DetalhesAssinaturaDTO {
        public List<AtribuirDiariasUseCase.AssinaturaDTO> assinaturasDTO { get; set; }
        public String resgateId { get; set; }
        public String caseId { get; set; }
        public String valorTotalMulta { get; set; }
    }
}
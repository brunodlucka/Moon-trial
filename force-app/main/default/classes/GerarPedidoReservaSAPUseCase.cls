public class GerarPedidoReservaSAPUseCase extends GerarPedidoReservaSAPAbstract {

    Map<Id, List<Asset>> mapAtivosPV;
    Map<Id, List<Asset>> mapAtivosPC;

    String docEntryPV;
    String docEntryPC;

    Boolean ocorreuFalhaPC = false;
    Boolean ocorreuFalhaPV = false;

    // Variáveis para o fluxo de No-Show
    Boolean noShow = false;
    Boolean autorizadoGestor = false;
    Boolean deveCriarPV = true;
    Decimal valorDeComplementoRetido;
    Decimal valorInicialDaMulta;
    Decimal valorFinalRetidoDeMulta;
    List<String> assinaturaIdsParaPerdaoIntegral; //Necessário para preencher Control Account no PC

    public GerarPedidoReservaSAPUseCase(List<Resgate__c> resgates) {
        super(resgates);
        this.mapAtivosPV = new Map<Id, List<Asset>>();
        this.mapAtivosPC = new Map<Id, List<Asset>>();
    }

    public GerarPedidoReservaSAPUseCase(
        List<Resgate__c> resgates,
        Boolean noShow, 
        Decimal valorDeComplementoRetido, 
        Decimal valorInicialDaMulta, 
        Decimal valorFinalRetidoDeMulta, 
        List<String> assinaturaIdsParaPerdaoIntegral
    ) {
        super(resgates);
        this.mapAtivosPV = new Map<Id, List<Asset>>();
        this.mapAtivosPC = new Map<Id, List<Asset>>();
        this.noShow = noShow;
        this.valorDeComplementoRetido = valorDeComplementoRetido;
        this.valorInicialDaMulta = valorInicialDaMulta;
        this.valorFinalRetidoDeMulta = valorFinalRetidoDeMulta;
        this.assinaturaIdsParaPerdaoIntegral = assinaturaIdsParaPerdaoIntegral;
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
            System.debug('Exception message -> ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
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
        
        List<Asset> ativos = assetRepo.obterPorResgatesParaPedidos(new List<String>{resgate.id}, new List<String>{AssetPickListsValues.UTILIZADO, AssetPickListsValues.CANCELADO});
        Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaIdMap = obterDiariasUtilizadasPorAssinaturaId(ativos);

        String motivoPerdaoNoShow = caseRepo.obterMotivoPerdaoNoShowPorResgateId(resgate.Id);

        if(motivoPerdaoNoShow == CasePickListsValues.AUTORIZADO_GESTOR) {
            autorizadoGestor = true;
        }

        if(resgate.Status__c == ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL && motivoPerdaoNoShow == CasePickListsValues.AUTORIZADO_GESTOR) {
            deveCriarPV = false;
        }

        Account conta = contaRepo.obterPorId(resgate.Conta__c);
        String cardCodeConta = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
        Set<Id> assinaturaIds = obterAssinaturaIds(ativos);
        List<SBQQ__Subscription__c> assinaturas = assinaturaRepo.obterPorId(assinaturaIds);

        if (this.noShow) {
            setarDadosDeNoShow(
                this.noShow,
                this.autorizadoGestor,
                this.valorDeComplementoRetido,
                this.valorInicialDaMulta,
                this.valorFinalRetidoDeMulta
            );
        }

        if (!diariasUtilizadasPorAssinaturaIdMap.isEmpty()) {

            preencherMapsDeAtivos(diariasUtilizadasPorAssinaturaIdMap);
            if (!this.mapAtivosPC.isEmpty()) criarPedidoDeCompra(resgate, assinaturas);
            if (!this.mapAtivosPV.isEmpty() && deveCriarPV) criarPedidoDeVenda(resgate, assinaturas, conta, cardCodeConta);
        
        } else if (noShowPerdaoTotal(resgate)) {
            
            assinaturas = assinaturaRepo.obterPorId(assinaturaIdsParaPerdaoIntegral);
            criarPedidoDeCompra(resgate, assinaturas);
            
        } else {
            ocorreuFalhaPV = true;
            ocorreuFalhaPC = true;
        }

        for (Asset ativo : ativos) {
            Boolean precisaAtualizar = false;

            if (String.isEmpty(ativo.DocEntry__c) && String.isNotEmpty(this.docEntryPV)) {
                ativo.DocEntry__c = this.docEntryPV;
                precisaAtualizar = true;
            }
            if (String.isEmpty(ativo.DocEntry_PC__c) && String.isNotEmpty(this.docEntryPC)) {
                ativo.DocEntry_PC__c = this.docEntryPC;
                precisaAtualizar = true;
            }

            if (precisaAtualizar) this.ativosAAtualizar.add(ativo);
        }

        if ((!ocorreuFalhaPV && !ocorreuFalhaPC)) {
            Resgate__c resgateAAtualizar = new Resgate__c(
                Id = resgate.Id,
                CriadoNoSAP__c = true
            );

            this.resgatesAAtualizar.add(resgateAAtualizar);
        }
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

            if (!ativosPV.isEmpty()) this.mapAtivosPV.put(subId, ativosPV);
            if (!ativosPC.isEmpty()) this.mapAtivosPC.put(subId, ativosPC);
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

    private PedidoSAPCallout.Pedido obterPedidoJaCriado(String path, String uMonResgate, String cardCode) {
        String filtro = String.format('$filter=U_Mon_Resgate eq \'\'{0}\'\' and CardCode eq \'\'{1}\'\' and Cancelled eq \'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate desc&$top=1', 
                                        new List<String> { uMonResgate, cardCode });
        
        PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(filtro, path);

        if (pedidoResponse != null && pedidoResponse.value != null && !pedidoResponse.value.isEmpty())
            return pedidoResponse.value[0];

        return null;
    }

    private void criarPedidoDeCompra(Resgate__c resgate, List<SBQQ__Subscription__c> assinaturas) {

        try {            
            // CRIAÇÃO DE UM UNICO PEDIDO DE COMPRA PARA A RESERVA (DIARIAS RELACIONADAS + COMPLEMENTO)
            PedidoSAPCallout.Pedido pedidoCompra = obterPedidoJaCriado('/PurchaseOrders?', resgate.Name, resgate.Administracao_Hotelaria__r.CardCodeSAPFormula__c);
            
            if (pedidoCompra == null) {
                pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoCompra(assinaturas, resgate, mapAtivosPC));
            }

            if (pedidoCompra.pedidoCriado()) {
                this.docEntryPC = pedidoCompra.DocEntry;

                if (resgate.ValorComplemento__c != null) inserirRetornoPedidoComplementoSAP(pedidoCompra, resgate.Id, false);
            } else {
                ocorreuFalhaPC = true;
            }
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
            ocorreuFalhaPC = true;
        }
    }

    private void criarPedidoDeVenda(Resgate__c resgate, List<SBQQ__Subscription__c> assinaturas, Account conta, String cardCodeConta) {

        try {
            // CRIAÇÃO DE UM UNICO PEDIDO DE VENDA PARA A RESERVA (DIARIAS RELACIONADAS + COMPLEMENTO)
            PedidoSAPCallout.Pedido pedidoVenda = obterPedidoJaCriado('/Orders?', resgate.Name, cardCodeConta);

            if (pedidoVenda == null)
                pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVenda(conta, assinaturas, resgate, mapAtivosPV));

            if (pedidoVenda.pedidoCriado()) {
                this.docEntryPV = pedidoVenda.DocEntry;

                if (resgate.ValorComplemento__c != null) inserirRetornoPedidoComplementoSAP(pedidoVenda, resgate.Id, true);
            } else {
                ocorreuFalhaPV = true;
            }
        } catch (Exception ex) { 
            this.log.excecaoSemSalvar(ex);
            ocorreuFalhaPV = true;
        }
    }
}
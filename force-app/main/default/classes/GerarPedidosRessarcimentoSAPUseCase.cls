public class GerarPedidosRessarcimentoSAPUseCase implements Queueable, Database.AllowsCallouts {
    
    List<Resgate__c> resgates;
    private Map<Id, Resgate__c> oldRecordMap;

    public GerarPedidosRessarcimentoSAPUseCase(List<Resgate__c> resgates, Map<Id, Resgate__c> oldRecordMap) {
        this.resgates = resgates;
        this.oldRecordMap = oldRecordMap;
    }

    public GerarPedidosRessarcimentoSAPUseCase(List<Resgate__c> resgates) {
        this.resgates = resgates;
    }

    public void executar() {

        List<Resgate__c> resgatesParaAgendar = new List<Resgate__c>();

        for (Resgate__c resgate : this.resgates) {
            if (concluiuResgate(resgate, this.oldRecordMap)) {
                resgatesParaAgendar.add(resgate);
            }
        }

        if(resgatesParaAgendar.size() > 0) System.enqueueJob(new GerarPedidosRessarcimentoSAPUseCase(resgatesParaAgendar));
    }

    public void executarAutomatico() {
        if (!this.resgates.isEmpty()) {
            System.enqueueJob(new GerarPedidosRessarcimentoSAPUseCase(this.resgates, this.oldRecordMap));
        }
    }

    private Boolean concluiuResgate(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CONCLUIDO &&
            resgate.Status__c == ResgatePickListsValues.CONCLUIDO && 
            resgate.RecordTypeId == ResgateTipoDeRegistro.RESSARCIMENTO;
    }

    // method enqueue
    public void execute(QueueableContext context) {
        for (Resgate__c resgate : this.resgates) {
            executeAsync(resgate.Id);
        }
    }

    @future(callout=true)
    public static void executeAsync(Id resgateId) {
        new GerarPedidosRessarcimentoSAP(resgateId).executar();
    }

    public class GerarPedidosRessarcimentoSAP extends GerarPedidoSAPAbstract {
        Map<Id, List<Asset>> mapAtivosPV;
        Map<Id, List<Asset>> mapAtivosPC;
        Resgate__c resgate;
    
        String docEntryPV;
        String docEntryPC;

        public GerarPedidosRessarcimentoSAP(Id resgateId) {
            super(resgateId);
            this.resgate = this.resgates[0];
            this.mapAtivosPC = new Map<Id, List<Asset>>();
            this.mapAtivosPV = new Map<Id, List<Asset>>();
        }

        public override void executar() {
            try {
                this.itensDeResgate = this.itemResgateRepo.obterPor(this.resgate.Id);
                this.itensPorResgateMap = obterItensPorResgate();

                gerarPedidosDo(this.resgate);
            } catch (Exception ex) {
                System.debug('Exception Message -> ' + ex.getMessage());
                System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
                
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
            if (this.contaParaAtualizar != null){
                this.accountRepo.atualizar(contaParaAtualizar);
            }
        }

        protected override void gerarPedidosDo(Resgate__c resgate) {
            List<Asset> ativos = assetRepo.obterPorResgatesParaPedidos(new List<String> { resgate.Id }, new List<String> { AssetPickListsValues.CONVERTIDO });
            Integer totalDiarias = ativos.size();

            Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(ativos);
    
            Boolean ocorreuFalhaPC = false;
            Boolean ocorreuFalhaPV = false;

            if (!diariasUtilizadasPorAssinaturaMap.isEmpty()) {

                String casoId = resgate.Caso__c;

                DateTime dataEncerramentoCaso = casoId != null ? this.caseRepo.obterDataDeEncerramentoDoCaso(casoId) : null;
                String dataEncerramentoCasoFormatada = dataEncerramentoCaso != null ? dataEncerramentoCaso.format('yyyy-MM-dd') : null;

                Set<Id> assinaturaIds = diariasUtilizadasPorAssinaturaMap.keySet();
                List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPorId(assinaturaIds);
                Account conta = this.accountRepo.obterPorId(assinaturas[0].SBQQ__Account__c);

                String cardCodeFornecedor = conta.IDSAPFornecedorTxt__c;
                String cardCodeConta = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;

                preencherMapsDeAtivos(diariasUtilizadasPorAssinaturaMap);
                
                try {

                    if (!this.mapAtivosPC.isEmpty()) {

                        if(cardCodeFornecedor == null){
                            String documento = conta.Numero_do_Documento_2__c;
                            ClienteSAPCallout clienteSAPCallout = new ClienteSAPCallout();
                            ClienteSAPCallout.Customer cliente = clienteSAPCallout.consultar(documento);
                            if(cliente != null && cliente.CardCode != null){
                                this.contaParaAtualizar = new Account();
                                this.contaParaAtualizar.Id = conta.Id;
                                this.contaParaAtualizar.IDSAPFornecedorTxt__c = cliente.CardCode;
                                cardCodeFornecedor = cliente.CardCode;
                            }else {
                                Boolean fornecedorCriado = clienteSAPCallout.cadastrar(conta, true);
                                if(fornecedorCriado){
                                    this.contaParaAtualizar = new Account();
                                    this.contaParaAtualizar.Id = conta.Id;
                                    this.contaParaAtualizar.IDSAPFornecedorTxt__c = conta.IDSAPFornecedor__c;
                                    cardCodeFornecedor = this.contaParaAtualizar.IDSAPFornecedorTxt__c;
                                }
                            }
                        }

                        if(cardCodeFornecedor != null){
                            PedidoSAPCallout.Pedido pedidoCompra = obterPedidoJaCriado('/PurchaseOrders?', resgate.Name, cardCodeFornecedor);
                        
                            if (pedidoCompra == null)
                                pedidoCompra = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompraRessarcimento(resgate, this.mapAtivosPC, totalDiarias, cardCodeFornecedor, dataEncerramentoCasoFormatada));
            
                            if (pedidoCompra.pedidoCriado()) this.docEntryPC = pedidoCompra.DocEntry;
                            else ocorreuFalhaPC = true;
                        }else {
                            ocorreuFalhaPC = true;
                        }
                        
                    }

                } catch (Exception ex) {
                    System.debug('Exception Message -> ' + ex.getMessage());
                    System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
                    this.log.excecaoSemSalvar(ex);
                    ocorreuFalhaPC = true;
                }

                try {

                    if (!this.mapAtivosPV.isEmpty()) {
                        PedidoSAPCallout.Pedido pedidoVenda = obterPedidoJaCriado('/Orders?', resgate.Name, cardCodeConta);
    
                        if (pedidoVenda == null)
                            pedidoVenda = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaRessarcimento(assinaturas, this.mapAtivosPV, resgate, dataEncerramentoCasoFormatada));
        
                        if (pedidoVenda.pedidoCriado()) this.docEntryPV = pedidoVenda.DocEntry;
                        else ocorreuFalhaPV = true;
                    }

                } catch (Exception ex) { 
                    this.log.excecaoSemSalvar(ex);
                    ocorreuFalhaPV = true;
                }
            }

            for (Asset ativo : ativos) {
                if (String.isEmpty(ativo.DocEntry__c) && String.isNotEmpty(this.docEntryPV)) {
                    ativo.DocEntry__c = this.docEntryPV;
                }
                if (String.isEmpty(ativo.DocEntry_PC__c) && String.isNotEmpty(this.docEntryPC)) {
                    ativo.DocEntry_PC__c = this.docEntryPC;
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
    
                if (!ativosPV.isEmpty()) this.mapAtivosPV.put(subId, ativosPV);
                if (!ativosPC.isEmpty()) this.mapAtivosPC.put(subId, ativosPC);
            }
        }
    }
}
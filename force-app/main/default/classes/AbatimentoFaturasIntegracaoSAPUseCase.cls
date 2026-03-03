public class AbatimentoFaturasIntegracaoSAPUseCase {

    public void enfileirarIntegracao(AbatimentoFaturasDTO abatimentoFaturasDTO){
        Id jobId = System.enqueueJob(new IntegrarAbatimentoQueueable(abatimentoFaturasDTO));
        System.debug('[AbatimentoFaturasIntegracaoSAPUseCase] Integração enfileirada com Id: ' + jobId);
    }

    public class AbatimentoFaturasDTO {
        public String resgateId {get; set;}
        public FaturaVindiCallout.BillResponse billResponse  {get; set;}
        public Map<String, FaturaVindiCallout.MovementResponse> billIdMovementMap {get; set;}
        public Carta_de_Credito__c cartaCredito {get; set;}
        public Map<String, List<DetalhesAbatimentoDTO>> productIdDetalhesAbatimentoMap {get; set;}
        public Map<String, Resgate_de_Credito__c> linhaResgateCreditoMap {get; set;}
    }

    public class DetalhesAbatimentoDTO {
        @AuraEnabled public String idFatura {get; set;}
        @AuraEnabled public String idProductItem {get; set;}
        @AuraEnabled public Decimal valorAbatido {get; set;}
        @AuraEnabled public Integer ciclo {get; set;}
        @AuraEnabled public Boolean abatimentoTotal {get; set;}
    }

    public class IntegrarAbatimentoQueueable implements Queueable, Database.AllowsCallouts {

        AbatimentoFaturasDTO abatimentoFaturasDTO;
        Log log;
        TokenSAP token;
        Carta_de_Credito__c cartaAtualizada;
        ReconciliacaoSAPCallOut reconciliacaoSAPCallout;

        public IntegrarAbatimentoQueueable(AbatimentoFaturasDTO abatimentoFaturasDTO) {
            this.abatimentoFaturasDTO = abatimentoFaturasDTO;
            this.log = new Log();
            this.token = new TokenSAP(log);
            this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallOut(this.log, this.token).setUtilizarValorPreenchido();
        }

        public void execute(QueueableContext context) {
            
            CartaDeCreditoRepository cartaCreditoRepo = new CartaDeCreditoRepository();
            ResgateDeCreditoRepository resgateDeCreditoRepo = new ResgateDeCreditoRepository();

            String cartaDeCreditoId = abatimentoFaturasDTO?.cartaCredito?.Id;
            String contaId;

            try {
                if(String.isNotBlank(cartaDeCreditoId)){
                    CriarCartaDeCreditoSAPUseCase criarCartaUseCase = new CriarCartaDeCreditoSAPUseCase(cartaDeCreditoId, log, token);
                    criarCartaUseCase.executar();
                    cartaAtualizada = criarCartaUseCase.obterCartaDeCreditoAtualizada();

                    if(cartaAtualizada <> null){
                        Map<String, Map<Integer, DetalhesAbatimentoDTO>> productIdCicloDetalhesMap = preencherMapPorCiclos();

                        List<Resgate_de_Credito__c> resgatesDeCredito = resgateDeCreditoRepo.obterResgatesDeCreditoParaReconciliacao(cartaDeCreditoId);
                        List<Resgate_de_Credito__c> resgatesDeCreditoParaAtualizar = new List<Resgate_de_Credito__c>();

                        for (Resgate_de_Credito__c resgateCredito : resgatesDeCredito) {

                            contaId = resgateCredito.Conta__c;

                            Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaReconciliar = preencheMapaDeParcelinhasParaAtualizar(resgateCredito, productIdCicloDetalhesMap);
                            criarReconciliacaoInterna(resgateCredito, parcelinhasParaReconciliar, cartaAtualizada);

                            if(resgateCredito.ReconNum__c != null){
                                Resgate_de_Credito__c resgateDeCreditoParaAtualizar = new Resgate_de_Credito__c();
                                resgateDeCreditoParaAtualizar.Id = resgateCredito.Id;
                                resgateDeCreditoParaAtualizar.ReconNum__c = resgateCredito.ReconNum__c;
                                resgatesDeCreditoParaAtualizar.add(resgateDeCreditoParaAtualizar);
                            }
                        }

                        cartaCreditoRepo.atualizar(cartaAtualizada);
                        if(resgatesDeCreditoParaAtualizar.size() > 0) resgateDeCreditoRepo.atualizar(resgatesDeCreditoParaAtualizar);
                    }
                    
                }
            } catch (Exception ex) {
                new Log().excecao(ex);
            }finally{
                if(contaId != null) log.setContaId(contaId);
                log.salvar();
            }

        }

        private Map<String, Map<Integer, DetalhesAbatimentoDTO>> preencherMapPorCiclos(){
            Map<String, Map<Integer, DetalhesAbatimentoDTO>> ciclosMap = new Map<String, Map<Integer, DetalhesAbatimentoDTO>>();

            Map<String, List<DetalhesAbatimentoDTO>> productIdDetalhesAbatimentoMap = abatimentoFaturasDTO.productIdDetalhesAbatimentoMap;

            for (String productId : productIdDetalhesAbatimentoMap.keySet()) {
                for (DetalhesAbatimentoDTO detalhe : productIdDetalhesAbatimentoMap.get(productId)) {
                    Map<Integer, DetalhesAbatimentoDTO> cicloDetalheMap = new Map<Integer, DetalhesAbatimentoDTO>();
                    cicloDetalheMap.put(detalhe.ciclo, detalhe);
                    if(ciclosMap.containsKey(productId)){
                        ciclosMap.get(productId).put(detalhe.ciclo, detalhe);
                    }else {
                        ciclosMap.put(productId,cicloDetalheMap);
                    }
                    
                }
            }

            return ciclosMap;
        }

        private Map<Integer,ParcelaSAPCallout.Parcelinha> preencheMapaDeParcelinhasParaAtualizar(Resgate_de_Credito__c resgateCredito, Map<String, Map<Integer, DetalhesAbatimentoDTO>> productIdCicloDetalhesMap) {

            ParcelinhaSAPCallout parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);

            String docEntryParcela = resgateCredito.QuoteLine__r?.DocEntry__c;
            String productId = resgateCredito.QuoteLine__r.IdVindiItemAssinatura__c;

            if (String.isEmpty(docEntryParcela)) { throw new GenericException('O DocEntry do parcelao referencia nao existe'); }
            if (String.isEmpty(productId)) { throw new GenericException('O Id Vindi Item da Linha de Cotação não foi encontrado!'); }


            Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
            ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = parcelinhaSAPCallout.obterParcelinhas(docEntryParcela);

            if (parcelinhaResponse != null && !parcelinhaResponse.value.isEmpty()) {
                for (ParcelinhaSAPCallout.Parcelinha parcelinha : parcelinhaResponse.value) {

                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    if(parcelinha.U_MON_CicloCobranca != null &&
                        productIdCicloDetalhesMap.containsKey(productId) && 
                        productIdCicloDetalhesMap.get(productId).containsKey(parcelinha.U_MON_CicloCobranca))
                    {

                        DetalhesAbatimentoDTO detalhe = productIdCicloDetalhesMap.get(productId).get(parcelinha.U_MON_CicloCobranca);
                        ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                        installment.InstallmentId = parcelinha.InstlmntID.toString();
                        installment.Total = detalhe.valorAbatido;

                        mapParcelinhasParaAtualizar.put(parcelinha.InstlmntID, installment);
                    }
                    
                }

            }

            return mapParcelinhasParaAtualizar;
        }

        private void criarReconciliacaoInterna(Resgate_de_Credito__c resgateCredito, Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar, Carta_de_Credito__c cartaDeCredito) {
            String docEntryParcela = resgateCredito.QuoteLine__r?.DocEntry__c;
            String transNumParcela = resgateCredito.QuoteLine__r?.TransNum__c;

            IntegrarResgateCreditoNoSAP.ComandoReconciliacao comando = new IntegrarResgateCreditoNoSAP.ComandoReconciliacao();
            comando.shortName = resgateCredito.Conta__r.Id_SAP_txt__c ?? resgateCredito.Conta__r.Id_SAP__c;
            comando.reconcileAmount = resgateCredito.Valor_resgatado__c;

            comando.srcObjAbsCartaDeCredito = Integer.valueOf(cartaDeCredito.DocEntry_SAP__c);
            comando.transIdCartaDeCredito = Integer.valueOf(cartaDeCredito.TransNum_SAP__c);
            
            comando.srcObjAbsParcelaUnica = Integer.valueOf(docEntryParcela);
            comando.transIdParcelaUnica = Integer.valueOf(transNumParcela);

            ReconciliacaoSAPCallOut.ReconciliationResponse response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, mapParcelinhasParaAtualizar);
            resgateCredito.ReconNum__c = response?.ReconNum;
        }

    }

    
}
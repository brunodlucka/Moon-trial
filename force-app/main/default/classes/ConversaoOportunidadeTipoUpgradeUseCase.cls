public class ConversaoOportunidadeTipoUpgradeUseCase {

    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public ConversaoOportunidadeTipoUpgradeUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for(Opportunity opt : newRecordList){
            if(ganhouOportunidadeDeUpgrade(opt)){
                realizarUpgradeAsync(opt.Id, (String)opt.Caso_de_Upgrade__c);
            }
        }
    }

    public Boolean ganhouOportunidadeDeUpgrade(Opportunity opt){
        return opt.StageName == OpportunityPickListsValues.FECHADOGANHO && 
               oldRecordMap.get(opt.Id).StageName != opt.StageName &&
               opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.UPGRADE_PLANO;
    }
    
    @future(callout=true)
    public static void realizarUpgradeAsync(String opportunityId, String idCasoUpgrade) {
        new RealizarUpgrade(opportunityId,idCasoUpgrade).iniciar();
    }

    public class RealizarUpgrade {
        SBQQ__Subscription__c subscriptionAntiga;
        Opportunity opportunityUpgrade;
        SBQQ__Quote__c quoteUpgrade;
        SBQQ__QuoteLine__c quoteLineUpgrade;
        SubscriptionRepository subscriptionRepo;
        ContractRepository contractRepo;
        CaseRepository caseRepo;
        String opportunityId;
        String idCasoUpgrade;
        AssetRepository assetRepo;
        AssinaturaSAPCallout assinaturaSAPCallout;
        Log log;
        CartaDeCreditoRepository cartaRepo;
        ResgateRepository resgateRepo;
        ResgateDeCreditoRepository resgateCreditoRepo;
        UserRepository userRepo;
        SObjectRepository sobjectRepo;

        private final String ERRO_UPGRADE = 'Não foi possível finalizar o upgrade do seu plano. Tente novamente ou entre em contato com a nossa central de atendimento.';

        public RealizarUpgrade(String opportunityId, String idCasoUpgrade) {
            this.assetRepo = new AssetRepository();
            this.subscriptionRepo = new SubscriptionRepository();
            this.contractRepo = new ContractRepository();
            this.log = new Log();
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);
            this.opportunityId = opportunityId;
            this.idCasoUpgrade = idCasoUpgrade;
            this.caseRepo = new CaseRepository();
            this.cartaRepo = new CartaDeCreditoRepository();
            this.resgateRepo = new ResgateRepository();
            this.resgateCreditoRepo = new ResgateDeCreditoRepository();
            this.userRepo = new UserRepository();
            this.sobjectRepo = new SObjectRepository();
        }

        private void obterObjetos(){
            this.opportunityUpgrade = new OpportunityRepository().obterPorId(opportunityId);
            this.subscriptionAntiga = subscriptionRepo.obterPorId(opportunityUpgrade.Assinatura_para_Upgrade__c);
            this.quoteUpgrade = new QuoteRepository().obterPorIdOportunidade(opportunityUpgrade.Id);
            this.quoteLineUpgrade = new QuoteLineRepository().obterPorCotacao(new List<String>{quoteUpgrade.Id})[0];
        }

        public void iniciar() {
            try {
                System.debug('RealizarUpgrade');
                obterObjetos();
                CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo = calcularValoresAssinatura();
                realizarOperacoesSAP();
                realizarOperacoesVindi(outputsCalculo);
                realizarOperacoesSalesforce(outputsCalculo, this.quoteLineUpgrade, this.idCasoUpgrade);
                this.log.salvar();
            }
            catch (Exception e) {
                // se for uma oportunidade de upgrade de origem Comunidade, notifica o cliente do erro e realiza rollback no SF do que foi criado parcialmente. 
                if (oportunidadeOrigemComunidade()) {
                    notificarUsuarioFalhaUpgrade();
                    rollbackUpgrade();
                }

                this.log.excecaoSemSalvar(e);
                this.log.setContaId(this.opportunityUpgrade?.AccountId);
                this.log.salvar();
            }
        }

        private void cancelarAssetsAssinaturaAntiga(){
            List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL};
            List<Asset> assetsUpgrade =  this.assetRepo.obterPorManutencaoTemporaria((String)subscriptionAntiga.Id, assetStatus, (Integer)quoteLineUpgrade.SBQQ__Quantity__c);
            for(Asset assetParaUpgrade : assetsUpgrade){
                assetParaUpgrade.Status = AssetPickListsValues.CANCELADO_POR_UPGRADE;
                if(this.opportunityUpgrade.Assinatura_Para_Renovacao_Escolhida__c == OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL){
                    assetParaUpgrade.Manutencao_temporaria__c = true;
                }
            }
            this.assetRepo.atualizar(assetsUpgrade);
        }

        private SBQQ__Subscription__c criarNovaAssinatura(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo){

            SBQQ__Subscription__c novoSubscription = new SBQQ__Subscription__c();
            novoSubscription.DiariasNaoUtilizadas__c = quoteLineUpgrade.SBQQ__Quantity__c;
            novoSubscription.SBQQ__AdditionalDiscountAmount__c = quoteLineUpgrade.SBQQ__AdditionalDiscountAmount__c;
            novoSubscription.SBQQ__Account__c = subscriptionAntiga.SBQQ__Account__c;
            novoSubscription.SBQQ__Contract__c = subscriptionAntiga.SBQQ__Contract__c;
            novoSubscription.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novoSubscription.SBQQ__Product__c = quoteLineUpgrade.SBQQ__Product__c;
            novoSubscription.SBQQ__Quantity__c = quoteLineUpgrade.SBQQ__Quantity__c;
            novoSubscription.SBQQ__SubscriptionEndDate__c = subscriptionAntiga.SBQQ__EndDate__c;
            novoSubscription.SBQQ__SubscriptionStartDate__c = Date.today();
            novoSubscription.SBQQ__QuoteLine__c = quoteLineUpgrade.Id;
            novoSubscription.SBQQ__OriginalQuoteLine__c = quoteLineUpgrade.Id;
            novoSubscription.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novoSubscription.Status__c = SubscriptionPickListsValues.ATIVO;
            novoSubscription.SBQQ__NetPrice__c = quoteLineUpgrade.SBQQ__NetPrice__c;
            novoSubscription.SBQQ__ListPrice__c = quoteLineUpgrade.SBQQ__ListPrice__c;
            subscriptionRepo.cadastrar(novoSubscription);
            return novoSubscription;
        }

        private void atualizarAssinaturaAntiga(Boolean cancelarAssinatura, CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo){
            Decimal diariasRestantesPlanoAtual = subscriptionAntiga.SBQQ__Quantity__c - quoteLineUpgrade.SBQQ__Quantity__c;
			Decimal valorTotalLiquidoOriginal = subscriptionAntiga.Valor_Total_Liquido_da_Assinatura__c;
            
            subscriptionAntiga.DiariasNaoUtilizadas__c = diariasRestantesPlanoAtual;
            subscriptionAntiga.SBQQ__Quantity__c = diariasRestantesPlanoAtual;
            subscriptionAntiga.SBQQ__Account__c = opportunityUpgrade.AccountId;
            subscriptionAntiga.Status__c = cancelarAssinatura? SubscriptionPickListsValues.CANCELADO_POR_UPGRADE : subscriptionAntiga.Status__c;            
            subscriptionAntiga.SBQQ__NetPrice__c = diariasRestantesPlanoAtual == 0 ? 0 :
            outputsCalculo.novaMensalidadePlanoAtual / diariasRestantesPlanoAtual * outputsCalculo.totalCiclos;
            
            subscriptionAntiga.UnitPrice_SAP__c = diariasRestantesPlanoAtual == 0 ? outputsCalculo.saldoDevedor : (valorTotalLiquidoOriginal - (subscriptionAntiga.SBQQ__NetPrice__c * diariasRestantesPlanoAtual));
            subscriptionRepo.atualizar(subscriptionAntiga);
        }

        private boolean realizouUpgradeTotal(){
            return subscriptionAntiga.SBQQ__Quantity__c - quoteLineUpgrade.SBQQ__Quantity__c == 0;
        }

        private CalculadoraValoresAssinaturaUseCase.Resultado calcularValoresAssinatura(){

            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout(this.log);

            String assinaturaVindiId = subscriptionAntiga.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            String productItemVindiId = subscriptionAntiga.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;

            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem = response.obterProductItem(productItemVindiId);

            CalculadoraValoresAssinaturaUseCase calculadora;

            calculadora = new CalculadoraUpgradeAssinaturaUseCase(subscriptionAntiga, 
                                                                  (Integer)quoteLineUpgrade.SBQQ__Quantity__c, 
                                                                  productItem.cycles, 
                                                                  productItem.uses, 
                                                                  quoteLineUpgrade.SBQQ__ListPrice__c);
            
            calculadora.isentarMultaPermanenciaMinima();
            calculadora.isentarMultaNaoCompensatoria();

            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();

            return resultado;

        }

        private void realizarOperacoesVindi(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            UpgradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new UpgradeAssinaturaVindiUseCase.ParametrosProcesso();

            parametros.assinaturaId = subscriptionAntiga.Id;
            parametros.linhaNovaCotacao = quoteLineUpgrade;
            parametros.mensalidadePlanoUpgrade = outputsCalculo.mensalidadePlanoUpgrade;
            parametros.cicloAtual = outputsCalculo.cicloAtual;
            parametros.totalCiclos = outputsCalculo.totalCiclos;
            parametros.credito = outputsCalculo.credito;

            new UpgradeAssinaturaVindiUseCase(parametros, this.log).iniciar();
        }

        private void realizarOperacoesSAP(){
            try {
                Contract contrato = contractRepo.obterPor(subscriptionAntiga.SBQQ__Contract__c);
                AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contrato.Id_Assinatura_SAP__c);
        
                AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
                subscriptionStatus.Status = 'asOnHold';
                this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);
        
                AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
                List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
                for(AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.BlanketAgreements_ItemsLines){
                    if(item.ItemNo == subscriptionAntiga.SBQQ__Product__r.IdSAP__c){
                        Decimal PlannedQuantity = subscriptionAntiga.SBQQ__Quantity__c - quoteLineUpgrade.SBQQ__Quantity__c == 0 ?
                                                  1 : subscriptionAntiga.SBQQ__Quantity__c - quoteLineUpgrade.SBQQ__Quantity__c;
                        listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
                    }
                    if(item.ItemNo == quoteLineUpgrade.SBQQ__Product__r.IdSAP__c){
                        listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(quoteLineUpgrade.SBQQ__Quantity__c, 
                                                                                                        quoteLineUpgrade.SBQQ__NetPrice__c, 
                                                                                                        quoteLineUpgrade.SBQQ__ListPrice__c, 
                                                                                                        item));
                    }
                }
                subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
    
                this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionDados);
        
                subscriptionStatus.Status = 'asApproved';
                this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);
            } catch (Exception ex) {
                System.debug('Erro na integração com o SAP: ' + ex.getMessage());
                this.log.excecaoSemSalvar(ex);
            }
        }

        private void realizarOperacoesSalesforce(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo, SBQQ__QuoteLine__c quoteLineUpgrade, String idCasoUpgrade) {
            atualizarAssinaturaAntiga(realizouUpgradeTotal(), outputsCalculo);
            SBQQ__Subscription__c novoSubscription = criarNovaAssinatura(outputsCalculo);
            cancelarAssetsAssinaturaAntiga();		
            lancarEventoDeAtribuicaoDeCredito(idCasoUpgrade, quoteLineUpgrade, outputsCalculo);
            atualizarCasoUpgradeComunidade(novoSubscription.Id);
            new AssinaturaParaRenovacaoUseCase(subscriptionAntiga, novoSubscription, opportunityUpgrade).executar();
        }

        private void atualizarCasoUpgradeComunidade(Id assinaturaGeradaId) {
            if (this.opportunityUpgrade.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE) {
                Decimal valorDiariasUtilizadas = this.subscriptionAntiga.DiariasUtilizadas__c * this.subscriptionAntiga.SBQQ__NetPrice__c;
                
                Case c = new Case();
                c.Id = idCasoUpgrade;
                c.Assinatura_Gerada__c = assinaturaGeradaId;
                c.Saldo_Final__c = c.Saldo_Final__c != null ? c.Saldo_Final__c + valorDiariasUtilizadas : valorDiariasUtilizadas;               
                this.caseRepo.atualizar(c);
            }
        }

        private void notificarUsuarioFalhaUpgrade() {
            try {
                CustomNotificationType notificationType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Retorno_upgrade_plano'];
        
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('Upgrade de plano');
                notification.setBody(ERRO_UPGRADE);
                notification.setNotificationTypeId(notificationType.Id);
                notification.setTargetId('000000000000000AAA'); // fake ID para o cliente não ser redirecionado para uma página inválida.

                User user = this.userRepo.obterUsuarioPeloIdDaConta(this.opportunityUpgrade.AccountId);
                notification.send(new Set<String> { user.Id });
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
                this.log.setContaId(this.opportunityUpgrade?.AccountId);
                this.log.salvar();
            }
        }

        private void rollbackUpgrade() {
            Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(this.opportunityUpgrade?.AccountId);
            Set<SObject> listaAtualizacoesSalesforce = new Set<SObject>();

            // retorna sub pra ATIVO
            SBQQ__Subscription__c subAntiga = new SBQQ__Subscription__c();
            subAntiga.Id = this.subscriptionAntiga?.Id;
            subAntiga.Status__c = SubscriptionPickListsValues.ATIVO;
            listaAtualizacoesSalesforce.add(subAntiga);

            // retorna ativos para DISPONIVEL
            List<String> assetStatus = new List<String> { AssetPickListsValues.CANCELADO_POR_UPGRADE };
            List<Asset> assetsRetornados =  this.assetRepo.obterPorManutencaoTemporaria((String)subscriptionAntiga.Id, assetStatus, (Integer)quoteLineUpgrade.SBQQ__Quantity__c);
            List<Asset> assetsParaAtualizacao = new List<Asset>();
            for (Asset assetParaRollback : assetsRetornados) {
                Asset ativo = new Asset();
                ativo.Id = assetParaRollback.Id;
                ativo.Status = contratoPai?.Em_Carencia_Contratual__c ? AssetPickListsValues.INDISPONIVEL : AssetPickListsValues.DISPONIVEL;
                assetsParaAtualizacao.add(ativo);
            }

            if (!assetsParaAtualizacao.isEmpty()) {
                listaAtualizacoesSalesforce.addAll((List<SObject>) assetsParaAtualizacao);
            }

            // define a oportunidade criada como FECHADO PERDIDO
            Opportunity opUp = new Opportunity();
            opUp.Id = this.opportunityUpgrade.Id;
            opUp.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
            opUp.Motivo_do_Insucesso__c = OpportunityPickListsValues.FALHA_PROCESSO_UPGRADE;
            listaAtualizacoesSalesforce.add(opUp);

            // finaliza o caso de upgrade
            Case casoUp = new Case();
            casoUp.Id = this.idCasoUpgrade;
            casoUp.Description = 'Caso finalizado pois o tempo de execução do processo foi excedido.';
            casoUp.Status = CasePickListsValues.FINALIZADO;
            listaAtualizacoesSalesforce.add(casoUp);

            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            sobjectRepo.atualizar(listaOrganizada);
        }

        private Boolean oportunidadeOrigemComunidade() {
            return this.opportunityUpgrade.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE;
        }

        private void lancarEventoDeAtribuicaoDeCredito(String casoId, SBQQ__QuoteLine__c quoteLineUpgrade, CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
            event.CasoId__c = casoId;
            event.Credito__c = outputsCalculo.credito;
            event.Preco_Lista__c = quoteLineUpgrade.SBQQ__ListPrice__c;
            event.Ciclo_Atual__c = outputsCalculo.cicloAtual;
            event.Total_Ciclos__c = outputsCalculo.totalCiclos;
            event.Quantidade__c = quoteLineUpgrade.SBQQ__Quantity__c;
            event.Reducao__c = false;
            
            Database.SaveResult sr = EventBus.publish(event);    
        }
    }
}
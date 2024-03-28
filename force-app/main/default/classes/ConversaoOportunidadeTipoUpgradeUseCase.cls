public class ConversaoOportunidadeTipoUpgradeUseCase {

    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public ConversaoOportunidadeTipoUpgradeUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity opt : newRecordList) {
            if (ganhouOportunidadeDeUpgrade(opt)) {
                realizarUpgradeAsync(opt.Id, (String) opt.Caso_de_Upgrade__c);
            }
        }
    }

    public Boolean ganhouOportunidadeDeUpgrade(Opportunity opt) {
        return opt.StageName == OpportunityPickListsValues.FECHADOGANHO && 
               oldRecordMap.get(opt.Id).StageName != opt.StageName &&
               opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.UPGRADE_PLANO;
    }
    
    @future(callout=true)
    public static void realizarUpgradeAsync(String opportunityId, String idCasoUpgrade) {
        new RealizarUpgrade(opportunityId, idCasoUpgrade).iniciar();
    }

    public class RealizarUpgrade {
        String opportunityId;
        String idCasoUpgrade;

        Opportunity opportunityUpgrade;
        SBQQ__Subscription__c subscriptionAntiga;
        SBQQ__Quote__c quoteUpgrade;
        SBQQ__QuoteLine__c quoteLineUpgrade;
        
        AssetRepository assetRepo;
        CartaDeCreditoRepository cartaRepo;
        CaseRepository caseRepo;
        QuoteLineRepository quoteLineRepo;
        ResgateRepository resgateRepo;
        ResgateDeCreditoRepository resgateCreditoRepo;
        SubscriptionRepository subscriptionRepo;
        SObjectRepository sobjectRepo;
        UserRepository userRepo;

        Log log;
        
        private final String ERRO_UPGRADE = 'Não foi possível finalizar o upgrade do seu plano. Tente novamente ou entre em contato com a nossa central de atendimento.';

        public RealizarUpgrade(String opportunityId, String idCasoUpgrade) {
            this.opportunityId = opportunityId;
            this.idCasoUpgrade = idCasoUpgrade;
            this.log = new Log();

            this.assetRepo = new AssetRepository();
            this.cartaRepo = new CartaDeCreditoRepository();
            this.caseRepo = new CaseRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.resgateRepo = new ResgateRepository();
            this.resgateCreditoRepo = new ResgateDeCreditoRepository();
            this.subscriptionRepo = new SubscriptionRepository();
            this.sobjectRepo = new SObjectRepository();
            this.userRepo = new UserRepository();
        }

        public void iniciar() {
            try {
                obterObjetos();

                CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo = calcularValoresAssinatura();
                
                realizarOperacoesSAP();
                realizarOperacoesVindi(outputsCalculo);
                realizarOperacoesSalesforce(outputsCalculo);
            } catch (Exception e) {
                // se for uma oportunidade de upgrade de origem Comunidade, notifica o cliente do erro e realiza rollback no SF do que foi criado parcialmente. 
                if (oportunidadeOrigemComunidade()) {
                    notificarUsuarioFalhaUpgrade();
                    rollbackUpgrade();
                }

                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.opportunityUpgrade.AccountId);
                this.log.salvar();
            }
        }        

        private void obterObjetos() {
            this.opportunityUpgrade = new OpportunityRepository().obterPorId(this.opportunityId);
            this.quoteUpgrade = new QuoteRepository().obterPorIdOportunidade(this.opportunityUpgrade.Id);
            this.quoteLineUpgrade = this.quoteLineRepo.obterPorCotacao(new List<String> { this.quoteUpgrade.Id })[0];
            this.subscriptionAntiga = this.subscriptionRepo.obterPorId(this.opportunityUpgrade.Assinatura_para_Upgrade__c);
        }

        private void cancelarAssetsAssinaturaAntiga(){
            List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
            List<Asset> assetsUpgrade =  this.assetRepo.obterPorManutencaoTemporaria((String) this.subscriptionAntiga.Id, assetStatus, (Integer) this.quoteLineUpgrade.SBQQ__Quantity__c);
            for (Asset assetParaUpgrade : assetsUpgrade) {
                assetParaUpgrade.Status = AssetPickListsValues.CANCELADO_POR_UPGRADE;
                
                if (this.opportunityUpgrade.Assinatura_Para_Renovacao_Escolhida__c == OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL) {
                    assetParaUpgrade.Manutencao_temporaria__c = true;
                }
            }

            this.assetRepo.atualizar(assetsUpgrade);
        }

        private SBQQ__Subscription__c criarNovaAssinatura(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            SBQQ__Subscription__c novoSubscription = new SBQQ__Subscription__c();
            novoSubscription.DiariasNaoUtilizadas__c = this.quoteLineUpgrade.SBQQ__Quantity__c;
            novoSubscription.SBQQ__AdditionalDiscountAmount__c = this.quoteLineUpgrade.SBQQ__AdditionalDiscountAmount__c;
            novoSubscription.SBQQ__Account__c = this.subscriptionAntiga.SBQQ__Account__c;
            novoSubscription.SBQQ__Contract__c = this.subscriptionAntiga.SBQQ__Contract__c;
            novoSubscription.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novoSubscription.SBQQ__Product__c = this.quoteLineUpgrade.SBQQ__Product__c;
            novoSubscription.SBQQ__Quantity__c = this.quoteLineUpgrade.SBQQ__Quantity__c;
            novoSubscription.SBQQ__SubscriptionEndDate__c = this.subscriptionAntiga.SBQQ__EndDate__c;
            novoSubscription.SBQQ__SubscriptionStartDate__c = Date.today();
            novoSubscription.SBQQ__QuoteLine__c = this.quoteLineUpgrade.Id;
            novoSubscription.SBQQ__OriginalQuoteLine__c = this.quoteLineUpgrade.Id;
            novoSubscription.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novoSubscription.Status__c = SubscriptionPickListsValues.ATIVO;
            novoSubscription.SBQQ__NetPrice__c = this.quoteLineUpgrade.SBQQ__NetPrice__c;
            novoSubscription.SBQQ__ListPrice__c = this.quoteLineUpgrade.SBQQ__ListPrice__c;
            return (SBQQ__Subscription__c) this.subscriptionRepo.cadastrar(novoSubscription);
        }

        private void atualizarAssinaturaAntiga(Boolean cancelarAssinatura, CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo){
            Decimal diariasRestantesPlanoAtual = this.subscriptionAntiga.SBQQ__Quantity__c - this.quoteLineUpgrade.SBQQ__Quantity__c;
			Decimal valorTotalLiquidoOriginal = this.subscriptionAntiga.Valor_Total_Liquido_da_Assinatura__c;
            
            this.subscriptionAntiga.DiariasNaoUtilizadas__c = diariasRestantesPlanoAtual;
            this.subscriptionAntiga.SBQQ__Quantity__c = diariasRestantesPlanoAtual;
            this.subscriptionAntiga.SBQQ__Account__c = this.opportunityUpgrade.AccountId;
            this.subscriptionAntiga.Status__c = cancelarAssinatura? SubscriptionPickListsValues.CANCELADO_POR_UPGRADE : this.subscriptionAntiga.Status__c;            
            
            this.subscriptionAntiga.SBQQ__NetPrice__c = diariasRestantesPlanoAtual == 0 ? 0 :
                                                     outputsCalculo.novaMensalidadePlanoAtual / diariasRestantesPlanoAtual * outputsCalculo.totalCiclos;
            
            this.subscriptionAntiga.UnitPrice_SAP__c = diariasRestantesPlanoAtual == 0 ? outputsCalculo.saldoDevedor : 
                                                        (valorTotalLiquidoOriginal - (this.subscriptionAntiga.SBQQ__NetPrice__c * diariasRestantesPlanoAtual));

            this.subscriptionRepo.atualizar(this.subscriptionAntiga);
        }

        private boolean realizouUpgradeTotal(){
            return this.subscriptionAntiga.SBQQ__Quantity__c - this.quoteLineUpgrade.SBQQ__Quantity__c == 0;
        }

        private CalculadoraValoresAssinaturaUseCase.Resultado calcularValoresAssinatura() {
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout(this.log);

            String assinaturaVindiId = this.subscriptionAntiga.SBQQ__Account__r.Id_Assinatura_Vindi__c;
            String productItemVindiId = this.subscriptionAntiga.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;

            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem = response.obterProductItem(productItemVindiId);

            CalculadoraValoresAssinaturaUseCase calculadora;

            calculadora = new CalculadoraUpgradeAssinaturaUseCase(this.subscriptionAntiga, 
                                                                  (Integer) this.quoteLineUpgrade.SBQQ__Quantity__c, 
                                                                  productItem.cycles, 
                                                                  productItem.uses, 
                                                                  this.quoteLineUpgrade.SBQQ__ListPrice__c);
            
            calculadora.isentarMultaPermanenciaMinima();
            calculadora.isentarMultaNaoCompensatoria();

            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();

            return resultado;
        }

        private void realizarOperacoesSAP() {
            Contract contratoFilho = new ContractRepository().obterPor(this.subscriptionAntiga.SBQQ__Contract__c);
            new UpgradeAssinaturaSAPUseCase(this.subscriptionAntiga, this.quoteLineUpgrade, contratoFilho, this.log).executar();
        }

        private void realizarOperacoesVindi(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            UpgradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new UpgradeAssinaturaVindiUseCase.ParametrosProcesso();

            parametros.mensalidadePlanoUpgrade = outputsCalculo.mensalidadePlanoUpgrade;
            parametros.cicloAtual = outputsCalculo.cicloAtual;
            parametros.totalCiclos = outputsCalculo.totalCiclos;
            parametros.credito = outputsCalculo.credito;

            new UpgradeAssinaturaVindiUseCase(parametros, this.subscriptionAntiga, this.quoteLineUpgrade, this.log).executar();
        }

        private void realizarOperacoesSalesforce(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            atualizarLinhaCotacaoUpgrade();
            atualizarAssinaturaAntiga(realizouUpgradeTotal(), outputsCalculo);
            cancelarAssetsAssinaturaAntiga();		
            SBQQ__Subscription__c novoSubscription = criarNovaAssinatura(outputsCalculo);
            atualizarCasoUpgradeComunidade(novoSubscription.Id);
            lancarEventoDeAtribuicaoDeCredito(outputsCalculo);
            new AssinaturaParaRenovacaoUseCase(this.subscriptionAntiga, novoSubscription, this.opportunityUpgrade).executar();
        }

        /* atualiza o QuoteLine de acordo com os códigos retornados das APIs SAP e Vindi */
        private void atualizarLinhaCotacaoUpgrade() {
            SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
            linha.Id = this.quoteLineUpgrade.Id;
            linha.IdVindiItemAssinatura__c = this.quoteLineUpgrade.IdVindiItemAssinatura__c;
            linha.DocEntry__c = this.quoteLineUpgrade.DocEntry__c;
            linha.DocNum__c = this.quoteLineUpgrade.DocNum__c;
            linha.TransNum__c = this.quoteLineUpgrade.TransNum__c;
            this.quoteLineRepo.atualizar(linha);
        }

        private void atualizarCasoUpgradeComunidade(Id assinaturaGeradaId) {
            if (this.opportunityUpgrade.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE) {
                Decimal valorDiariasUtilizadas = this.subscriptionAntiga.DiariasUtilizadas__c * this.subscriptionAntiga.SBQQ__NetPrice__c;
                
                Case c = new Case();
                c.Id = this.idCasoUpgrade;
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
            List<Asset> assetsRetornados =  this.assetRepo.obterPorManutencaoTemporaria((String) this.subscriptionAntiga.Id, assetStatus, (Integer) this.quoteLineUpgrade.SBQQ__Quantity__c);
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
            opUp.Id = this.opportunityId;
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
            this.sobjectRepo.atualizar(listaOrganizada);
        }

        private Boolean oportunidadeOrigemComunidade() {
            return this.opportunityUpgrade.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE;
        }

        private void lancarEventoDeAtribuicaoDeCredito(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
            event.CasoId__c = this.idCasoUpgrade;
            event.Preco_Lista__c = this.quoteLineUpgrade.SBQQ__ListPrice__c;
            event.Quantidade__c = this.quoteLineUpgrade.SBQQ__Quantity__c;
            event.Credito__c = outputsCalculo.credito;
            event.Ciclo_Atual__c = outputsCalculo.cicloAtual;
            event.Total_Ciclos__c = outputsCalculo.totalCiclos;
            event.Reducao__c = false;
            
            Database.SaveResult sr = EventBus.publish(event);    
        }
    }
}
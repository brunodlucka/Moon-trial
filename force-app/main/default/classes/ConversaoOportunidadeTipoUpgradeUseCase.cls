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

        Case casoUpgrade;
        Opportunity opportunityUpgrade;
        SBQQ__Subscription__c subscriptionAntiga;
        SBQQ__Subscription__c novoSubscription;
        SBQQ__Quote__c quoteUpgrade;
        SBQQ__QuoteLine__c quoteLineUpgrade;
        SBQQ__QuoteLine__c quoteLineAtual;

        ItemDeManutencaoFactory factoryItemDeManutencao;
        List<Item_de_manutencao__c> itensDeManutencao;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual;
        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo;
        Item_de_manutencao__c itemDeManutencaoValoresPagos;
        Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;
        
        Carta_de_Credito__c cartaDeCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito;
        
        AssetRepository assetRepo;
        CartaDeCreditoRepository cartaRepo;
        CaseRepository caseRepo;
        QuoteLineRepository quoteLineRepo;
        ResgateRepository resgateRepo;
        ResgateDeCreditoRepository resgateCreditoRepo;
        SubscriptionRepository subscriptionRepo;
        SObjectRepository sobjectRepo;
        UserRepository userRepo;
        ItemDeManutencaoRepository itemDeManutRepo;

        Log log;
        
        private final String ERRO_UPGRADE = 'Não foi possível finalizar o upgrade do seu plano. Tente novamente ou entre em contato com a nossa central de atendimento.';
        private final String SUCESSO_UPGRADE = 'Seu upgrade de plano foi concluído com sucesso. Você já pode utilizar suas novas diárias a partir de agora.';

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
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
        }

        public void iniciar() {
            try {
                obterObjetos();

                CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo = calcularValoresAssinatura();    

                realizarOperacoesSalesforce(outputsCalculo);
                
                if (oportunidadeOrigemComunidade()) {
                    notificarUsuarioFinalizacaoUpgrade(false);
                }
            } catch (Exception e) {
                System.debug('Exception ConversaoOptTipoUpgrade >>> ' + e.getMessage());
                System.debug(e.getStackTraceString());

                if (oportunidadeOrigemComunidade()) {
                    notificarUsuarioFinalizacaoUpgrade(true);
                }
                rollbackAtivosEmProcessamento();
                fecharOportunidadePorFalha();
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.opportunityUpgrade.AccountId);
                this.log.salvar();
            }
        }        

        private void obterObjetos() {
            this.opportunityUpgrade = new OpportunityRepository().obterPorId(this.opportunityId);
            this.quoteUpgrade = new QuoteRepository().obterPorIdOportunidade(this.opportunityUpgrade.Id);
            this.subscriptionAntiga = this.subscriptionRepo.obterPorId(this.opportunityUpgrade.Assinatura_para_Upgrade__c);
            this.casoUpgrade = this.caseRepo.obterPorId(this.idCasoUpgrade);

            List<SBQQ__QuoteLine__c> quoteLines = this.quoteLineRepo.obterPorCotacao(new List<String> { this.quoteUpgrade.Id });

            for (SBQQ__QuoteLine__c qL : quoteLines) {
                if (qL.SBQQ__Number__c == 1) this.quoteLineUpgrade = qL;
                if (qL.SBQQ__Number__c == 2) this.quoteLineAtual = qL;

                if (this.quoteLineAtual != null && this.quoteLineUpgrade != null) { break; }
            }
        }

        private void cancelarAssetsAssinaturaAntiga(){
            List<String> assetStatus = new List<String> { AssetPickListsValues.EM_PROCESSAMENTO };
            List<Asset> assetsUpgrade =  this.assetRepo.obterPorManutencaoTemporaria((String) this.subscriptionAntiga.Id, assetStatus, (Integer) this.quoteLineUpgrade.SBQQ__Quantity__c);
            for (Asset assetParaUpgrade : assetsUpgrade) {
                assetParaUpgrade.Status = AssetPickListsValues.CANCELADO_POR_UPGRADE;
            }

            this.assetRepo.atualizar(assetsUpgrade);
        }

        private SBQQ__Subscription__c criarNovaAssinatura(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            this.novoSubscription = new SBQQ__Subscription__c();
            this.novoSubscription.DiariasNaoUtilizadas__c = this.quoteLineUpgrade.SBQQ__Quantity__c;
            this.novoSubscription.SBQQ__Account__c = this.subscriptionAntiga.SBQQ__Account__c;
            this.novoSubscription.SBQQ__Contract__c = this.subscriptionAntiga.SBQQ__Contract__c;
            this.novoSubscription.SBQQ__Product__c = this.quoteLineUpgrade.SBQQ__Product__c;
            this.novoSubscription.SBQQ__Quantity__c = this.quoteLineUpgrade.SBQQ__Quantity__c;
            this.novoSubscription.SBQQ__SubscriptionStartDate__c = Date.today();
            this.novoSubscription.SBQQ__QuoteLine__c = this.quoteLineUpgrade.Id;
            this.novoSubscription.SBQQ__OriginalQuoteLine__c = this.quoteLineUpgrade.Id;
            this.novoSubscription.Status__c = SubscriptionPickListsValues.ATIVO;
            this.novoSubscription.SBQQ__NetPrice__c = this.quoteLineUpgrade.SBQQ__NetPrice__c;
            this.novoSubscription.SBQQ__ListPrice__c = this.quoteLineUpgrade.SBQQ__ListPrice__c;
            return (SBQQ__Subscription__c) this.subscriptionRepo.cadastrar(this.novoSubscription);
        }

        private void atualizarAssinaturaAntiga(Boolean cancelarAssinatura, CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            Decimal diariasRestantesPlanoAtual = this.subscriptionAntiga.SBQQ__Quantity__c - this.quoteLineUpgrade.SBQQ__Quantity__c;

            this.subscriptionAntiga.QuoteLineAnterior__c = this.subscriptionAntiga.SBQQ__QuoteLine__c;
            this.subscriptionAntiga.SBQQ__QuoteLine__c = this.quoteLineAtual.Id;
            this.subscriptionAntiga.SBQQ__Quantity__c = diariasRestantesPlanoAtual;
            this.subscriptionAntiga.Status__c = diariasRestantesPlanoAtual > 0 ? SubscriptionPickListsValues.ATIVO : SubscriptionPickListsValues.CANCELADO_POR_UPGRADE;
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
<<<<<<< HEAD
=======

            CalcularPeriodosConsumadosUseCase calcularPeriodosConsumadosUseCase = new CalcularPeriodosConsumadosUseCase(this.log, assinaturaVindiId, productItem);
            productItem = calcularPeriodosConsumadosUseCase.calcular();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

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

        private void realizarOperacoesSalesforce(CalculadoraValoresAssinaturaUseCase.Resultado outputsCalculo) {
            Savepoint sp = Database.setSavepoint();

            try {
                criarNovaAssinatura(outputsCalculo);
                criarCreditosEDebitos(outputsCalculo);
                atualizarDescontosRetencao();
                atualizarAssinaturaAntiga(realizouUpgradeTotal(), outputsCalculo);
                cancelarAssetsAssinaturaAntiga();		
                new AssinaturaParaRenovacaoUseCase(this.subscriptionAntiga, this.novoSubscription, this.opportunityUpgrade).executar();
                lancarEventoDePlataformaUpgradeAsync();
            } catch (Exception ex) {
                System.debug('Exception ConversaoOptTipoUpgrade >>> ' + ex.getMessage());
                System.debug(ex.getStackTraceString());
                
                Database.rollback(sp);
                throw ex;
            }
        }

        private void notificarUsuarioFinalizacaoUpgrade(Boolean erro) {
            try {
                CustomNotificationType notificationType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Retorno_upgrade_plano'];
        
                String notifyBody = erro ? ERRO_UPGRADE : SUCESSO_UPGRADE;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('Upgrade de plano');
                notification.setBody(notifyBody);
                notification.setNotificationTypeId(notificationType.Id);
                notification.setTargetId('000000000000000AAA'); // fake ID para o cliente não ser redirecionado para uma página inválida.

                if (!Test.isRunningTest()) {
                    User user = this.userRepo.obterUsuarioPeloIdDaConta(this.opportunityUpgrade.AccountId);
                    notification.send(new Set<String> { user.Id });
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
                this.log.setContaId(this.opportunityUpgrade?.AccountId);
                this.log.salvar();
            }
        }

        private void fecharOportunidadePorFalha() {
            Set<SObject> listaAtualizacoesSalesforce = new Set<SObject>();

            // define a oportunidade criada como FECHADO PERDIDO
            Opportunity opUp = new Opportunity();
            opUp.Id = this.opportunityId;
            opUp.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
            opUp.Motivo_do_Insucesso__c = OpportunityPickListsValues.FALHA_PROCESSO_UPGRADE;
            opUp.Bypass_Validacao__c = true;
            listaAtualizacoesSalesforce.add(opUp);

            // finaliza o caso de upgrade
            this.casoUpgrade.Description = 'Caso finalizado pois o tempo de execução do processo foi excedido.';
            this.casoUpgrade.Status = CasePickListsValues.FINALIZADO;
            listaAtualizacoesSalesforce.add(this.casoUpgrade);

            List<SObject> listaOrganizada = new List<SObject> (listaAtualizacoesSalesforce);
            listaOrganizada.sort();
            this.sobjectRepo.atualizar(listaOrganizada);
        }

        private Boolean oportunidadeOrigemComunidade() {
            return this.opportunityUpgrade.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE;
        }

        private void criarCreditosEDebitos(CalculadoraValoresAssinaturaUseCase.Resultado outputCalc) {
            List<Item_de_manutencao__c> itensDeManutencao = new List<Item_de_manutencao__c>();
    
            this.factoryItemDeManutencao = new ItemDeManutencaoFactory(this.subscriptionAntiga, this.casoUpgrade);
    
            Decimal creditoInicial = outputCalc.credito.setScale(2, RoundingMode.DOWN);
            Decimal valorPagoTotal = outputCalc.valorPago;
            Integer ciclosPagos = outputCalc.ciclosPagos.intValue();
            
            if (creditoInicial > 0) {
                // cria a carta de crédito com valor inicial
                CartaDeCreditoFactory.Parametros parametrosCarta = new CartaDeCreditoFactory.Parametros();
                parametrosCarta.caso = this.casoUpgrade;
                parametrosCarta.credito = creditoInicial;
                Carta_de_Credito__c cartaCreditoUpgrade = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoParaUpgradeDowngrade();
                this.cartaRepo.cadastrar(cartaCreditoUpgrade);
    
                if (cartaCreditoUpgrade.Id != null) {
                    Decimal creditoParaAbater = creditoInicial;
    
                    CalcularAbatimentoAssinaturaUseCase calculadora = new CalcularAbatimentoAssinaturaUseCase(this.subscriptionAntiga.SBQQ__QuoteLine__r, this.quoteLineUpgrade, this.casoUpgrade, creditoParaAbater, this.quoteLineUpgrade.SBQQ__DefaultSubscriptionTerm__c.intValue(), 0, this.quoteLineAtual.SBQQ__Quantity__c.intValue(), this.quoteLineUpgrade.SBQQ__Quantity__c.intValue());
                    calculadora.executar();
    
                    // cria o resgate de consumo de credito para vincular aos resgates de credito
                    Resgate__c resgate = new ResgateFactory().criarResgate(cartaCreditoUpgrade, ResgateTipoDeRegistro.CONSUMO_CREDITO);
                    this.resgateRepo.cadastrar(resgate);
    
                    if (resgate.Id != null) {
                        List<Resgate_de_Credito__c> resgatesDeCredito = new List<Resgate_de_Credito__c>();
    
                        if (calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual != null) {
                            this.itemDeManutencaoAbatimentoMensalProdutoAtual = calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual;
                            this.itemDeManutencaoAbatimentoMensalProdutoAtual.CartaDeCredito__c = cartaCreditoUpgrade.Id;
                            itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalProdutoAtual);
                            resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL, cartaCreditoUpgrade.Id, resgate.Id, cartaCreditoUpgrade.Conta__c, this.itemDeManutencaoAbatimentoMensalProdutoAtual.ValorTotal__c));
                        }
    
                        if (calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoNovo != null) {
                            this.itemDeManutencaoAbatimentoMensalProdutoNovo = calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoNovo;
                            this.itemDeManutencaoAbatimentoMensalProdutoNovo.CartaDeCredito__c = cartaCreditoUpgrade.Id;
                            itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalProdutoNovo);
                            resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO, cartaCreditoUpgrade.Id, resgate.Id, cartaCreditoUpgrade.Conta__c, this.itemDeManutencaoAbatimentoMensalProdutoNovo.ValorTotal__c));
                        }
    
                        if (!resgatesDeCredito.isEmpty()) this.resgateCreditoRepo.cadastrar(resgatesDeCredito);
                    }
    
                    this.itemDeManutencaoValoresPagos = this.factoryItemDeManutencao.definirItemValoresPagos(valorPagoTotal, ciclosPagos, this.subscriptionAntiga.SBQQ__Quantity__c.intValue(), creditoInicial);
                    this.itemDeManutencaoValoresPagos.CartaDeCredito__c = cartaCreditoUpgrade.Id;
                    itensDeManutencao.add(this.itemDeManutencaoValoresPagos);
                }
            }

            this.itemDeManutencaoDiariasReduzidas = this.factoryItemDeManutencao.definirItemDiariasReduzidas(this.subscriptionAntiga.SBQQ__NetPrice__c, this.quoteLineUpgrade.SBQQ__Quantity__c.intValue(), outputCalc.cicloAtual, outputCalc.totalCiclos);
            itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);
    
            if (!itensDeManutencao.isEmpty()) this.itemDeManutRepo.cadastrar(itensDeManutencao);
        }    
    
        private void atualizarDescontosRetencao() {
            List<Item_de_manutencao__c> descontosRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(this.subscriptionAntiga.Id);
            List<Item_de_manutencao__c> descontosRetencaoParaAtualizar = new List<Item_de_manutencao__c>();
    
            if (this.quoteLineAtual.SBQQ__Quantity__c > 0) {
                for (Item_de_manutencao__c desconto : descontosRetencao) {
                    Decimal valorUtilizado = desconto.ValorUtilizado__c ?? 0;
                    Decimal novoValorTotal = this.subscriptionAntiga.SBQQ__NetPrice__c * this.quoteLineAtual.SBQQ__Quantity__c / this.subscriptionAntiga.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c * (desconto.ValorPercentual__c / 100) * desconto.CiclosRestantes__c;
                    desconto.ValorTotal__c = novoValorTotal + valorUtilizado;
                    desconto.Valor__c = desconto.ValorTotal__c / desconto.CiclosTotais__c;
                    descontosRetencaoParaAtualizar.add(desconto);
                }
            }
    
            if (!descontosRetencaoParaAtualizar.isEmpty()) this.itemDeManutRepo.atualizar(descontosRetencaoParaAtualizar);
        }

        private Resgate_de_Credito__c gerarResgateCredito(Id tipoDeRegistroId, Id cartaCreditoId, Id resgateId, Id contaId, Decimal valor) {
            return new Resgate_de_Credito__c(
                RecordTypeId = tipoDeRegistroId,
                Carta_de_credito__c = cartaCreditoId,
                Resgate__c = resgateId,
                Conta__c = contaId,
                Valor_resgatado__c = valor
            );
        }

        private void lancarEventoDePlataformaUpgradeAsync() {
            UpgradeAsync__e event = new UpgradeAsync__e();
            event.AssinaturaAtual__c = this.subscriptionAntiga.Id;
            event.AssinaturaNova__c = this.novoSubscription.Id;
            event.Caso__c = this.casoUpgrade.Id;            
            EventBus.publish(event);
        }

        private void rollbackAtivosEmProcessamento() {
            List<String> assetStatus = new List<String> { AssetPickListsValues.EM_PROCESSAMENTO };
            List<Asset> assetsUpgrade =  this.assetRepo.obterPorManutencaoTemporaria((String) this.subscriptionAntiga.Id, assetStatus, (Integer) this.quoteLineUpgrade.SBQQ__Quantity__c);
            for (Asset assetParaUpgrade : assetsUpgrade) {
                assetParaUpgrade.Status = AssetPickListsValues.DISPONIVEL;
            }

            this.assetRepo.atualizar(assetsUpgrade);
        }
    }
}
/**
 * Classe utilizada para finalizar a migração dos novos planos.
 * 2 cenários de migração são tratados nessa classe (Assinaturas que ja foram renovadas e assinaturas vigentes).
 * A assinatura atual é migrada no SF antes pela classe ExecutarMigracaoPlano e depois repassada para essa classe.
 * Para assinaturas renovadas, o procedimento executado é:
 *      1 - Atualiza o contrato guarda-chuva no SAP e cria o parcelão com o novo produto.
 *      2 - Registra no BigObject MigracaoPlanoRealizado a assinatura atual que foi atualizada e o caso de migração criado.
 *      3 - Atualiza a linha de cotação assinatura com os IDs gerados no SAP.
 * Para assinaturas vigentes, o procedimento executado é:
 *      1 - Obter Preview da Vindi para obter os ciclos restantes e o valor de desconto restante.
 *      2 - Se possuir ciclos restantes, inativa o produto da assinatura atual na Vindi.
 *      3 - Se possuir ciclos restantes, cria o novo produto da nova assinatura na Vindi (com valor de desconto se possuir).
 *      4 - Atualiza o contrato guarda-chuva no SAP e cria o parcelão com o novo produto.
 *      5 - Registra no BigObject MigracaoPlanoRealizado a assinatura atual, a nova assinatura e o caso de migração criado.
 *      6 - Atualiza a linha de cotação da nova assinatura com o ID do product item criado e os IDs gerados no SAP.
 * Autor: Leonardo Barão
 * Data: 23/09/2024
 */
public class FinalizarMigracaoPlanoUseCase {

    @future(callout=true) 
    public static void executarAsync(Id assinaturaAtualId, Id assinaturaNovaId, Id casoId) {
        new FinalizarMigracaoPlano(assinaturaAtualId, assinaturaNovaId, casoId).executar();
    }

    public class FinalizarMigracaoPlano {
        SBQQ__Subscription__c subAtual;
        SBQQ__Subscription__c subNova;
        Id casoMigracaoId;

        String docEntry;
        String docNum;
        String transNum;

        String novoProductItemVindiId;
        Boolean manutencaoRealizadaVindi;
        Boolean manutencaoRealizadaSAP;
        Decimal ciclosRestantes;
        Decimal valorDescontoRestante;
        Decimal valorProductItemAtual;
        public List<MigracaoPlanoVindi__b> itensMigracaoVindi;

        // campos controle Vindi
        Boolean ocorreuFalhaInativacao;
        Boolean ocorreuFalhaNaCriacaoDoProductItem;
        Boolean ocorreuFalhaNaCriacaoDoDesconto;

        // campos controle SAP
        Boolean ocorreuFalhaAtualizacaoContratoGuardaChuva;
        Boolean ocorreuFalhaCriacaoParcelao;

        Log log;
        TokenSAP token;
        SubscriptionRepository subRepo;
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
        DescontoAssinaturaVindiCallout descontoVindiCallout;
        AssinaturaSAPCallout assinaturaSAPCallout;
    
        public FinalizarMigracaoPlano(Id assinaturaAtualId, Id assinaturaNovaId, Id casoId) {
            this.casoMigracaoId = casoId;
            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
            this.descontoVindiCallout = new DescontoAssinaturaVindiCallout(this.log);
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);

            this.subRepo = new SubscriptionRepository();
            this.subAtual = this.subRepo.obterPorId(assinaturaAtualId);
            this.subNova = this.subRepo.obterPorId(assinaturaNovaId);
            this.manutencaoRealizadaVindi = false;
            this.manutencaoRealizadaSAP = false;
            this.ocorreuFalhaInativacao = false;
            this.ocorreuFalhaNaCriacaoDoDesconto = false;
            this.ocorreuFalhaNaCriacaoDoProductItem = false;
            this.ocorreuFalhaAtualizacaoContratoGuardaChuva = false;
            this.ocorreuFalhaCriacaoParcelao = false;
            this.ciclosRestantes = 0;
            this.valorDescontoRestante = 0;
            this.valorProductItemAtual = 0;
        }

        public void executar() {
            try {
                if (assinaturaRenovada()) {
                    realizarOperacoesSAP();
                    registrarMigracaoRealizada();
                    atualizarNovaLinhaCotacao();
                } else {
                    obterPreviewVindi();

                    if (this.ciclosRestantes > 0) realizarOperacoesVindi();
                    
                    realizarOperacoesSAP();
                    registrarMigracaoRealizada();
                    atualizarNovaLinhaCotacao();
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.subAtual.SBQQ__Account__c);
                this.log.salvar();
            }
        }

        private void obterPreviewVindi() {
            if (!Test.isRunningTest()) this.itensMigracaoVindi = [SELECT 
                                                                    Assinatura__c, 
                                                                    ProductItemId__c,
                                                                    CiclosUtilizados__c, 
                                                                    Ciclos__c, 
                                                                    ValorDescontoRestante__c,
                                                                    ValorProductItem__c
                                                                FROM MigracaoPlanoVindi__b
                                                                WHERE Assinatura__c =: this.subAtual.Id];

            for (MigracaoPlanoVindi__b item : this.itensMigracaoVindi) {
                if ((item.Ciclos__c - item.CiclosUtilizados__c) > this.ciclosRestantes) {
                    this.ciclosRestantes = item.Ciclos__c - item.CiclosUtilizados__c;
                }

                this.valorDescontoRestante += item.ValorDescontoRestante__c ?? 0;
                this.valorProductItemAtual = item.ValorProductItem__c;
            }
        }

        private void realizarOperacoesVindi() {
            inativarProductItemAtual();
            cadastrarNovoProductItem();
        }

        private void realizarOperacoesSAP() {
            if (this.subNova.SBQQ__Contract__r.Id_Assinatura_SAP__c != null) {
                atualizarContratoGuardaChuva();
            }

            criarParcelao();
        }

        private void atualizarContratoGuardaChuva() {
            try {
                AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.subNova.SBQQ__Contract__r.Id_Assinatura_SAP__c);
    
                AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
                subscriptionStatus.Status = 'asOnHold';
                this.assinaturaSAPCallout.atualizar(this.subNova.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);

                AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
                List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
                for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                    if (item.ItemNo == this.subNova.SBQQ__Product__r.IdSAP__c) {
                        AssinaturaSAPCallout.BlanketAgreementsItemsLine itemContrato = new AssinaturaSAPCallout.BlanketAgreementsItemsLine();
                        itemContrato.ItemNo = item.ItemNo;
                        itemContrato.ItemDescription = item.ItemDescription;
                        itemContrato.ItemGroup = item.ItemGroup;
                        itemContrato.AgreementRowNumber = item.AgreementRowNumber;
                        itemContrato.PlannedQuantity = this.subNova.SBQQ__Quantity__c;
                        itemContrato.UnitPrice = this.subNova.SBQQ__QuoteLine__r.SBQQ__NetPrice__c;
                        itemContrato.U_PriceBefDi = this.subNova.SBQQ__QuoteLine__r.SBQQ__ListPrice__c;
                        listaItemsLine.add(itemContrato);
                    }
                }

                if (listaItemsLine.isEmpty()) {
                    AssinaturaSAPCallout.BlanketAgreementsItemsLine itemContrato = new AssinaturaSAPCallout.BlanketAgreementsItemsLine();
                    itemContrato.ItemNo = this.subNova.SBQQ__Product__r.IdSAP__c;
                    itemContrato.ItemDescription = this.subNova.SBQQ__Product__r.Name;
                    itemContrato.PlannedQuantity = this.subNova.SBQQ__Quantity__c;
                    itemContrato.ItemGroup = 104;
                    itemContrato.UnitPrice = this.subNova.SBQQ__QuoteLine__r.SBQQ__NetPrice__c;
                    itemContrato.U_PriceBefDi = this.subNova.SBQQ__QuoteLine__r.SBQQ__ListPrice__c;
                    itemContrato.FreeText = 'Gerado pelo Salesforce';
                    listaItemsLine.add(itemContrato);
                }

                subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
        
                Integer responseCode = this.assinaturaSAPCallout.atualizar(this.subNova.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionDados);
                if (responseCode != 200 && responseCode != 201 && responseCode != 204) this.ocorreuFalhaAtualizacaoContratoGuardaChuva = true;
        
                subscriptionStatus.Status = 'asApproved';
                this.assinaturaSAPCallout.atualizar(this.subNova.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);
            } catch (Exception ex) {
                System.debug('Exception Message Contrato Guarda-Chuva SAP -> ' + ex.getMessage());
                System.debug('Exception StackTrace Contrato Guarda-Chuva SAP -> ' + ex.getStackTraceString());
                this.ocorreuFalhaAtualizacaoContratoGuardaChuva = true;
            }
        }

        private void criarParcelao() {
            try {
                Account conta = this.subNova.SBQQ__Account__r;
                Contract contratoFilho = this.subNova.SBQQ__Contract__r;
                SBQQ__QuoteLine__c linhaCotacao = this.subNova.SBQQ__QuoteLine__r;
                
                GerarParcelaSAPUseCase useCaseParcelaSAP = new GerarParcelaSAPUseCase(conta, new List<SBQQ__QuoteLine__c> { linhaCotacao }, contratoFilho, this.log, this.token);
                useCaseParcelaSAP.evitarSaveDoLog();
                useCaseParcelaSAP.iniciar();
    
                if (String.isEmpty(linhaCotacao.DocEntry__c)) this.ocorreuFalhaCriacaoParcelao = true;
                else {
                    this.docEntry = linhaCotacao.DocEntry__c;
                    this.docNum = linhaCotacao.DocNum__c;
                    this.transNum = linhaCotacao.TransNum__c;
                }
                System.debug('Docentry gerado do novo parcelao: ');
            } catch (Exception ex) {
                System.debug('Exception Message Parcelao SAP -> ' + ex.getMessage());
                System.debug('Exception StackTrace Parcelao SAP -> ' + ex.getStackTraceString());
                this.ocorreuFalhaCriacaoParcelao = true;
            }
        }

        private void inativarProductItemAtual() {
            try {
                String productItemId = '';

                for (MigracaoPlanoVindi__b item : this.itensMigracaoVindi) {
                    if (item.ProductItemId__c != productItemId) {
                        productItemId = item.ProductItemId__c;
                        ProdutoAssinaturaVindiCallout.ProductItemResponse respInativacao = this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(productItemId);
    
                        if (!respInativacao.integrouComSucesso()) this.ocorreuFalhaInativacao = true;
                    }
                }
            } catch (Exception ex) {
                System.debug('Exception Message Inativar ProductItem Vindi -> ' + ex.getMessage());
                System.debug('Exception StackTrace Inativar ProductItem Vindi -> ' + ex.getStackTraceString());
                this.ocorreuFalhaInativacao = true;
            }
        }

        private void cadastrarNovoProductItem() {
            try {
                ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
                ProdutoAssinaturaVindiCallout.PricingSchema preco = new ProdutoAssinaturaVindiCallout.PricingSchema();
    
                productItem.cycles = (Integer) this.ciclosRestantes;
                productItem.quantity = (Integer) this.subNova.SBQQ__Quantity__c;
                productItem.product_id = Integer.valueOf(this.subNova.SBQQ__Product__r.IdVindi__c);
                productItem.subscription_id = Integer.valueOf(this.subNova.SBQQ__Account__r.Id_Assinatura_Vindi__c);
    
                preco.price = this.valorProductItemAtual / this.subNova.SBQQ__Quantity__c;
                preco.schema_type = 'per_unit'; 
                productItem.pricing_schema = preco;
    
                ProdutoAssinaturaVindiCallout.ProductItemResponse response = this.produtoAssinaturaVindiCallout.adicionarProdutoNaAssinatura(productItem);
    
                if (response.integrouComSucesso()) {
                    if (this.valorDescontoRestante > 0) {
                        try {
                            this.novoProductItemVindiId = response.product_item.id;
    
                            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
                            desconto.product_item_id = Integer.valueOf(this.novoProductItemVindiId);
                            desconto.discount_type = 'amount';
                            desconto.amount = this.valorDescontoRestante / this.ciclosRestantes;
                            desconto.cycles = (Integer) this.ciclosRestantes;
                            DescontoAssinaturaVindiCallout.DiscountResponse respDesconto = this.descontoVindiCallout.adicionarDescontoNaAssinatura(desconto);
            
                            if (!respDesconto.integrouComSucesso()) this.ocorreuFalhaNaCriacaoDoDesconto = true;
                        } catch (Exception ex) {
                            System.debug('Exception Message Cad Desconto Vindi -> ' + ex.getMessage());
                            System.debug('Exception StackTrace Cad Desconto Vindi -> ' + ex.getStackTraceString());
                            this.ocorreuFalhaNaCriacaoDoDesconto = true;
                        }
                    }
                } else {
                    this.ocorreuFalhaNaCriacaoDoProductItem = true;
                }
            } catch (Exception ex) {
                System.debug('Exception Message Cad ProductItem Vindi -> ' + ex.getMessage());
                System.debug('Exception StackTrace Cad ProductItem Vindi -> ' + ex.getStackTraceString());
                this.ocorreuFalhaNaCriacaoDoProductItem = true;
            }
        }

        private void registrarMigracaoRealizada() {
            MigracaoPlanoRealizado__b instance = new MigracaoPlanoRealizado__b(
                AssinaturaAtual__c = this.subAtual.Id,
                AssinaturaNova__c = this.subNova.Id,
                Caso__c = this.casoMigracaoId
            ); 

            if (assinaturaRenovada()) {
                instance.PrecisaProcessarVindi__c = 'FALSE';
                instance.ManutencaoRealizadaVindi__c = 'FALSE';
            } else {
                this.manutencaoRealizadaVindi = !this.ocorreuFalhaInativacao && !this.ocorreuFalhaNaCriacaoDoProductItem && !this.ocorreuFalhaNaCriacaoDoDesconto;

                instance.PrecisaProcessarVindi__c = 'TRUE';
                instance.ManutencaoRealizadaVindi__c = String.valueOf(this.manutencaoRealizadaVindi).toUpperCase();
            }

            this.manutencaoRealizadaSAP = !this.ocorreuFalhaAtualizacaoContratoGuardaChuva && !this.ocorreuFalhaCriacaoParcelao;
            instance.ManutencaoRealizadaSAP__c = String.valueOf(this.manutencaoRealizadaSAP).toUpperCase();

            if (!Test.isRunningTest()) Database.insertImmediate(instance);
        }

        private void atualizarNovaLinhaCotacao() {
            SBQQ__QuoteLine__c quoteLine = new SBQQ__QuoteLine__c(
                Id = this.subNova.SBQQ__QuoteLine__c,
                IdVindiItemAssinatura__c = this.novoProductItemVindiId,
                DocEntry__c = this.docEntry,
                DocNum__c = this.docNum,
                TransNum__c = this.transNum
            );
            update quoteLine;
        }

        private Boolean assinaturaRenovada() {
            return this.subAtual.SBQQ__RenewedDate__c != null;
        }
    }
}
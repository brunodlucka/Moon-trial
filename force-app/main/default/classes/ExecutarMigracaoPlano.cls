/**
 * Classe utilizada para executar a migração dos novos planos com base no preview previamente populado.
 * 2 cenários de migração são tratados nessa classe (Assinaturas que ja foram renovadas e assinaturas vigentes)
 * Para assinaturas renovadas, o procedimento executado é:
 *      1 - Criar cotação e linha com o novo produto.
 *      2 - Atualiza a assinatura atual (informando a nova linha, quantidade e produto).
 *      3 - Cancela os ativos não utilizados da assinatura atual.
 *      4 - Cria os ativos do novo produto de acordo com a nova quantidade total.
 *      5 - Atrela os novos ativos aos resgates que já estavam amarrados anteriormente.
 *      6 - Utiliza a quantidade de ativos de acordo com o delta [nova quantidade total - nova quantidade disponível].
 *      7 - Cria um caso de migração.
 *      8 - Registra no evento de plataforma para inserir no BigObject MigracaoPlanoRealizado.
 * Para assinaturas vigentes, o procedimento executado é:
 *      1 - Cancela a assinatura atual.
 *      2 - Cancela os ativos não utilizados da assinatura atual.
 *      3 - Criar cotação e linha com o novo produto.
 *      4 - Criar nova assinatura [Os ativos devem ser criados pelo flow].
 *      5 - Atrela os novos ativos aos resgates que já estavam amarrados anteriormente.
 *      6 - Utiliza a quantidade de ativos de acordo com o delta [nova quantidade total - nova quantidade disponível].
 *      7 - Cria um caso de migração.
 *      8 - Registra no evento de plataforma para inserir no BigObject MigracaoPlanoRealizado.
 * Autor: Leonardo Barão
 * Data: 23/09/2024
 */
public class ExecutarMigracaoPlano {
    
    MigracaoPlano__b itemMigracao;
    SBQQ__Subscription__c subAtual;
    PricebookEntry pbEntry;

    public List<MigracaoPlanoAssinaturasReservadas__b> itensMigracaoReservado = new List<MigracaoPlanoAssinaturasReservadas__b>();
    public List<MigracaoPlanoVindi__b> itensMigracaoVindi = new List<MigracaoPlanoVindi__b>();
    Decimal valorDescontoRestanteVindi;

    SBQQ__QuoteLine__c linhaCotacaoNova;
    SBQQ__Quote__c cotacaoNova;
    SBQQ__Subscription__c subNova;
    Case casoMigrado;

    AdministracaodeAssuntosRepository admAssuntoRepo;
    CaseRepository caseRepo;
    AssetRepository assetRepo;
    SubscriptionRepository subRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    PricebookEntryRepository priceBookEntryRepo;

    Log log;

    public ExecutarMigracaoPlano(MigracaoPlano__b itemMigracao) {
        this.log = new Log();
        this.admAssuntoRepo = new AdministracaodeAssuntosRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
        this.subRepo = new SubscriptionRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.quoteRepo = new QuoteRepository();
        this.priceBookEntryRepo = new PricebookEntryRepository();

        this.itemMigracao = itemMigracao;

        this.subAtual = this.subRepo.obterPorIdComAtivosNaoUtilizados(this.itemMigracao.AssinaturaAtual__c);
        this.pbEntry = this.priceBookEntryRepo.obterPorProdutoNoCatalogoStandard(this.itemMigracao.ProdutoNovo__c);
    }

    public void executar() {
        obterDadosPreview();
        criarCotacao();

        Savepoint sp = Database.setSavepoint();
        try {
            if (assinaturaRenovada()) {
                executarMigracaoRenovada();
            } else {
                executarMigracaoVigente();
            }
        } catch (Exception ex) {
            System.debug('Exception Message EXEC Migração -> ' + ex.getMessage());
            System.debug('Exception StackTrace EXEC Migração -> ' + ex.getStackTraceString());
            Database.rollback(sp);
        }
    }

    private void executarMigracaoVigente() {
        cancelarAssinaturaAtual();
        cancelarAtivosDaAssinaturaAtual();
        criarAssinatura();
        atrelarNovosAtivosAosResgates();
        utilizarAtivosDelta();
        criarCaso();
        registrarMigracaoFinalizada();
    }

    private void executarMigracaoRenovada() {
        atualizarAssinaturaAtual();
        cancelarAtivosDaAssinaturaAtual();
        criarAtivosNaAssinaturaAtual();
        atrelarNovosAtivosAosResgates();
        utilizarAtivosDelta();
        criarCaso();
        registrarMigracaoFinalizada();
    }

    private void obterDadosPreview() {        
        if (!Test.isRunningTest()) this.itensMigracaoReservado = [SELECT 
                                                                    AssinaturaAtual__c,
                                                                    Resgate__c,
                                                                    Resgate__r.CreatedDate,
                                                                    NovaQuantidadeConversao__c,
                                                                    NovaQuantidadeReservada__c
                                                                FROM MigracaoPlanoAssinaturasReservadas__b
                                                                WHERE AssinaturaAtual__c =: this.subAtual.Id];

        if (!Test.isRunningTest()) this.itensMigracaoVindi = [SELECT 
                                                                Assinatura__c, 
                                                                CiclosUtilizados__c, 
                                                                Ciclos__c, 
                                                                ValorDescontoRestante__c
                                                            FROM MigracaoPlanoVindi__b
                                                            WHERE Assinatura__c =: this.subAtual.Id];

        this.valorDescontoRestanteVindi = 0;
        for (MigracaoPlanoVindi__b itemVindi : this.itensMigracaoVindi) {
            this.valorDescontoRestanteVindi += itemVindi.ValorDescontoRestante__c ?? 0;
        }

        System.debug('valor desconto restante vindi...');
        System.debug(this.valorDescontoRestanteVindi);
    }

    private void criarCotacao() {
        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Account__c = this.subAtual.SBQQ__Account__c,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__Primary__c = true,
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__PricebookId__c = this.pbEntry.Pricebook2Id,
            SBQQ__Status__c = QuotePickListsValues.APROVADA,
            SBQQ__Type__c = QuotePickListsValues.MIGRACAO
        );
        this.cotacaoNova = (SBQQ__Quote__c) this.quoteRepo.cadastrar(quote);

        SBQQ__QuoteLine__c quoteLine = new SBQQ__QuoteLine__c(
            SBQQ__Product__c = this.itemMigracao.ProdutoNovo__c,
            SBQQ__Quantity__c = this.itemMigracao.NovaQuantidadeTotal__c,
            SBQQ__Quote__c = this.cotacaoNova.Id
        );
        quoteLine = (SBQQ__QuoteLine__c) this.quoteLineRepo.cadastrar(quoteLine);
        this.linhaCotacaoNova = this.quoteLineRepo.obterPorId(quoteLine.Id);
    }

    private void criarAssinatura() {
        SBQQ__Subscription__c sub = new SBQQ__Subscription__c(
            SBQQ__Account__c = this.subAtual.SBQQ__Account__c,
            SBQQ__Contract__c = this.subAtual.SBQQ__Contract__c,
            SBQQ__Product__c = this.itemMigracao.ProdutoNovo__c,
            SBQQ__QuoteLine__c = this.linhaCotacaoNova.Id,
            SBQQ__OriginalQuoteLine__c = this.linhaCotacaoNova.Id,
            SBQQ__ListPrice__c = this.pbEntry.UnitPrice,
            SBQQ__NetPrice__c = this.pbEntry.UnitPrice,
            SBQQ__Quantity__c = this.itemMigracao.NovaQuantidadeTotal__c,
            Status__c = SubscriptionPickListsValues.ATIVO,
            SBQQ__ProductSubscriptionType__c = this.subAtual.SBQQ__ProductSubscriptionType__c,
            SBQQ__SubscriptionType__c = this.subAtual.SBQQ__SubscriptionType__c,
            SBQQ__AdditionalDiscountAmount__c = this.valorDescontoRestanteVindi,
            SBQQ__RenewalQuantity__c = this.itemMigracao.NovaQuantidadeRenovacao__c
        );

        System.debug('Assinatura preenchida...');
        System.debug(sub);

        this.subNova = (SBQQ__Subscription__c) this.subRepo.cadastrar(sub);
    }

    private void atualizarAssinaturaAtual() {
        SBQQ__Subscription__c sub = new SBQQ__Subscription__c(
            Id = this.subAtual.Id,
            SBQQ__Product__c = this.itemMigracao.ProdutoNovo__c,
            SBQQ__Quantity__c = this.itemMigracao.NovaQuantidadeTotal__c,
            SBQQ__QuoteLine__c = this.linhaCotacaoNova.Id
        );
        this.subNova = (SBQQ__Subscription__c) this.subRepo.atualizar(sub);
    }

    private void criarAtivosNaAssinaturaAtual() {
        List<Asset> ativosParaIncluir = new List<Asset>();

        for (Integer i = 0; i < this.itemMigracao.NovaQuantidadeTotal__c; i++) {
            Asset ativo = new Asset(
                SBQQ__CurrentSubscription__c = this.subAtual.Id,
                AccountId = this.subAtual.SBQQ__Account__c,
                Product2Id = this.itemMigracao.ProdutoNovo__c,
                Name = Test.isRunningTest() ? 'Diária' : String.format('Diária - {0}', new List<String> { this.itemMigracao.ProdutoNovo__r.Name }),
                Status = AssetPickListsValues.DISPONIVEL,
                PurchaseDate = this.subAtual.SBQQ__Contract__r.StartDate,
                Data_Validade_Inicio__c = this.subAtual.SBQQ__Contract__r.StartDate,
                Data_Validade_Fim__c = this.subAtual.SBQQ__Contract__r.EndDate.addMonths(12)
            );
            ativosParaIncluir.add(ativo);
        }

        if (!ativosParaIncluir.isEmpty()) this.assetRepo.cadastrar(ativosParaIncluir);
    }

    private void cancelarAssinaturaAtual() {
        SBQQ__Subscription__c sub = new SBQQ__Subscription__c(
            Id = this.subAtual.Id,
            Status__c = SubscriptionPickListsValues.CANCELADO_POR_MIGRACAO
        );
        this.subRepo.atualizar(sub);
    }

    private void cancelarAtivosDaAssinaturaAtual() {
        List<Asset> ativosNaoUtilizados = new List<Asset>();

        for (Asset ativo : this.subAtual.SBQQ__CoveredAssets__r) {
            ativo.Status = AssetPickListsValues.CANCELADO_POR_MIGRACAO;
            ativo.Data_de_Utilizacao__c = null;
            ativo.Resgate__c = null;
            ativosNaoUtilizados.add(ativo);
        }
        this.assetRepo.atualizar(ativosNaoUtilizados);
    }

    private void atrelarNovosAtivosAosResgates() {
        SBQQ__Subscription__c sub = this.subRepo.obterPorIdComAtivosLiberados(this.subNova.Id);

        List<Asset> ativosParaAtrelar = new List<Asset>();
        Integer totalDeAtivos = sub.SBQQ__CoveredAssets__r.size();
        Integer totalDeAtivosAmarrados = 0;

        for (MigracaoPlanoAssinaturasReservadas__b itemReservado : this.itensMigracaoReservado) {
            for (Integer i = 1; i <= itemReservado.NovaQuantidadeConversao__c; i++) {
                if (totalDeAtivosAmarrados >= totalDeAtivos) break;

                Asset ativoEmConversao = new Asset(
                    Id = sub.SBQQ__CoveredAssets__r[totalDeAtivosAmarrados].Id,
                    Status = AssetPickListsValues.EM_CONVERSAO,
                    Resgate__c = itemReservado.Resgate__c,
                    Data_de_Utilizacao__c = Test.isRunningTest() ? Date.today() : itemReservado.Resgate__r.CreatedDate.date()
                );
                ativosParaAtrelar.add(ativoEmConversao);

                totalDeAtivosAmarrados++;
            }

            for (Integer j = 1; j <= itemReservado.NovaQuantidadeReservada__c; j++) {
                if (totalDeAtivosAmarrados >= totalDeAtivos) break;

                Asset ativoEmReserva = new Asset(
                    Id = sub.SBQQ__CoveredAssets__r[totalDeAtivosAmarrados].Id,
                    Status = AssetPickListsValues.RESERVADO,
                    Resgate__c = itemReservado.Resgate__c,
                    Data_de_Utilizacao__c = Test.isRunningTest() ? Date.today() : itemReservado.Resgate__r.CreatedDate.date()
                );
                ativosParaAtrelar.add(ativoEmReserva);

                totalDeAtivosAmarrados++;
            }
        }

        if (!ativosParaAtrelar.isEmpty()) this.assetRepo.atualizar(ativosParaAtrelar);
    }

    private void utilizarAtivosDelta() {
        SBQQ__Subscription__c sub = this.subRepo.obterPorIdComAtivosLiberados(this.subNova.Id);

        List<Asset> ativosParaUtilizar = new List<Asset>();
        Integer totalDeAtivos = sub.SBQQ__CoveredAssets__r.size();

        if (totalDeAtivos > this.itemMigracao.NovaQuantidadeDisponivel__c) {
            Decimal qtdAtivosParaUtilizar = totalDeAtivos - this.itemMigracao.NovaQuantidadeDisponivel__c;

            for (Integer i = 0; i < qtdAtivosParaUtilizar; i++) {
                Asset ativoUtilizado = new Asset(
                    Id = sub.SBQQ__CoveredAssets__r[i].Id,
                    Status = AssetPickListsValues.UTILIZADO,
                    Data_de_Utilizacao__c = Date.today()
                );
                ativosParaUtilizar.add(ativoUtilizado);
            }
        }

        if (!ativosParaUtilizar.isEmpty()) this.assetRepo.atualizar(ativosParaUtilizar);
    }

    private void criarCaso() {
        Id assuntoId = this.admAssuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.MIGRACAO_PLANO)?.Id;

        Case caso = new Case(
            Status = CasePickListsValues.FINALIZADO,
            Origin = CasePickListsValues.AUTOMACAO,
            Categoria__c = CasePickListsValues.AUTOMATICO,
            Assunto__c = assuntoId,
            AccountId = this.subAtual.SBQQ__Account__c,
            Assinatura__c = this.subAtual.Id,
            Assinatura_Gerada__c = this.subNova.Id
        );
        
        if (assinaturaRenovada()) {
            SBQQ__QuoteLine__c quoteLineNovaPopulada = this.quoteLineRepo.obterPorId(this.linhaCotacaoNova.Id);
            caso.Description = String.format('Foi realizada a migração da {0}, alterando a linha de cotação de {1} para {2}.', 
                                                new List<String> { this.subAtual.Name, this.subAtual.SBQQ__QuoteLine__r.Name, 
                                                    quoteLineNovaPopulada.Name });
        } else {
            SBQQ__Subscription__c subNovaPopulada = this.subRepo.obterPorId(this.subNova.Id);
            caso.Description = String.format('Foi realizada a migração de plano da {0} para {1}.', new List<String> { this.subAtual.Name, subNovaPopulada.Name });
        }

        caso.Description += '\n\n';
        caso.Description += String.format('Quantidade total: {0} -> {1}', new List<String> { String.valueOf(this.itemMigracao.QuantidadeTotal__c.intValue()), String.valueOf(this.itemMigracao.NovaQuantidadeTotal__c.intValue()) });
        caso.Description += '\n';
        caso.Description += String.format('Quantidade disponível: {0} -> {1}', new List<String> { String.valueOf(this.itemMigracao.QuantidadeDisponivel__c.intValue()), String.valueOf(this.itemMigracao.NovaQuantidadeDisponivel__c.intValue()) });
        caso.Description += '\n';
        caso.Description += String.format('Quantidade reservada: {0} -> {1}', new List<String> { String.valueOf(this.itemMigracao.QuantidadeReservada__c.intValue()), String.valueOf(this.itemMigracao.NovaQuantidadeReservada__c.intValue()) });

        System.debug('caso preenchido...');
        System.debug(caso);

        this.casoMigrado = (Case) this.caseRepo.cadastrar(caso);
    }

    private void registrarMigracaoFinalizada() {
        FinalizarMigracaoPlano__e event = new FinalizarMigracaoPlano__e();
        event.AssinaturaAtual__c = this.subAtual.Id;
        event.AssinaturaNova__c = this.subNova.Id;
        event.Caso__c = this.casoMigrado.Id;
        EventBus.publish(event);
    }

    private Boolean assinaturaRenovada() {
        return this.subAtual.SBQQ__RenewedDate__c != null;
    }    
}
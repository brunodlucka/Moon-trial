/**
 * Classe utilizada para preencher os Big Objects MigracaoPlano__b e MigracaoPlanoAssinaturasReservadas__b
 *  com o preview da migração de novos planos.
 * Autor: Leonardo Barão
 * Data: 10/09/2024
 */
public class PopularPreviewMigracaoPlano {
    public SBQQ__Subscription__c subAtual;
    public MigracaoPlanoBaseCalculo__b baseCalcProduto;

    public Decimal novaQtdDisponivel;
    public Decimal novaQtdRenovacao;
    public Decimal novaQtdTotal;
    public Decimal precoTotalBrutoNovaAssinatura;
    public Decimal qtdEmUso;
    public Decimal novaQtdEmUso;
    public Decimal valorEmUso;
    public Decimal novoValorEmUso;

    public PopularPreviewMigracaoPlano(SBQQ__Subscription__c sub) {
        this.subAtual = sub;

        this.novaQtdDisponivel = 0;
        this.novaQtdRenovacao = 0;
        this.novaQtdTotal = 0;
        this.precoTotalBrutoNovaAssinatura = 0;
        this.qtdEmUso = 0;
        this.novaQtdEmUso = 0;
        this.valorEmUso = 0;
        this.novoValorEmUso = 0;
    }

    public void executar() {
        buscarBaseCalculoProduto();

        if (this.baseCalcProduto != null) {
            limparAssinaturasReservadas();
            
            preencherAssinaturasReservadas();
            atualizaInfoEmUso();
            atualizaNovaInfo();
            
            preencherPreview();
        }
    }

    public void atualizaNovaInfo() {
        this.novaQtdTotal = calcularDePara(this.subAtual.SBQQ__Quantity__c);
<<<<<<< HEAD
        this.novaQtdDisponivel = calcularDePara(this.subAtual.DiariasNaoUtilizadas__c);
=======

        // NOVA QUANTIDADE DISPONIVEL
        if (this.subAtual.DiariasNaoUtilizadas__c == 0 ||
            this.novaQtdTotal - this.subAtual.SBQQ__Quantity__c + this.subAtual.DiariasNaoUtilizadas__c < 0) {
            this.novaQtdDisponivel = 0;
        } else {
            this.novaQtdDisponivel = this.novaQtdTotal - this.subAtual.SBQQ__Quantity__c + this.subAtual.DiariasNaoUtilizadas__c;
        }
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        // NOVA QUANTIDADE DE RENOVACAO
        if (this.subAtual.SBQQ__ProductSubscriptionType__c == SubscriptionPickListsValues.RENEWABLE &&
            this.subAtual.SBQQ__SubscriptionType__c == SubscriptionPickListsValues.RENEWABLE) {
                this.novaQtdRenovacao = this.novaQtdTotal;
        } else {
            this.novaQtdRenovacao = 0;
        }

        this.precoTotalBrutoNovaAssinatura = this.novaQtdTotal * this.baseCalcProduto.PrecoListaNovo__c;
    }

    public void limparAssinaturasReservadas() {
        List<MigracaoPlanoAssinaturasReservadas__b> reservadasAnteriormente = [SELECT AssinaturaAtual__c, Resgate__c 
                                                                                FROM MigracaoPlanoAssinaturasReservadas__b 
                                                                                WHERE AssinaturaAtual__c =: this.subAtual.Id];
                                                                                
        if (!reservadasAnteriormente.isEmpty()) Database.deleteImmediate(reservadasAnteriormente);
    }

    public void buscarBaseCalculoProduto() {
        List<MigracaoPlanoBaseCalculo__b> baseCalcList = [SELECT PrecoListaAtual__c, ProdutoNovo__c, PrecoListaNovo__c, Peso__c, Fator__c 
                                                            FROM MigracaoPlanoBaseCalculo__b 
                                                            WHERE ProdutoAtual__c =: this.subAtual.SBQQ__Product__c 
                                                            LIMIT 1];

        if (!baseCalcList.isEmpty()) this.baseCalcProduto = baseCalcList[0];
    }

    public Decimal calcularDePara(Decimal qtdDiarias) {
        Decimal qtdNova = qtdDiarias * this.baseCalcProduto.Peso__c;
        Decimal restoQtdNova = qtdNova - qtdNova.intValue();
        if (restoQtdNova >= this.baseCalcProduto.Fator__c) { 
            return qtdNova.setScale(0, RoundingMode.UP);
        } else {
            return (Decimal) qtdNova.intValue();
        }
    }

    public void atualizaInfoEmUso() {
        List<MigracaoPlanoAssinaturasReservadas__b> result = [SELECT AssinaturaAtual__c, 
                                                                    QuantidadeReservada__c,
                                                                    NovaQuantidadeReservada__c,
                                                                    ValorReservado__c, 
                                                                    NovoValorReservado__c,
                                                                    QuantidadeConversao__c,
                                                                    NovaQuantidadeConversao__c,
                                                                    ValorConversao__c,
                                                                    NovoValorConversao__c
                                                                FROM MigracaoPlanoAssinaturasReservadas__b
                                                                WHERE AssinaturaAtual__c =: this.subAtual.Id];

        for (MigracaoPlanoAssinaturasReservadas__b itemResult : result) {
            this.qtdEmUso += itemResult.QuantidadeReservada__c + itemResult.QuantidadeConversao__c;
            this.novaQtdEmUso += itemResult.NovaQuantidadeReservada__c + itemResult.NovaQuantidadeConversao__c;

            this.valorEmUso += itemResult.ValorReservado__c + itemResult.ValorConversao__c;
            this.novoValorEmUso += itemResult.NovoValorReservado__c + itemResult.NovoValorConversao__c;
        }
    }

    public void preencherAssinaturasReservadas() {
        Map<Id, AssinaturasReservadas> mapAssinaturasReservadas = new Map<Id, AssinaturasReservadas>();

        for (Asset ativo : this.subAtual.SBQQ__CoveredAssets__r) {
            AssinaturasReservadas obj = new AssinaturasReservadas();

            if (mapAssinaturasReservadas.containsKey(ativo.Resgate__c)) {
                obj = mapAssinaturasReservadas.get(ativo.Resgate__c);

                if (ativo.Status == 'Reservado') {
                    obj.quantidadeReservado++;
                    obj.valorReservado += ativo.Valor_de_resgate__c;
                } else {
                    obj.quantidadeConversao++;
                    obj.valorConversao += ativo.Valor_de_resgate__c;
                }                
            } else {
                obj.resgateId = ativo.Resgate__c;

                if (ativo.Status == 'Reservado') {
                    obj.quantidadeReservado = 1;
                    obj.valorReservado = ativo.Valor_de_resgate__c;
                    obj.quantidadeConversao = 0;
                    obj.valorConversao = 0;
                } else {
                    obj.quantidadeConversao = 1;
                    obj.valorConversao = ativo.Valor_de_resgate__c;
                    obj.quantidadeReservado = 0;
                    obj.valorReservado = 0;
                }
            }

            mapAssinaturasReservadas.put(ativo.Resgate__c, obj);
        }

        List<MigracaoPlanoAssinaturasReservadas__b> listBigObject = new List<MigracaoPlanoAssinaturasReservadas__b>();

        for (AssinaturasReservadas instance : mapAssinaturasReservadas.values()) {
            Decimal novaQtd = 0;
            Decimal novoValor = 0;

            if (instance.valorReservado != null && instance.valorReservado > 0) {
                while (instance.valorReservado > novoValor) {
                    novaQtd++;
                    novoValor += this.baseCalcProduto.PrecoListaNovo__c;
                }

                instance.novaQuantidadeReservado = novaQtd;
                instance.novoValorReservado = novoValor;
                instance.novaQuantidadeConversao = 0;
                instance.novoValorConversao = 0;
            } else if (instance.valorConversao != null && instance.valorConversao > 0) {
                while (instance.valorConversao > novoValor) {
                    novaQtd++;
                    novoValor += this.baseCalcProduto.PrecoListaNovo__c;
                }

                instance.novaQuantidadeReservado = 0;
                instance.novoValorReservado = 0;
                instance.novaQuantidadeConversao = novaQtd;
                instance.novoValorConversao = novoValor;
            }

            MigracaoPlanoAssinaturasReservadas__b registroBig = new MigracaoPlanoAssinaturasReservadas__b(
                AssinaturaAtual__c = this.subAtual.Id,
                Resgate__c = instance.resgateId,
                QuantidadeConversao__c = instance.quantidadeConversao,
                ValorConversao__c = instance.valorConversao,
                NovaQuantidadeConversao__c = instance.novaQuantidadeConversao,
                NovoValorConversao__c = instance.novoValorConversao,
                QuantidadeReservada__c = instance.quantidadeReservado,
                ValorReservado__c = instance.valorReservado,
                NovaQuantidadeReservada__c = instance.novaQuantidadeReservado,
                NovoValorReservado__c = instance.novoValorReservado
            );
            listBigObject.add(registroBig);
        }

        if (!listBigObject.isEmpty() && !Test.isRunningTest()) { 
            Database.insertImmediate(listBigObject); 
        }
    }

    public void preencherPreview() {
        MigracaoPlano__b instance = new MigracaoPlano__b(
            AssinaturaAtual__c = this.subAtual.Id,
            NovaQuantidadeDisponivel__c = this.novaQtdDisponivel,
            NovaQuantidadeRenovacao__c = this.novaQtdRenovacao,
            NovaQuantidadeTotal__c = this.novaQtdTotal,
            PrecoTotalBrutoNovaAssinatura__c = this.precoTotalBrutoNovaAssinatura,
            ProdutoNovo__c = this.baseCalcProduto.ProdutoNovo__c,
            QuantidadeReservada__c = this.qtdEmUso,
            NovaQuantidadeReservada__c = this.novaQtdEmUso,
            ValorReservado__c = this.valorEmUso,
            ValorReservadoNovo__c = this.novoValorEmUso,
            ProdutoAtual__c = this.subAtual.SBQQ__Product__c,
            QuantidadeTotal__c = this.subAtual.SBQQ__Quantity__c,
            QuantidadeDisponivel__c = this.subAtual.DiariasNaoUtilizadas__c
        );

        if (!Test.isRunningTest()) Database.insertImmediate(instance);
    }

    public class AssinaturasReservadas {
        public Id resgateId { get; set; }
        public Decimal quantidadeReservado { get; set; }
        public Decimal quantidadeConversao { get; set; }
        public Decimal valorReservado { get; set; }
        public Decimal valorConversao { get; set; }
        public Decimal novaQuantidadeReservado { get; set; }
        public Decimal novaQuantidadeConversao { get; set; }
        public Decimal novoValorReservado { get; set; }
        public Decimal novoValorConversao { get; set; }
    }
}
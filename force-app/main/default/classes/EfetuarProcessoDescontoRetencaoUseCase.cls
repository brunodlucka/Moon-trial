public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.debug('EfetuarProcessoDescontoRetencaoUseCase');
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto implements Queueable, Database.AllowsCallouts {
        CaseRepository caseRepo;
        SubscriptionRepository subRepo;
        ItemDeManutencaoRepository itemManutRepo;
        DescontoAssinaturaVindiCallout descontoCallout;
        ParcelinhaSAPCallout parcelinhaSAPCallout;
        ParametrosProcesso parametroProcesso;
        Log log;
        TokenSAP token;

        Item_de_manutencao__c itemDeManutencao;

        Set<Integer> parcelinhasParaDescontar = new Set<Integer>();

        public GerarDesconto(ParametrosProcesso parametroProcesso) {
            this.caseRepo = new CaseRepository();
            this.subRepo = new SubscriptionRepository();
            this.itemManutRepo = new ItemDeManutencaoRepository();
            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.descontoCallout = new DescontoAssinaturaVindiCallout(this.log);
            this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
            this.parametroProcesso = parametroProcesso;
        }

        public void execute(QueueableContext context) {
            try {
                iniciar();
            }
            catch (Exception e) {
                System.debug('Exception GerarDesconto >>> ' + e.getMessage());
                System.debug(e.getStackTraceString());
                new Log().excecao(e);
            }
        }

        private void iniciar() {
            SBQQ__Subscription__c assinatura = subRepo.obterPorId(this.parametroProcesso.idAssinatura);
            Case caso = caseRepo.obterPorId(this.parametroProcesso.idCaso);

            Decimal valorMensalDesconto = assinatura.Valor_Total_Liquido_da_Assinatura__c / assinatura.SBQQ__QuoteLine__r.CiclosDePagamento__c * (this.parametroProcesso.descontoAplicado / 100);
            this.parametroProcesso.valorTotalDesconto = valorMensalDesconto * this.parametroProcesso.ciclosDescontados;

            if (verificaPossibilidadeDeDesconto(assinatura, valorMensalDesconto)) {
                inicializarItemDeManutencao(assinatura, caso);
                realizarOperacoesVindi(assinatura);
                realizarOperacoesSap(assinatura);
                realizarOperacoesSalesforce(assinatura, caso);
            }

            this.log.setContaId(assinatura.SBQQ__Account__c);
            this.log.salvar();
        }

        private Boolean verificaPossibilidadeDeDesconto(SBQQ__Subscription__c assinatura, Decimal valorDesconto) {
            Decimal ciclosParaUtilizacao = this.parametroProcesso.ciclosDescontados;
            ParcelinhaSAPCallout.ParcelinhaResponse response = this.parcelinhaSAPCallout.obterParcelinhas(assinatura.SBQQ__QuoteLine__r.DocEntry__c);

            System.debug('parcelinhas response');
            System.debug(JSON.serializePretty(response));

            if (response != null && !response.value.isEmpty()) {
                // parcela unica
                if (response.value.size() == 1 && response.value[0].DocTotal == response.value[0].InsTotal) {
                    if (response.value[0].DocTotal - response.value[0].PaidToDate >= this.parametroProcesso.valorTotalDesconto) {
                        return true;
                    }

                    throw new GenericException('Parcelão com saldo insuficiente para aplicação de desconto de retenção');
                }
                
                // checagem de parcelinhas
                for (ParcelinhaSAPCallout.Parcelinha parcelinha : response.value) {
                    System.debug('parcelinha ' + parcelinha.InstlmntID);
                    System.debug(JSON.serialize(parcelinha));

                    String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                    Date dataVencParcelinha = Date.valueOf(dataPadrao);
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    if (dataVencParcelinha >= Date.today()) {
                        if (valorDesconto <= saldoParcelinha) {
                            ciclosParaUtilizacao--;
                            this.parcelinhasParaDescontar.add(parcelinha.InstlmntID);
                        }
                        else {
                            // se eu ja tiver consumido um ciclo de desconto e por ventura o proximo nao tiver saldo, quebra o processo.
                            if (ciclosParaUtilizacao != this.parametroProcesso.ciclosDescontados) {
                                throw new GenericException('Parcelinha '+parcelinha.InstlmntID.toString()+' com saldo insuficiente para aplicação de desconto de retenção'); 
                            }
                        }
                    }

                    if (ciclosParaUtilizacao == 0) { break; }
                }
            }

            if (ciclosParaUtilizacao == 0) { return true; }
            
            throw new GenericException('Não foi possível aplicar desconto de retenção em todos os ciclos selecionados/descontados');
        }

        private void inicializarItemDeManutencao(SBQQ__Subscription__c assinatura, Case caso) {
            ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);
            this.itemDeManutencao = factoryItem.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 
                                                this.parametroProcesso.ciclosDescontados, 
                                                this.parametroProcesso.valorTotalDesconto,
                                                this.parametroProcesso.descontoAplicado,
                                                this.parametroProcesso.valorTotalDesconto / this.parametroProcesso.ciclosDescontados);
        }

        private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Case caso) {
            Savepoint sp = Database.setSavepoint();
            try {
                atualizarCaso(caso, assinatura);
                this.itemManutRepo.cadastrar(this.itemDeManutencao);
            } catch (Exception ex) {
                Database.rollback(sp);
                throw ex;
            }
        }

        private void atualizarCaso(Case caso, SBQQ__Subscription__c assinatura) {
            if(caso.Desconto_aprovado__c) { return; }

            caso.RecordTypeId = CasoTipoDeRegistro.RETENCAO;
            caso.Assinatura__c = assinatura.Id;
            caseRepo.atualizar(caso);
        }

        private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura) {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(this.parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(this.parametroProcesso.ciclosDescontados);

            DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = this.descontoCallout.adicionarDescontoNaAssinatura(desconto);
            this.itemDeManutencao.IdVindi__c = descontoResponse?.discount?.id;

            System.debug('realizarOperacoesVindi.descontoResponse' + descontoResponse);
        }

        private void realizarOperacoesSap(SBQQ__Subscription__c assinatura) {
            System.debug('realizarOperacoesSap');
            GerarDescontoDeRetencaoSAPUseCase gerarDescontoSAP = new GerarDescontoDeRetencaoSAPUseCase(assinatura, log, this.parametroProcesso, this.parcelinhasParaDescontar);
            gerarDescontoSAP.iniciar();

            if (gerarDescontoSAP.desconto.pedidoCriado()) {
                this.itemDeManutencao.DocEntry__c = gerarDescontoSAP.desconto.DocEntry;
                this.itemDeManutencao.DocNum__c = gerarDescontoSAP.desconto.DocNum;
                this.itemDeManutencao.TransNum__c = gerarDescontoSAP.desconto.TransNum;
            }
        }
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosDescontados;
        public Integer cycles;
        public String idCaso;
        public Decimal valorTotalDesconto;
    }
}
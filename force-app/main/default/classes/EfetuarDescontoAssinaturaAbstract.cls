/**
 * Classe abstrata para centralizar tudo que for em comum na aplicação de descontos/abatimentos.
 * Inicialmente as classes concretas que utilizam essa classe são EfetuarDescontoManualAssUseCase e EfetuarProcessoDescontoRetencaoUseCase.
 * Autor: Leonardo Barão
 * Data: 13/01/2025
 */
public abstract class EfetuarDescontoAssinaturaAbstract {
    protected Log log;
    protected TokenSAP token;
    protected ParcelinhaSAPCallout parcelinhaSAPCallout;
    protected PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    protected DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallout;

    protected ItemDeManutencaoRepository itemDeManutRepo;
    protected SubscriptionRepository subRepo;
    protected CaseRepository caseRepo;

    protected ItemDeManutencaoFactory factoryItemManut;

    protected Item_de_manutencao__c itemDeManutencao;
    protected SBQQ__Subscription__c assinatura;
    protected Case caso;
    
    protected Decimal valorTotalDesconto;
    protected Decimal valorMensalDesconto;
    protected Decimal ciclosDescontados;

    protected Set<Integer> parcelinhasParaDescontar;

    public EfetuarDescontoAssinaturaAbstract(Id assinaturaId, Id casoId, Decimal ciclosDescontados) {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        this.descontoAssinaturaVindiCallout = new DescontoAssinaturaVindiCallout(this.log);

        this.parcelinhasParaDescontar = new Set<Integer>();

        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.subRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();

        this.ciclosDescontados = ciclosDescontados;

        this.assinatura = this.subRepo.obterPorId(assinaturaId);
        this.caso = this.caseRepo.obterPorId(casoId);
        this.factoryItemManut = new ItemDeManutencaoFactory(this.assinatura, this.caso);
    }

    public void executar() {
        try {
            if (verificaPossibilidadeDeDesconto()) {
                realizarOperacoesVindi();
                realizarOperacoesSAP();
                realizarOperacoesSalesforce();
            }
        } catch (Exception ex) {
            System.debug('Exception >>> ' + ex.getMessage() + ' >>>> ' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.assinatura?.SBQQ__Account__c);
            this.log.salvar();
        }
    }

    private Boolean verificaPossibilidadeDeDesconto() {
        Decimal ciclosParaUtilizacao = this.ciclosDescontados;
        ParcelinhaSAPCallout.ParcelinhaResponse response = this.parcelinhaSAPCallout.obterParcelinhas(this.assinatura.SBQQ__QuoteLine__r.DocEntry__c);

        if (response != null && !response.value.isEmpty()) {
            // parcela unica
            if (response.value.size() == 1 && response.value[0].DocTotal == response.value[0].InsTotal) {
                if (response.value[0].DocTotal - response.value[0].PaidToDate >= this.valorTotalDesconto) {
                    return true;
                }

                throw new GenericException('Parcelão com saldo insuficiente para aplicação de desconto');
            }
            
            // checagem de parcelinhas
            for (ParcelinhaSAPCallout.Parcelinha parcelinha : response.value) {
                String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                Date dataVencParcelinha = Date.valueOf(dataPadrao);
                Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                if (dataVencParcelinha >= Date.today()) {
                    if (this.valorMensalDesconto <= saldoParcelinha) {
                        ciclosParaUtilizacao--;
                        this.parcelinhasParaDescontar.add(parcelinha.InstlmntID);
                    }
                    else {
                        // se eu ja tiver consumido um ciclo de desconto e por ventura o proximo nao tiver saldo, quebra o processo.
                        if (ciclosParaUtilizacao != this.ciclosDescontados) {
                            throw new GenericException('Parcelinha '+parcelinha.InstlmntID.toString()+' com saldo insuficiente para aplicação de desconto'); 
                        }
                    }
                }

                if (ciclosParaUtilizacao == 0) { break; }
            }
        }

        if (ciclosParaUtilizacao == 0) { return true; }
        
        throw new GenericException('Não foi possível aplicar desconto em todos os ciclos selecionados/descontados');
    }

    protected abstract DescontoAssinaturaVindiCallout.Discount montarPayloadDescontoVindi();

    protected void realizarOperacoesVindi() {
        DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = this.descontoAssinaturaVindiCallout.adicionarDescontoNaAssinatura(montarPayloadDescontoVindi());
        this.itemDeManutencao.IdVindi__c = descontoResponse?.discount?.id;
    }

    protected abstract void atualizarCaso();

    protected virtual void realizarOperacoesSalesforce() {
        atualizarCaso();
        this.itemDeManutRepo.cadastrar(this.itemDeManutencao);
    }

    protected abstract void realizarOperacoesSAP();
}
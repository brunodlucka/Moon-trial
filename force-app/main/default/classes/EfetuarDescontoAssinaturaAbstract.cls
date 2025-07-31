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
    protected FaturaVindiCallout faturaVindiCallout;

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
    protected Decimal ciclosPagos;

    protected Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaDescontar;

    public EfetuarDescontoAssinaturaAbstract(Id assinaturaId, Id casoId, Decimal ciclosDescontados) {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        this.descontoAssinaturaVindiCallout = new DescontoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);

        this.parcelinhasParaDescontar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();

        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.subRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();

        this.ciclosDescontados = ciclosDescontados;
        this.ciclosPagos = 0;

        this.assinatura = this.subRepo.obterPorId(assinaturaId);
        this.caso = this.caseRepo.obterPorId(casoId);
        this.factoryItemManut = new ItemDeManutencaoFactory(this.assinatura, this.caso);
    }

    public void executar() {
        try {
            preencheCiclosPagosVindi();
            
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

    private void preencheCiclosPagosVindi() {
        Case casoMigracao = this.caseRepo.obterCasoRelacionadoMigracaoNovosPlanos(this.assinatura.Id);
        String idVindiItemAssinaturaMigrada = casoMigracao?.Assinatura__r?.SBQQ__QuoteLine__r?.IdVindiItemAssinatura__c;

        String dataEmissao = this.assinatura.CreatedDate.format('dd/MM/yyyy');
        String assinaturaVindiId = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        String consultaUrl = String.format('status=paid+AND+subscription_id={0}+AND+created_at%3E={1}', new String[] { assinaturaVindiId, dataEmissao });
        FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.consultarFaturasVindi(consultaUrl);

        System.debug('[preencheCiclosPagosVindi] billResponse --> ' + billResponse);

        for (FaturaVindiCallout.Bill bill : billResponse.bills) {
            for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                if (produtoExistente(billItem, this.assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c) ||
                    (String.isNotEmpty(idVindiItemAssinaturaMigrada) && produtoExistente(billItem, idVindiItemAssinaturaMigrada))) {

                    if (billItem.discount == null) {
                        System.debug('[preencheCiclosPagosVindi] FOR INCREMENTOU CICLO billItem --> ' + billItem);
                        this.ciclosPagos++;
                    }
                }
            }
        }
    }

    private Boolean verificaPossibilidadeDeDesconto() {

        System.debug('<<<<<<<<< verificaPossibilidadeDeDesconto >>>>>>>>');
        
        Decimal ciclosParaUtilizacao = this.ciclosDescontados;
        ParcelinhaSAPCallout.ParcelinhaResponse response = this.parcelinhaSAPCallout.obterParcelinhas(this.assinatura.SBQQ__QuoteLine__r.DocEntry__c);

        System.debug('ciclosParaUtilizacao --> ' + ciclosParaUtilizacao);
        System.debug('response --> ' + response);

        if (response != null && !response.value.isEmpty()) {

            System.debug('<<<<< [verificaPossibilidadeDeDesconto] PRIMEIRO IF >>>>');

            // parcela unica
            if (response.value.size() == 1 && response.value[0].DocTotal == response.value[0].InsTotal) {
                if (response.value[0].DocTotal - response.value[0].PaidToDate >= this.valorTotalDesconto) {
                    return true;
                }

                throw new GenericException('Parcelão com saldo insuficiente para aplicação de desconto');
            }
            
            Integer indexParcelinha = 0;

            System.debug('[verificaPossibilidadeDeDesconto] this.ciclosPagos --> ' + this.ciclosPagos);

            // checagem de parcelinhas
            for (ParcelinhaSAPCallout.Parcelinha parcelinha : response.value) {

                System.debug('[verificaPossibilidadeDeDesconto] FOR parcelinha --> ' + parcelinha);
                System.debug('[verificaPossibilidadeDeDesconto] FOR indexParcelinha --> ' + indexParcelinha);
                

                if (indexParcelinha >= this.ciclosPagos) {
                    String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                    Date dataVencParcelinha = Date.valueOf(dataPadrao);
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    System.debug('[verificaPossibilidadeDeDesconto] FOR saldoParcelinha --> ' + saldoParcelinha);
                    System.debug('[verificaPossibilidadeDeDesconto] FOR this.valorMensalDesconto --> ' + this.valorMensalDesconto);

                    if (saldoParcelinha > 0 && dataVencParcelinha > Date.today() && this.valorMensalDesconto <= saldoParcelinha) {
                        ciclosParaUtilizacao--;
                        this.parcelinhasParaDescontar.put(parcelinha.InstlmntID, null);
                    } else {
                        // se eu ja tiver consumido um ciclo de desconto e por ventura o proximo nao tiver saldo, quebra o processo.
                        if (ciclosParaUtilizacao != this.ciclosDescontados) {
                            throw new GenericException('Parcelinha '+parcelinha.InstlmntID.toString()+' com saldo insuficiente para aplicação de desconto. Valor de desconto: ' + this.valorMensalDesconto.toString()); 
                        }
                    }
                }

                System.debug('[verificaPossibilidadeDeDesconto] FOR ciclosParaUtilizacao --> ' + ciclosParaUtilizacao);

                indexParcelinha++;

                if (ciclosParaUtilizacao == 0) { break; }
            }
        }

        System.debug('[verificaPossibilidadeDeDesconto] APÓS FOR ciclosParaUtilizacao --> ' + ciclosParaUtilizacao);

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

    protected Boolean produtoExistente(FaturaVindiCallout.BillItem billItem, String idItemQuoteLine) {
        return billItem.product_item.id == idItemQuoteLine;
    }
}
/**
 * UseCase utilizada para realizar apropriação dos ativos expirados de uma assinatura. 
 * É gerado um pedido de venda, 2 invoices e por último os ativos são incluídos no contrato guarda-chuva no SAP.
 * Os retornos do pedido de venda e das 2 invoices são armazenados em campos na assinatura do SF.
 * Autor: Leonardo Barão
 * Data: 03/10/2023
 */
public class ApropriacaoAtivosExpiradosUseCase {
    Log log;
    TokenSAP token;

    SBQQ__Subscription__c assinatura;
    List<Asset> ativosExpiradosAssinatura;

    SubscriptionRepository subRepo;
    PedidoSAPCallout pedidoSAPCallout;
    ParcelaSAPCallout parcelaSAPCallout;
    AssinaturaSAPCallout assinaturaSAPCallout;

    public ApropriacaoAtivosExpiradosUseCase(SBQQ__Subscription__c assinatura) {
        this.assinatura = assinatura;
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.subRepo = new SubscriptionRepository();
        this.pedidoSAPCallout = new PedidoSAPCallout(this.log, this.token);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.token);

        obterAtivosExpiradosAssinatura();
    }

    public void executar() {
        try {
            if (this.ativosExpiradosAssinatura.isEmpty()) { 
                throw new GenericException('Não foram encontrados ativos expirados para serem apropriados.'); 
            }

            realizarOperacoesDeApropriacao();
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.assinatura?.SBQQ__Account__c);
            this.log.salvar();
        }
    }

    private void realizarOperacoesDeApropriacao() {
        PedidoSAPCallout.Pedido pedidoVenda = criarPedidoVendaSAP();

        if (!pedidoVenda.pedidoCriado()) { throw new GenericException('Ocorreu um erro na geração do PV para apropriação de ativos.'); }

        ParcelaSAPCallout.Parcela invoiceSaidaReceita = criarInvoiceSaidaReconhecimentoReceitaSAP();
        ParcelaSAPCallout.Parcela invoiceSaidaFechamento = criarInvoiceSaidaFechamentoPedidoVendaSAP(pedidoVenda.DocEntry, pedidoVenda.DocNum);
        incluirItensDiariasApropriadasNoContratoGuardaChuvaSAP();

        atualizaAssinaturaRetornoPV(pedidoVenda);
        atualizaAssinaturaRetornoReceita(invoiceSaidaReceita);
        atualizaAssinaturaRetornoFechamento(invoiceSaidaFechamento);
        efetivaAtualizacaoAssinaturaSalesforce();
    }

    private void efetivaAtualizacaoAssinaturaSalesforce() {
        this.assinatura.DataDaApropriacao__c = Date.today();
        this.subRepo.atualizar(this.assinatura);
    }

    private void atualizaAssinaturaRetornoPV(PedidoSAPCallout.Pedido pedido) {
        this.assinatura.DocEntryPV__c = pedido.DocEntry;
        this.assinatura.DocNumPV__c = pedido.DocNum;
    }

    private void atualizaAssinaturaRetornoReceita(ParcelaSAPCallout.Parcela parcela) {
        if (parcela.criada()) {
            this.assinatura.DocEntryReceita__c = parcela.DocEntry;
            this.assinatura.DocNumReceita__c = parcela.DocNum;
        }
    }

    private void atualizaAssinaturaRetornoFechamento(ParcelaSAPCallout.Parcela parcela) {
        if (parcela.criada()) {
            this.assinatura.DocEntryFechamento__c = parcela.DocEntry;
            this.assinatura.DocNumFechamento__c = parcela.DocNum;
        }
    }

    private void obterAtivosExpiradosAssinatura() {
        this.ativosExpiradosAssinatura = new List<Asset>();

        List<SBQQ__Subscription__c> assinaturasComAtivosExpirados = this.subRepo.obterAssinaturaComAtivosExpirados(this.assinatura.Id);
        for (SBQQ__Subscription__c sub : assinaturasComAtivosExpirados) {
            if (sub.SBQQ__CoveredAssets__r != null && sub.SBQQ__CoveredAssets__r.size() > 0) {
                this.ativosExpiradosAssinatura = sub.SBQQ__CoveredAssets__r;
            }
        }
    }

    private void incluirItensDiariasApropriadasNoContratoGuardaChuvaSAP() {
        String idAssinaturaSAP = this.assinatura?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(idAssinaturaSAP);
        if (subscriptionResponse != null) {
            Integer agreementRowNumber;
            for (AssinaturaSAPCallout.BlanketAgreementsItemsLine itemLine : subscriptionResponse.BlanketAgreements_ItemsLines) {
                // recupera o AgreementRowNumber do item de Apropriação de diárias não utilizadas
                if (itemLine.ItemNo == '000513') {
                    agreementRowNumber = itemLine.AgreementRowNumber;
                    break;
                }
            }

            AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
            subscriptionStatus.Status = 'asOnHold';
            this.assinaturaSAPCallout.atualizar(idAssinaturaSAP, subscriptionStatus);

            AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
            List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
            AssinaturaSAPCallout.BlanketAgreementsItemsLine itemAtivo = new AssinaturaSAPCallout.BlanketAgreementsItemsLine();
            itemAtivo.PriceCurrency = 'R$';
            itemAtivo.ItemNo = '000513';
            itemAtivo.ItemDescription = 'Apropriação de diárias não utilizadas';
            itemAtivo.ItemGroup = 104;
            itemAtivo.PlannedQuantity = obterQuantidadeDeAtivosExpirados();
            itemAtivo.AgreementRowNumber = agreementRowNumber;
            itemAtivo.UnitPrice = obterValorLiquidoContabil();
            itemAtivo.U_PriceBefDi = obterValorLiquidoContabil();
            listaItemsLine.add(itemAtivo);
      
            subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
            this.assinaturaSAPCallout.atualizar(idAssinaturaSAP, subscriptionDados);

            subscriptionStatus.Status = 'asApproved';
            this.assinaturaSAPCallout.atualizar(idAssinaturaSAP, subscriptionStatus);
        }
    }

    private PedidoSAPCallout.Pedido criarPedidoVendaSAP() {
        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();

        pedido.DocType = 'I';
        pedido.BPL_IDAssignedToInvoice = '1';
        pedido.CardCode = this.assinatura?.SBQQ__Account__r?.Id_SAP__c;
        pedido.DocDueDate = obterDocDate();
        pedido.DocDate = obterDocDate();
        pedido.NumAtCard = obterTextoLivre();

        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = '49';
        pedido.TaxExtension = taxExtension;

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>();
        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.Usage = '49';
        item.U_TypeId = '1';
        item.CostingCode = '11212200';
        item.AgreementRowNumber = '1';
        item.Quantity = obterQuantidadeDeAtivosExpirados();
        item.UnitPrice = obterValorLiquidoContabil();
        item.LineTotal = obterValorLiquidoContabil();
        item.ItemCode = this.assinatura?.SBQQ__Product__r?.IdSAP__c;
        item.U_Category = this.assinatura?.SBQQ__Product__r?.Categoria_SAP__c;
        item.AgreementNo = this.assinatura?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
        pedido.DocumentLines.add(item);

        return this.pedidoSAPCallout.criarPedidoVenda(pedido);
    }

    private ParcelaSAPCallout.Parcela criarInvoiceSaidaReconhecimentoReceitaSAP() {
        ParcelaSAPCallout.Parcela invoiceSaidaReceita = gerarCorpoRequisicaoInvoice('21');
        invoiceSaidaReceita.DocumentLines[0].ItemCode = '000513';
        return this.parcelaSAPCallout.criarParcela(invoiceSaidaReceita);
    }

    private ParcelaSAPCallout.Parcela criarInvoiceSaidaFechamentoPedidoVendaSAP(String docEntry, String docNum) {
        ParcelaSAPCallout.Parcela invoiceSaidaFechamento = gerarCorpoRequisicaoInvoice('49');
        invoiceSaidaFechamento.BaseEntry = docEntry;
        invoiceSaidaFechamento.BaseRef = docNum;
        return this.parcelaSAPCallout.criarParcela(invoiceSaidaFechamento);
    }

    /**
     * @param: usage
     * 21 = Invoice de saída - Receita
     * 49 = Invoice de saída - Fechamento
     */    
    private ParcelaSAPCallout.Parcela gerarCorpoRequisicaoInvoice(String usage) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.DocType = 'I';
        parcela.SequenceCode = '35';
        parcela.BPL_IDAssignedToInvoice = '1';
        parcela.DocDueDate = obterDocDate();
        parcela.DocDate = obterDocDate();
        parcela.Comments = obterTextoLivre();
        parcela.CardCode = this.assinatura?.SBQQ__Account__r?.Id_SAP__c;
        parcela.NumAtCard = this.assinatura?.SBQQ__Contract__r?.ContractNumber;

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = usage;
        parcela.TaxExtension = taxExtension;

        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>();
        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.U_TypeId = '1';
        item.CostingCode = '11212200';
        item.AgreementRowNumber = '1';
        item.Quantity = obterQuantidadeDeAtivosExpirados();
        item.Usage = usage;
        item.UnitPrice = obterValorLiquidoContabil();
        item.ItemCode = this.assinatura?.SBQQ__Product__r?.IdSAP__c;
        item.U_Category = this.assinatura?.SBQQ__Product__r?.Categoria_SAP__c;
        item.AgreementNo = this.assinatura?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
        parcela.DocumentLines.add(item);

        return parcela;
    }

    private String obterDocDate() {
        return String.valueOf(this.ativosExpiradosAssinatura[0].Data_Validade_Fim__c.addDays(5));
    }

    private String obterTextoLivre() {
        return String.format('Apropriação de diárias da Assinatura {0}', new List<String> { this.assinatura.Name });
    }

    private Decimal obterValorLiquidoContabil() {
        return this.ativosExpiradosAssinatura[0].Valor_liquido_contabil__c;
    }

    private Integer obterQuantidadeDeAtivosExpirados() {
        return this.ativosExpiradosAssinatura.size();
    }
}
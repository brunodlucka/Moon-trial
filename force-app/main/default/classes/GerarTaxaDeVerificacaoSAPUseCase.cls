public class GerarTaxaDeVerificacaoSAPUseCase {

    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000018';
    private static final String USAGE = '22';
    private static final String COSTING_CODE = '11212200';

    AssetRepository diariaRepo;
    ContratoPaiRepository contratoPaiRepo;
    PricebookEntryRepository pricebookEntryRepository;
    OpportunityRepository opportunityRepository;
    ParcelaSAPCallout parcelaSAPCallout;
    Log log;
    Account conta;
    Contract contrato;
    List<SBQQ__QuoteLine__c> linhas;
    Decimal totalMultas = 0;
    Product2 produtoMulta;
    SBQQ__QuoteLine__c linhaMultaDeReducao;
    SBQQ__Subscription__c assinatura;
    String categoriaSap;

    public GerarTaxaDeVerificacaoSAPUseCase(Account conta, List<SBQQ__QuoteLine__c> linhas, Contract contrato, Log log, TokenSap token) {
        this.conta = conta;
        this.linhas = linhas;
        this.contrato = contrato;
        this.log = log;
        this.parcelaSAPCallout = new ParcelaSAPCallout(log, token);
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.pricebookEntryRepository = new PricebookEntryRepository();
        this.opportunityRepository = new opportunityRepository();
    }

    public void iniciar() {
        try {
            Contrato_Pai__c contratoPai = this.contratoPaiRepo.obterPor(this.conta.Id);
            if( contratoPai.Forma_Pagamento__c != ContratoPaiPickListsValues.DEBITO_CONTA ){
                return;
            }

            ParcelaSAPCallout.Parcela parcelaUnica = null;

            for(SBQQ__QuoteLine__c linha : linhas) {
                

                if(!linhaDeRecorrencia(linha)) 
                    continue;

                if ( parcelaUnica == null )
                    parcelaUnica = this.parcelaSAPCallout.criarParcela(montarParcelaParaQuoteLine(linha, conta, contrato));

                System.debug('Parcela' +  parcelaUnica);
                if(parcelaUnica.criada()){
                    linha.DocEntry_taxa_verif__c = parcelaUnica.DocEntry;
                    linha.DocNum_taxa_verif__c = parcelaUnica.DocNum;
                    linha.TransNum_taxa_verif__c = parcelaUnica.TransNum;
                }
            }
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private ParcelaSAPCallout.Parcela montarParcelaParaQuoteLine(SBQQ__QuoteLine__c linha, Account conta, Contract contrato) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;

        Set<Id> linhaDeCotacaoId = new Set<Id>();
        linhaDeCotacaoId.add(linha.Id);
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacao(linhaDeCotacaoId);
        
        if(!assinaturas.isEmpty()) {
            
            Opportunity oportunidadeAssinatura = opportunityRepository.obterPorAssinatura(assinaturas[0].Id);
            parcela.DocDate = oportunidadeAssinatura != null ? CSUtils.formatDate(oportunidadeAssinatura.CreatedDate.date(), 'yyyy-MM-dd') : null;

        }
        
        
        parcela.DocDueDate = String.valueOf(contrato.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = conta.Id_Assinatura_Vindi__c;
        parcela.Comments = montarComentario(contrato.ContractNumber, contrato.StartDate, contrato.endDate);
        parcela.ControlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;        

        Product2 produtoTaxaVerificacao = new ProductRepository().obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_VERIFICACAO);
        PricebookEntry priceBookTaxaVerificacao = this.pricebookEntryRepository.obterPorPriceBookIdAndProduct2Id(ConfiguracaoEmpresaUtils.obterStandardPricebookId(), produtoTaxaVerificacao.Id);

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = priceBookTaxaVerificacao.UnitPrice;
        item.Usage = USAGE;
        item.AgreementNo = contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.U_Category = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }

    private Boolean linhaDeRecorrencia(SBQQ__QuoteLine__c linha) {
        return linha.SBQQ__Product__r?.Control_Account__c != null && linha.SBQQ__Product__r.Categoria_SAP__c != null;
    }
    
    private String montarComentario(String numeroContrato, Date startDate, Date endDate) {
        return 'Taxa de verificação do contrato filho ' +  numeroContrato + '. Validade de ' + CSUtils.formatDate(startDate, 'dd/MM/yyyy') + ' à ' + CSUtils.formatDate(endDate, 'dd/MM/yyyy');
    }
}
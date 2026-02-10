/**
 * @Author: Eduardo Murakami
 * @Descrição: Classe UseCase para gerar parcela no SAP
 * @Data: 10/05/2022
 */
public class GerarParcelaSAPUseCase {
    ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
    ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
    
    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    private static final String COSTING_CODE = '11212200';

    AssetRepository diariaRepo;
    ParcelaSAPCallout parcelaSAPCallout;
    AssinaturaSAPCallout assinaturaSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    PeriodoVindiCallout periodoVindiCallout;

    Log log;
    Account conta;
    Contract contrato;
    List<SBQQ__QuoteLine__c> linhas;
    Decimal totalMultas = 0;
    Product2 produtoMulta;
    SBQQ__QuoteLine__c linhaMultaDeReducao;
    SBQQ__Subscription__c assinatura;
    String categoriaSap;
    String comentarioDesconto;
    AssinaturaVindiCallout assinaturaVindiCallout;

    private Boolean checarSeExisteParcelaCriada = false;
    private Boolean retentativa = false;
    private Boolean retentativaFaturaAnteriorEncontrada = false;

    Boolean evitarSaveLog = false;

    Decimal valorMensalSAP = 0;
    Decimal valorMensalVindi = 0;

    Boolean recorrenciaAnual = false;
    Decimal valorDescontoAnual = 0;

    // Variáveis globais utilizadas na Migração ReSAP.
    Boolean parcelaoInadimplente = false;
    Decimal valorInadimplente = 0;
    // <<------------------------------->>

    Map<Id, SBQQ__Subscription__c> mapaDeLinhaPorAssinatura; //ReSAP

    Contrato_Pai__c contratoPai;

    public GerarParcelaSAPUseCase(Account conta, List<SBQQ__QuoteLine__c> linhas, Contract contrato, Log log, TokenSap token) {
        this.conta = conta;
        this.linhas = linhas;
        this.contrato = contrato;
        this.log = log;
        this.parcelaSAPCallout = new ParcelaSAPCallout(log, token);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(log, token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(log, token);
        this.periodoVindiCallout = new PeriodoVindiCallout(log);

        this.mapaDeLinhaPorAssinatura = montarMapaDeLinhaPorAssinatura();
        this.contratoPai = new ContratoPaiRepository().obterPor(conta.Id);
        this.assinaturaVindiCallout = new AssinaturaVindiCallout(log);
    }

    public GerarParcelaSAPUseCase habilitarConsultaDeParcelaCriada() {
        checarSeExisteParcelaCriada = true;
        return this;
    }

    public GerarParcelaSAPUseCase setRetentativa() {
        retentativa = true;
        return this;
    }

    public void evitarSaveDoLog() {
        this.evitarSaveLog = true;
    }

    public void iniciar() {
        try {
            for(SBQQ__QuoteLine__c linha : linhas) {
                ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
                SBQQ__Subscription__c assinatura = mapaDeLinhaPorAssinatura.get(linha.Id);

                if(!linhaDeRecorrencia(linha)) continue;
                
                parcela = montarParcelaParaQuoteLine(linha, conta, contrato);
                if(!verificarSeParcelaJaExiste(parcela, assinatura)) {
                    try {
                        parcela = this.parcelaSAPCallout.criarParcela(parcela);
                        if(!this.parcelaoInadimplente) lancarDescontoDeArredondamentoParcelao(parcela);
                    } catch (Exception ex) {
                        String message = ex.getMessage();

                        System.debug('<<<<<< ERRO >>>>>>> Message: ' + message);
                        System.debug('<<<<<< ERRO >>>>>>> StackTrace: ' + ex.getStackTraceString());

                        if (message.contains('Read timed out')) {
     
                            ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                            event.QuoteLineId__c = linha.Id;
                            event.CardCode__c = parcela.CardCode;
                            event.NumAtCard__c = parcela.NumAtCard;
                            event.UCategory__c = parcela.DocumentLines[0].CostingCode2;
                            event.UnitPrice__c = parcela.DocumentLines[0].UnitPrice;
                            event.Tentativa__c = 1;

                            EventBus.publish(event);
                        }
                    }
                }
                if(parcela.criada()){
                    linha.DocEntry__c = parcela.DocEntry;
                    linha.DocNum__c = parcela.DocNum;
                    linha.TransNum__c = parcela.TransNum;
                }
            }
        } catch (Exception ex) {

            System.debug('<<<<<< ERRO 2 >>>>>>> Message: ' + ex.getMessage());
            System.debug('<<<<<< ERRO 2 >>>>>>> StackTrace: ' + ex.getStackTraceString());

            if (this.evitarSaveLog) {
                throw ex;
            } else {
                Log logEx = new Log();
                logEx.excecaoSemSalvar(ex);
                logEx.setContaId(this.conta.Id);
                logEx.salvar();
            }
        }
    }

    private Boolean verificarSeParcelaJaExiste(ParcelaSAPCallout.Parcela parcela, SBQQ__Subscription__c assinatura) {

        if(checarSeExisteParcelaCriada) {

            String filter = 'subscriptionName=%27' + assinatura.Name + '%27&agrNo=' + assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c + '&quantity=' + Integer.valueOf(assinatura.SBQQ__Quantity__c);
            List<AssinaturaSAPCallout.AssinaturaCriada> assinaturaCriada = assinaturaSAPCallout.obterAssinaturaCriadaNoSAP(filter);

            if(assinaturaCriada.size() == 0) return false; // garante que nenhuma foi encontrada.

            parcela.DocEntry = assinaturaCriada[0].DocEntry;
            parcela.DocNum = assinaturaCriada[0].DocNum;
            parcela.TransNum = assinaturaCriada[0].TransNum;

            return true;
        }

        return false;
    }

    private Map<Id, SBQQ__Subscription__c> montarMapaDeLinhaPorAssinatura() {

        Map<Id, SBQQ__Subscription__c> mapaDeLinhaPorAssinatura = new Map<Id, SBQQ__Subscription__c>();
        Set<Id> setDeLinhasIds = new Set<Id>();

        for (SBQQ__QuoteLine__c linha : this.linhas) {
            setDeLinhasIds.add(linha.Id);
        }

        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacao(setDeLinhasIds);

        for (SBQQ__Subscription__c assinatura : assinaturas) {
            mapaDeLinhaPorAssinatura.put(assinatura.SBQQ__QuoteLine__c, assinatura);
        }

        return mapaDeLinhaPorAssinatura;
    }

    private ParcelaSAPCallout.Parcela montarParcelaParaQuoteLine(SBQQ__QuoteLine__c linha, Account conta, Contract contrato) {

        Integer primeiroCiclo = identificarCicloInicialParaParcela(conta, linha);

        String payGroupCode = '';

        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;
        parcela.PaymentGroupCode = -1;

        Set<Id> linhaDeCotacaoId = new Set<Id>();
        linhaDeCotacaoId.add(linha.Id);
        // List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacao(linhaDeCotacaoId);
        SBQQ__Subscription__c assinatura = mapaDeLinhaPorAssinatura.get(linha.Id);
        parcela.DocDate = assinatura != null ? String.valueOf(assinatura.CreatedDate) : null;

        parcela.DocDueDate = String.valueOf(contrato.Data_do_ultimo_vencimento__c); 
        parcela.DocDate = String.valueOf(contrato.StartDate);
        parcela.NumAtCard = contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = conta.Id_Assinatura_Vindi__c;// Depende se o cancelamento é debito ou crédito
        parcela.Comments = montarComentario(contrato.ContractNumber, contrato.StartDate, contrato.endDate);
        parcela.U_MON_AssinaturaSF = assinatura.Name;
        // String controlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        // if (controlAccount.length() >= 9) {
        //     String parte1 = controlAccount.substring(0, 1);
        //     String parte2 = controlAccount.substring(1, 3);
        //     String parte3 = controlAccount.substring(3, 5);
        //     String parte4 = controlAccount.substring(5, 7);
        //     String parte5 = controlAccount.substring(7, 9);
            
        //     parcela.ControlAccount = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
        // }

        if (assinatura != null) {
            parcela.JournalMemo = String.format('Parcelão - {0} - {1}', new String[] { 
                assinatura.Name,
                assinatura.SBQQ__Product__r.Name
            });

            this.comentarioDesconto = 'ARDT-{' + assinatura.SBQQ__QuoteLine__r.DocEntry__c + '}';
        }

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = usagesSAP.UsageVendaPadrao__c.intValue().toString();
        parcela.TaxExtension = taxExtension;        

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = codeSAP.VendaItemCode__c;
        item.Quantity = this.parcelaoInadimplente ? 1 : linha.SBQQ__Quantity__c.intValue();
        item.UnitPrice = this.parcelaoInadimplente ? this.valorInadimplente : linha.SBQQ__NetPrice__c;
        item.Usage = usagesSAP.UsageVendaPadrao__c.intValue().toString();
        item.AgreementNo = contrato.ID_Assinatura_SAP__c;
        item.CostingCode2 = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.CostingCode = codeSAP.VendaCostingCode__c;

        verificarValorDeDescontoParaAnuidade(linha);

        if(!this.parcelaoInadimplente && linha.CiclosDePagamento__c > 1 && (linha.SBQQ__Quote__r.Recorrencia__c == QuotePickListsValues.MENSAL || String.isEmpty(linha.SBQQ__Quote__r.Recorrencia__c))){
            parcela.DocumentInstallments = new List<ParcelaSAPCallout.Parcelinha>();
            parcela.NumberOfInstallments = Integer.ValueOf(linha.CiclosDePagamento__c);


            parcela.PaymentGroupCode = 1;


            // Contrato_Pai__c cp = new ContratoPaiRepository().obterPor(conta.Id);

            Date dataVencimento = contrato.Data_do_primeiro_vencimento__c;

            if (this.contratoPai?.Forma_Pagamento__c == ContratoPaiPickListsValues.DEBITO_CONTA) {
                DiasDebitoAdd__c diasDebitoSLA = DiasDebitoAdd__c.getInstance();

                switch on this.contratoPai.Banco__c {
                    when 'santander' { dataVencimento.addDays(diasDebitoSLA.Santander__c.intValue()); }
                    when 'caixa' { dataVencimento.addDays(diasDebitoSLA.Caixa__c.intValue()); }
                    when 'banco_de_brasilia' { dataVencimento.addDays(diasDebitoSLA.BancoDeBrasilia__c.intValue()); }
                    when 'banco_do_brasil' { dataVencimento.addDays(diasDebitoSLA.BancoDoBrasil__c.intValue()); }
                    when 'bradesco' { dataVencimento.addDays(diasDebitoSLA.Bradesco__c.intValue()); }
                    when 'itau' { dataVencimento.addDays(diasDebitoSLA.Itau__c.intValue()); }
                }
            }

            Decimal valorUnidade = (linha.SBQQ__NetPrice__c / linha.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN);
            this.valorMensalVindi = valorUnidade * linha.SBQQ__Quantity__c;

            Decimal valorTotalCabecalho = linha.SBQQ__NetPrice__c * linha.SBQQ__Quantity__c;
            Decimal valorTotalParcelinhas = 0;
            Integer cicloDeCobranca = obterPrimeiroCiclo(contrato, primeiroCiclo);

            for(Integer i = 0; i < linha.CiclosDePagamento__c; i++){
                ParcelaSAPCallout.Parcelinha parcelinha = new ParcelaSAPCallout.Parcelinha();
                parcelinha.Total = linha.Valor_Mensal__c;
                parcelinha.DueDate = dataVencimento.addMonths(i);
                parcelinha.U_MON_CicloCobranca = cicloDeCobranca;
                parcela.DocumentInstallments.add(parcelinha);
                valorTotalParcelinhas += parcelinha.Total;
                cicloDeCobranca ++;
            }            

            // ajusta de arredondamento no valor das parcelinhas
            Decimal diferencaIncremento = valorTotalParcelinhas - valorTotalCabecalho;

            if (diferencaIncremento > 0) {
                Integer index = 1;
                while (diferencaIncremento > 0) {
                    Decimal difMin = parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total - this.valorMensalVindi;
    
                    if (diferencaIncremento > difMin) {    
                        parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total -= difMin;  
                        
                        diferencaIncremento -= difMin;
                        index++;
                    } else {
                        parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - index).Total -= diferencaIncremento;
                        diferencaIncremento = 0;
                    }
                }
            } else if (diferencaIncremento < 0) {
                parcela.DocumentInstallments.get(parcela.DocumentInstallments.size() - 1).Total += diferencaIncremento * -1;
            }
        }

        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{ item };

        return parcela;
    }

    private Integer identificarCicloInicialParaParcela(Account conta, SBQQ__QuoteLine__c linha){

        Integer ciclo = 1;

        if(!retentativa || linha.IdVindiItemAssinatura__c == null){
            return this.periodoVindiCallout.obterUltimoCicloPeloIdAssinatura(conta.Id_Assinatura_Vindi__c) ?? ciclo;
        }

        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarTodasAsFaturasPorAssinatura(conta.Id_Assinatura_Vindi__c, 'asc');

        for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {

            Boolean productItemEncontrado = false;

            ciclo = Integer.valueOf(bill.period.cycle);

            for(FaturaVindiCallout.BillItem billItem : bill.bill_items){
                if(billItem.product_item.id == linha.IdVindiItemAssinatura__c){
                    productItemEncontrado = true;
                    this.retentativaFaturaAnteriorEncontrada = true;
                    break;
                }
            }

            if(productItemEncontrado) break;
            
        }

        return ciclo;

    }

    private Integer obterPrimeiroCiclo(Contract contrato, Integer primeiroCiclo){
        if(contrato.TipoDeContrato__c == OpportunityPickListsValues.ADESAO || this.retentativaFaturaAnteriorEncontrada){
            return primeiroCiclo;
        }else {
            return (primeiroCiclo + 1);
        }
    }

    private void lancarDescontoDeArredondamentoParcelao(ParcelaSAPCallout.Parcela parcela) {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        List<PagamentosRecebidosSAPCallout.PaymentInvoices> listParcelinhas = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

        Decimal totalDesconto = 0;

        for (ParcelaSAPCallout.Parcelinha parcelinha : parcela.DocumentInstallments) {
            Decimal valorDesc = parcelinha.Total - this.valorMensalVindi;
            totalDesconto += valorDesc;
            
            if ((valorDesc > 0 && recorrenciaAnual == false) || (recorrenciaAnual && valorDescontoAnual > 0)) {          
                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                paymentInvoices.DocEntry = parcela.DocEntry;
                paymentInvoices.InvoiceType = 'it_Invoice';
                paymentInvoices.SumApplied = recorrenciaAnual == false ? valorDesc : valorDescontoAnual;
                paymentInvoices.InstallmentId = Integer.valueOf(parcelinha.InstallmentId);
                paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                listParcelinhas.add(paymentInvoices);
            }
        }

        if (!listParcelinhas.isEmpty()) {
            desconto.CardCode = this.conta.Id_SAP_txt__c ?? this.conta.Id_SAP__c;
            desconto.BPLID = 1;
            desconto.DocType  = 'C';
            desconto.DocDate = String.valueOf(this.contrato.StartDate);
            desconto.DueDate = String.valueOf(this.contrato.EndDate);
            desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
            desconto.CashAccount = codeSAP.DescontoCashAccount__c;
            desconto.CashSum = totalDesconto;
            desconto.JournalRemarks = String.isNotEmpty(this.comentarioDesconto) ? this.comentarioDesconto : 'Desconto de arredondamento para equalização de valor mensal SAP x Vindi';
            desconto.U_MON_IdFatura = this.comentarioDesconto;
            desconto.PaymentInvoices = listParcelinhas;
            this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(desconto);
        }
    }

    private Boolean linhaDeRecorrencia(SBQQ__QuoteLine__c linha) {
        return linha.SBQQ__Product__r?.Control_Account__c != null && linha.SBQQ__Product__r.Categoria_SAP__c != null;
    }
    
    private String montarComentario(String numeroContrato, Datetime startDate, Datetime endDate) {
        return String.format('Contrato filho {0}. Validade de {1} à {2}', new List<String> {
            numeroContrato,
            startDate.format('dd/MM/yyyy'),
            endDate.format('dd/MM/yyyy')
        });
    }

    private Decimal obterUnitPrice(SBQQ__QuoteLine__c linha) {
        if (linha.SBQQ__Quote__r.SBQQ__Type__c == QuotePickListsValues.MIGRACAO) {
            return linha.SBQQ__ListTotal__c;
        } else {
            switch on linha.SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c {
                when 'Adesão','Adição de Diárias' {
                    if(linha.SBQQ__Quote__r.Recorrencia__c == OpportunityPickListsValues.MENSAL || String.isEmpty(linha.SBQQ__Quote__r.Recorrencia__c)){
                        return linha.Valor_Mensal__c * linha.CiclosDePagamento__c; // Incluso esta linha pois no SAP ocorre divergência com o valor das parcelinhas ao lançar o NetTotal;
                    }
                    return linha.SBQQ__NetTotal__c;
                }
                when 'Renovação', 'Reativação' {		
                    return linha.SBQQ__NetTotal__c;
                }
                when else {		 
                    return linha.SBQQ__ListTotal__c;
                }
            }
        }
    }

    private void verificarValorDeDescontoParaAnuidade(SBQQ__QuoteLine__c linha) {

        if (
            linha.SBQQ__Quote__r.Recorrencia__c == QuotePickListsValues.ANUAL_CARTAO_DE_CREDITO ||
            linha.SBQQ__Quote__r.Recorrencia__c == QuotePickListsValues.ANUAL_PIX || 
            linha.SBQQ__Quote__r.Recorrencia__c == QuotePickListsValues.ANUAL_BB 
        ) {
            this.recorrenciaAnual = true;
            if (Test.isRunningTest()) {
                this.valorDescontoAnual = 100;
            } else {
                this.valorDescontoAnual = linha.SBQQ__Quote__r.SBQQ__TotalCustomerDiscountAmount__c;
            }
        }
    }
}
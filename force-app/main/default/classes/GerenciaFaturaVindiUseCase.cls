/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe para consultar lista de faturas na Vindi
 * @Data: 02/12/2021
 * @Alteração: Classe responsável por consultar faturas do cliente na Vindi, 
 ************* alterar forma de pagamento de uma parcela específica e enviar boleto por email
 * @Data: 29/12/2021
 */

public class GerenciaFaturaVindiUseCase {

    public static final String PRODUTO_TAXA_ADESAO = 'Taxa de Adesão';
    public static final String SALDO_MIGRADO = 'Saldo Migrado';
    public static final String COMPLEMENTO = 'Complemento';
    public static final String BOLETO = 'bank_slip';
    public static final String PAGO = 'paid';
    public static final String PENDENTE = 'pending';
    public static final String PROCESSANDO = 'processing';
    public static final String CANCELADO = 'canceled';
    public static final String REVISAO_DE_FRAUDE = 'fraud_review';
    private static final String FATURA_DTO_PENDENTE = 'Pendente';
    private static final String FATURA_DTO_PROCESSANDO = 'Processando';
    private static final String NOME_MODELO_BOLETO_UNICO = 'ModeloDoEmailDeBoletoUnico';
<<<<<<< HEAD
=======

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public String assuntoEmailBoleto = ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeBoletos();
    public String remetente = ConfiguracaoEmpresaUtils.obterRemetente();

    ContratoPaiRepository contratoPaiRepo;
    AccountRepository accountRepo;
    StaticResourceRepository staticResourceRepo;
    FaturaVindiCallout faturaVindiCallout;
    CobrancaVindiCallout cobrancaVindiCallOut;

    Log log;

    public GerenciaFaturaVindiUseCase() {
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.accountRepo = new AccountRepository();
        this.staticResourceRepo = new StaticResourceRepository();
        this.faturaVindiCallout = new FaturaVindiCallout();
        this.cobrancaVindiCallOut = new CobrancaVindiCallout();
    }

    public GerenciaFaturaVindiUseCase(Log log) {
        this();
        this.log = log;
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
    }

    public DetalhesFaturaDTO consultarFaturas (String idContratoPai) {
        Contrato_Pai__c contratoPai = contratoPaiRepo.obterPorIdTodosOsStatus(idContratoPai);

        return consultarFaturas(contratoPai, true);
    }

    public DetalhesFaturaDTO consultarFaturas (Contrato_Pai__c contratoPai, Boolean salvarLog) {
        if (contratoPai.Conta__r.Id_Vindi__c == null) {
            return new DetalhesFaturaDTO();
        }

<<<<<<< HEAD
        String urlQuery = String.format('customer_id={0}', new List<String> { contratoPai.Conta__r.Id_Vindi__c });
        FaturaVindiCallout.BillResponse resposta = this.faturaVindiCallout.consultarFaturasVindi(urlQuery);
=======
        FaturaVindiCallout.BillResponse resposta = faturaVindiCallout.consultarPorCliente(contratoPai.Conta__r.Id_Vindi__c);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        DetalhesFaturaDTO detalhesFatura = new DetalhesFaturaDTO();

        detalhesFatura.converterDa(resposta, null, null);

        if (salvarLog) {
            this.faturaVindiCallout.salvarLogs(contratoPai.Conta__c);
        }
        
        return detalhesFatura;
    }

    // Método específico para o Chatbot da Montreal
    public CobrancaDTO reemitirCobranca(FaturaDTO faturaEscolhida, String contratoPaiId) {
        CobrancaDTO cobranca = new CobrancaDTO();

        if(faturaEscolhida.pagamentoEmBoleto) {
            enviarEmailBoleto(contratoPaiId, faturaEscolhida.urlBoleto, faturaEscolhida.codigoDeBarras);
            cobranca.urlBoleto = faturaEscolhida.urlBoleto;
            return cobranca;
        }

        CobrancaVindiCallout.Charge charge = new CobrancaVindiCallout.Charge();
        charge.payment_method_code = BOLETO;

        CobrancaVindiCallout.ChargeResponse chargeResponse = this.cobrancaVindiCallOut.reemitirCobranca(charge, faturaEscolhida.idCobrancaAberta);

        cobranca.converterDa(chargeResponse);
        enviarEmailBoleto(contratoPaiId, cobranca.urlBoleto, cobranca.codigoDeBarras);
        this.cobrancaVindiCallOut.salvarLogs();
        return cobranca;
    }

    public CobrancaDTO reemitirCobranca(String idCobrancaAberta) {
        return reemitirCobranca(idCobrancaAberta, true);
    }

    public CobrancaDTO reemitirCobranca(String idCobrancaAberta, Boolean salvarLogs) {

        CobrancaVindiCallout.Charge charge = new CobrancaVindiCallout.Charge();
        charge.payment_method_code = BOLETO;

        CobrancaVindiCallout.ChargeResponse chargeResponse = this.cobrancaVindiCallOut.reemitirCobranca(charge, idCobrancaAberta);

        CobrancaDTO cobranca = new CobrancaDTO();
        cobranca.converterDa(chargeResponse);

        if (salvarLogs) {
            this.cobrancaVindiCallOut.salvarLogs();
        }

        return cobranca;
    }

    public DetalhesFaturaDTO consultarFaturasPeloIdDaConta(Id contaId) {
        Contrato_Pai__c contratoPai = this.contratoPaiRepo.obterPor(contaId);

        return consultarFaturas(contratoPai, false);
    }

<<<<<<< HEAD
    public DetalhesFaturaDTO consultaFaturasPaginadasPeloIdDaConta(Id contaId, Date dataInicio, Date dataFim) {
        Contrato_Pai__c contratoPai = this.contratoPaiRepo.obterPorAccountIdTodosOsStatus(contaId);

        if (contratoPai.Conta__r.Id_Vindi__c == null) {
            return new DetalhesFaturaDTO();
        }

        String urlQuery = String.format('customer_id={0}', new List<String> { contratoPai.Conta__r.Id_Vindi__c });
        FaturaVindiCallout.BillResponse resposta = this.faturaVindiCallout.consultarFaturasVindi(urlQuery);

        DetalhesFaturaDTO detalhesFatura = new DetalhesFaturaDTO();
        detalhesFatura.converterDa(resposta, dataInicio, dataFim);
        
        return detalhesFatura;
    }

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public void enviarEmailBoleto(String idContratoPai, String urlBoleto, String codigoDeBarras) {
        Contrato_Pai__c contratoPai = contratoPaiRepo.obterPorId(idContratoPai);
        Account conta = accountRepo.obterPorId(contratoPai.Conta__c);

        String[] destinatarios = new String[] {conta.Email__c};

        new Email (
            this.assuntoEmailBoleto, 
            montarCorpo(conta, urlBoleto, codigoDeBarras), 
            destinatarios, 
            this.remetente, 
            conta.Id
        ).enviar();
    }

    public Boolean enviarExtratoPorEmail(Account conta) {
        EmailExtratoFinanceiro emailExtratoFinanceiro = new EmailExtratoFinanceiro(new EmailExtratoFinanceiro.ExtratoPdf(conta));
        emailExtratoFinanceiro.adicionarDestinatario(conta.Email__c);

        return emailExtratoFinanceiro.enviar();
    }

    private String montarCorpo(Account conta, String urlBoleto, String codigoDeBarras) {
        StaticResource modelo = this.staticResourceRepo.obterPeloNome(NOME_MODELO_BOLETO_UNICO);

        return String.format(modelo.Body.toString(), new List<String> {
            conta.Name.substringBefore(' '),
            urlBoleto,
            codigoDeBarras
        });
    }


    public void salvarLogs () {
        this.faturaVindiCallout.salvarLogs();
        this.cobrancaVindiCallOut.salvarLogs();
    }

    public static Map <String, String> nomeAssinaturaMap = new Map <String, String>();
    public static Map <String, Integer> productItemCicloAtualMap = new Map <String, Integer>();
    public static Map <String, Integer> productItemCicloTotalMap = new Map <String, Integer>();

    public class DetalhesFaturaDTO {
        @AuraEnabled public List<FaturaDTO> faturas {get; set;}

        public DetalhesFaturaDTO() {
            this.faturas = new List<FaturaDTO>();
        }

        public void converterDa(FaturaVindiCallout.BillResponse billResponse, Date dataInicio, Date dataFim) {

            String idClienteVindi = String.valueOf(billResponse.bills[0].customer.id);

            construirMapAssinaturaProductItem(idClienteVindi);
            construirMapCicloAtualTotal(idClienteVindi);
            for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
                if (dataInicio != null && dataFim != null && bill?.period?.billing_at != null) {
                    Date dataCobranca = bill.period.billing_at.date();
                    Boolean dataCobrancaDentroDoRange = dataCobranca >= dataInicio && dataCobranca <= dataFim;
                    if (!dataCobrancaDentroDoRange) { continue; }
                }

                FaturaDTO fatura = new FaturaDTO();
                fatura.valorParcela = setValorParcela(bill?.amount);
                fatura.valorParcelaEmDecimal = Decimal.valueOf(bill?.amount);
<<<<<<< HEAD
                fatura.dataEmissao = Datetime.valueOf(String.valueOf(bill.created_at).substringBefore('T')).format('dd/MM/yyyy');
                fatura.status = bill?.status;
                fatura.statusClass = bill?.status;
                fatura.url = bill?.url;
=======
                fatura.status = bill?.status;
                fatura.statusClass = bill?.status;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                fatura.parcela = bill?.period?.cycle == null ? 'Fatura Avulsa' : bill?.period?.cycle;
                fatura.id = bill?.id;
                fatura.faturaPagaOuCancelada = bill.status == PAGO || bill.status == CANCELADO ? true : false;

                if(bill?.status == CANCELADO) {
                    fatura.faturaCancelada = true;
                }

                fatura.dataVencimento = bill?.period?.billing_at?.date()?.format();

                for (FaturaVindiCallout.Charge charge : bill.charges) {
<<<<<<< HEAD
                
                    if (charge.status == PAGO) {
                        fatura.dataPagamento = charge?.paid_at?.format().substringBefore(' ');
                    }else if (charge.status == PENDENTE || charge.status == PROCESSANDO) {
=======
                    DateTime dataVencimento = charge?.due_at;
                    fatura.dataVencimento = dataVencimento?.format().substringBefore(' ');

                    if (charge.status == PAGO) {
                        fatura.dataPagamento = charge?.paid_at?.format().substringBefore(' ');
                    } 
                    else if (charge.status == PENDENTE || charge.status == PROCESSANDO) {
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                        /* a Vindi não recomenda Reissue para cobranças em status processing, porém foi validado pelo PO */
                        fatura.idCobrancaAberta = charge?.id;
                        fatura.urlBoleto = charge?.print_url;
                        fatura.codigoDeBarras = charge?.last_transaction?.gateway_response_fields?.typable_barcode;
<<<<<<< HEAD
=======

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                        fatura.formaPagamento = charge?.payment_method?.code;
                        DateTime dataVencimento = charge?.due_at;
                        fatura.dataVencimento = dataVencimento?.format().substringBefore(' ');
                        fatura.pagamentoEmBoleto = false;

                        if (charge?.payment_method?.code == BOLETO) {
                            fatura.pagamentoEmBoleto = true;
                        }
                        
                        if(dataVencimento != null && dataVencimento.date() <= Date.today()) {
                            fatura.permiteGerarBoletoPeloCliente = true;
                        }
                        
                        if(!fatura.pagamentoEmBoleto && !fatura.faturaCancelada) {
                            fatura.permiteGerarBoletoPeloAtendente = true;
                        }

                        // se o cliente é debito e a data de emissão de boleto é inferior ou igual a data de vencimento daquela cobrança,
                        // então a cobrança está em processamento bancário e deve-se exibir a mensagem de alerta para o atendente

                        if(charge.isDebitoEmConta() && dataVencimento != null && dataVencimento.date() >= Date.today()) {
                            fatura.cobrancaEmProcessamentoBancario = true;
                        }
                        
                        if(!fatura.pagamentoEmBoleto && !fatura.faturaCancelada) {
                            fatura.permiteGerarBoletoPeloAtendente = true;
                        }
                        
                        if(dataVencimento != null && dataVencimento.date() <= Date.today()) {
                            fatura.permiteGerarBoletoPeloCliente = true;
                        }

                        // se o cliente é debito e a data de emissão de boleto é inferior ou igual a data de vencimento daquela cobrança,
                        // então a cobrança está em processamento bancário e deve-se exibir a mensagem de alerta para o atendente

                        if(charge.isDebitoEmConta() && dataVencimento != null && dataVencimento.date() >= Date.today()) {
                            fatura.cobrancaEmProcessamentoBancario = true;
                        }
                    }
                }
                fatura.converterDa(bill);
                faturas.add(fatura);
            }
        }

        public String setValorParcela(String valorParcela) {
            String cents = valorParcela.SubstringAfter('.');
            
            if(cents.length() == 1) {
                cents = valorParcela.substringAfter('.') + '0';
            }
            
            valorParcela = valorParcela.substringBefore('.');
            
            return (valorParcela + ',' + cents);
        }

        public void construirMapCicloAtualTotal(String idClienteVindi){
            try {
                AssinaturaVindiCallout assinaturaVindiCallout = new AssinaturaVindiCallout();
                assinaturaVindiCallout.SubscriptionResponse subscriptionResponse = new assinaturaVindiCallout.SubscriptionResponse();
                subscriptionResponse = assinaturaVindiCallout.obterAssinaturaPorCustomer(idClienteVindi);
                
                for(assinaturaVindiCallout.Subscription sub : subscriptionResponse.Subscriptions){
                    for(assinaturaVindiCallout.ProductItem productItem : sub.product_items){
                        productItemCicloAtualMap.put(String.valueOf(productItem.id), Integer.valueOf(productItem.uses));
                        productItemCicloTotalMap.put(String.valueOf(productItem.id), Integer.valueOf(productItem.cycles));
                    }
                }
            } catch (Exception e) {
                new Log().excecao(e);
            }
        }

        public void construirMapAssinaturaProductItem(String idClienteVindi){
            SubscriptionRepository subscriptionRepository = new SubscriptionRepository();
            List <SBQQ__Subscription__c> assinaturaList = subscriptionRepository.obterPorIdClienteVindi(idClienteVindi);
            
            for(SBQQ__Subscription__c assinatura : assinaturaList){
                nomeAssinaturaMap.put(assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c, assinatura.Name);
            }
        }
    }

    public class FaturaDTO {
        @AuraEnabled public Decimal valorParcelaEmDecimal {get; set;}
        @AuraEnabled public String dataVencimento {get; set;}
        @AuraEnabled public String dataEmissao {get; set;}
        @AuraEnabled public String idCobrancaAberta {get; set;}
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String dataPagamento {get; set;}
        @AuraEnabled public String valorParcela {get; set;}
        @AuraEnabled public Decimal valorParcelaEmDecimal {get; set;}
        @AuraEnabled public String status {get {return status;} set{status = deParaStatus(value);}}
        @AuraEnabled public String statusClass {get {return statusClass;} set{statusClass = deParaStatusClass(value);}}
        @AuraEnabled public String parcela {get; set;}
        @AuraEnabled public String urlBoleto {get; set;}
<<<<<<< HEAD
        @AuraEnabled public String url {get; set;}
        @AuraEnabled public String codigoDeBarras {get; set;}
=======
        @AuraEnabled public String codigoDeBarras {get; set;}
        @AuraEnabled public List<ProdutoDTO> produtos {get; set;}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        @AuraEnabled public String formaPagamento {get; set;}
        @AuraEnabled public List<ProdutoDTO> produtos {get; set;}
        @AuraEnabled public Boolean pagamentoEmBoleto {get; set;}
        @AuraEnabled public Boolean faturaCancelada {get; set;}
<<<<<<< HEAD
        @AuraEnabled public Boolean faturaPagaOuCancelada {get; set;}
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        @AuraEnabled public Boolean permiteGerarBoletoPeloAtendente {get; set;}
        @AuraEnabled public Boolean permiteGerarBoletoPeloCliente {get; set;}
        @AuraEnabled public Boolean cobrancaEmProcessamentoBancario {get; set;}
        Map<String, String> statusMap = new Map<String,String>
        {
            'paid' => 'Paga',
            'pending' => 'Pendente',
            'canceled' => 'Cancelada',
            'processing' => 'Processando',
            'fraud_review' => 'Em revisão de fraude'
        };
<<<<<<< HEAD
=======

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Map<String, String> statusClassMap = new Map<String,String>
        {
            'paid' => 'pagaStatusClass',
            'pending' => 'pendenteStatusClass',
            'canceled' => 'canceladaStatusClass'
        };

        public FaturaDTO() {
            pagamentoEmBoleto = false;
            faturaCancelada = false;
            permiteGerarBoletoPeloAtendente = false;
            permiteGerarBoletoPeloCliente = false;
            cobrancaEmProcessamentoBancario = false;
            produtos = new List<ProdutoDTO>();
        }

        public void converterDa(FaturaVindiCallout.BillExtension bill) {
            for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                ProdutoDTO produto = new ProdutoDTO();
                produto.nomeProduto = billItem?.product?.name == SALDO_MIGRADO ? COMPLEMENTO : billItem?.product?.name;
                produto.valorProduto = setValorProduto(billItem?.amount);
                produto.valorProdutoEmDecimal = Decimal.valueOf(billItem?.amount);
<<<<<<< HEAD
                produto.numeroAssinatura = nomeAssinaturaMap.get(billItem?.product_item?.id);
                String producItemId = billItem?.product_item?.id;
                String cicloAtual = String.valueOf(productItemCicloAtualMap.get(producItemId));
                String cicloTotal = String.valueOf(productItemCicloTotalMap.get(producItemId));
                
                if(cicloAtual != null && Decimal.valueOf(billItem.amount) >= 0.00){
                    produto.cicloAtualTotal = cicloAtual + '/' + cicloTotal;
                    
                    if(Integer.valueOf(cicloAtual) > 1){
                        productItemCicloAtualMap.put(producItemId, productItemCicloAtualMap.get(producItemId)-1);
                    }
                }
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

                if (billItem.quantity > '0' && billItem.product.name != PRODUTO_TAXA_ADESAO) {
                    produto.quantidadeProduto = billItem?.quantity;
                }
                produtos.add(produto);
            }
        }

        public String setValorProduto(String valorProduto) {
            String cents = valorProduto.SubstringAfter('.');
            
            if(cents.length() == 1) {
                cents = valorProduto.substringAfter('.') + '0';
            }
           
            valorProduto = valorProduto.substringBefore('.');
            
            return (valorProduto + ',' + cents);
        }

        public String deParaStatus(String value) {
            if(statusMap.containsKey(value)) {
                return statusMap.get(value);
            }

            return value;
        }

        // Utilizado somente no mobile
        public String deParaStatusClass(String value) {
            if(statusClassMap.containsKey(value)) {
                return statusClassMap.get(value);
            }

            return 'defaultStatusClass';
        }

        // Específico para Chatbot da Montreal
        public Boolean isFaturaEmAberto() {
            return statusPendente() || statusProcessandoEDataDeVencimentoMenorQueHojeMenosDiasParametrizados();
        }

        private Boolean statusPendente() {return this.status == FATURA_DTO_PENDENTE;}

        private Boolean statusProcessandoEDataDeVencimentoMenorQueHojeMenosDiasParametrizados() {
            Datetime dataEstendida = Datetime.now().addDays(-ConfiguracaoEmpresaUtils.obterDiaParaConsultarAdimplencia());
            String dataEstendidaFormatada = dataEstendida.format('dd/MM/yyyy');

            return this.status == FATURA_DTO_PROCESSANDO && Date.parse(this.dataVencimento) < Date.parse(dataEstendidaFormatada);
        }
    }

    public class ProdutoDTO {
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public String valorProduto {get; set;}
        @AuraEnabled public Decimal valorProdutoEmDecimal {get; set;}
        @AuraEnabled public String quantidadeProduto {get; set;}
        @AuraEnabled public String cicloAtualTotal = '';
        @AuraEnabled public String numeroAssinatura {get; set;}
    }

    public class CobrancaDTO {
        @AuraEnabled public string idCobrancaBoleto { get; set; }
        @AuraEnabled public string status { get; set; }
        @AuraEnabled public String urlBoleto {get; set;}
        @AuraEnabled public String codigoDeBarras {get; set;}
        @AuraEnabled public String formaPagamento {get; set;}
        @AuraEnabled public String dataVencimento {get; set;}
        @AuraEnabled public Boolean ocorreuExcecao {get; set;}

        public void converterDa(CobrancaVindiCallout.ChargeResponse chargeResponse) {
            idCobrancaBoleto = chargeResponse?.charge?.id;
            status = chargeResponse?.charge?.status;
            urlBoleto = chargeResponse?.charge?.print_url;
            codigoDeBarras = chargeResponse?.charge?.last_transaction?.gateway_response_fields?.typable_barcode;
            formaPagamento = chargeResponse?.charge?.payment_method.code;
            dataVencimento = chargeResponse?.charge?.due_at?.format('dd/MM/yyyy');
        }

        public CobrancaDTO ocorreuExcecao() {
            this.ocorreuExcecao = true;
            
            return this;
        }
    }
}
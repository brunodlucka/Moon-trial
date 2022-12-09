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
    public static final String BOLETO = 'bank_slip';
    public static final String PAGO = 'paid';
    public static final String PENDENTE = 'pending';
    public static final String PROCESSANDO = 'processing';
    public static final String CANCELADO = 'canceled';
    public static final String REVISAO_DE_FRAUDE = 'fraud_review';
    private static final String FATURA_DTO_PENDENTE = 'Pendente';
    private static final String FATURA_DTO_PROCESSANDO = 'Processando';
    private static final String NOME_MODELO_BOLETO_UNICO = 'ModeloDoEmailDeBoletoUnico';

    public String assuntoEmailBoleto = ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeBoletos();
    public String remetente = ConfiguracaoEmpresaUtils.obterRemetente();

    ContratoPaiRepository contratoPaiRepo;
    AccountRepository accountRepo;
    StaticResourceRepository staticResourceRepo;
    FaturaVindiCallout faturaVindiCallout;
    CobrancaVindiCallout cobrancaVindiCallOut;

    public GerenciaFaturaVindiUseCase() {
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.accountRepo = new AccountRepository();
        this.staticResourceRepo = new StaticResourceRepository();
        this.faturaVindiCallout = new FaturaVindiCallout();
        this.cobrancaVindiCallOut = new CobrancaVindiCallout();
    }

    public DetalhesFaturaDTO consultarFaturas (String idContratoPai) {
        Contrato_Pai__c contratoPai = contratoPaiRepo.obterPorId(idContratoPai);

        return consultarFaturas(contratoPai, true);
    }

    public DetalhesFaturaDTO consultarFaturas (Contrato_Pai__c contratoPai, Boolean salvarLog) {
        if (contratoPai.Id_Assinatura_Vindi__c == null) {
            return new DetalhesFaturaDTO();
        }

        FaturaVindiCallout.BillResponse resposta = faturaVindiCallout.consultarPor(contratoPai.Id_Assinatura_Vindi__c);

        DetalhesFaturaDTO detalhesFatura = new DetalhesFaturaDTO();

        detalhesFatura.converterDa(resposta);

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

    // private String montarHtmlDeEnvio(Account conta, String urlBoleto) {
    //     return '<table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="width: 15%;"></td><td style="width: 70%;"><table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="background-color: rgb(255, 0, 0); width: 100%;"><div style="text-align:center"><img alt="Logo Motreal" src="https://montrealviagens--dev1--sdoc.visualforce.com/servlet/servlet.ImageServer?id=0150500000057CHAAY&amp;oid=00D050000008qtFEAQ" /></div></td></tr></tbody></table><table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;"><span style="font-family:arial;"><span style="font-family:arial;"><span style="color:#000000;"><span style="font-family:arial;"><span style="color:#000000;"><br />Olá&nbsp;<strong>'+conta.Name.substringBefore(' ')+'</strong>,</span></span></span></span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Segue boleto para pagamento da parcela:<br />Clique <a href='+urlBoleto+'>aqui</a> para acessar. <br /></span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;"></span></span><strong><span style="font-family:arial,sans-serif;">Haa... caso precise falar conosco, você pode resolver tudo pelo&nbsp;<a href="https://api.whatsapp.com/send?1=pt_BR&amp;phone=5561996863311">WhatsApp</a></span></strong><span style="color:#222222;"><span style="font-family:arial,sans-serif;"><br /><br />Reserve seu hotel, compre mais diárias, esclareça dúvidas ou resolva assuntos financeiros com mais agilidade. Salve nosso numero (61) 99686-3311 e quando precisar é só enviar um Zap.</span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Obrigado!<br />Montreal Viagens</span></span></span></span></td></tr><tr><td style="width: 993px;"><br /><span style="font-size:8pt;">Itens importante sobre sua assinatura:<br />O inteiro teor do regulamento geral de utilização do seu Plano de Hospedagem, encontra-se disponível no<br /> link:&nbsp;https://www.viagensmontreal.com/como-funciona. O Regulamento contém todas as informações necessárias para a<br /> plena utilização da sua Assinatura, sobretudo no que tange à:<br /> direitos e deveres do Cliente; renovação automática; cancelamento; prazo de utilização da das diárias e; marcação das<br /> reservas.<br /> Pagamento:&nbsp;A assinatura Montreal Viagens é anual, com pagamento parcelado em 12 vezes mensais, conforme<br /> descriminado acima. Debitaremos o valor da parcela todo mês, no meio de pagamento escolhido.<br /> Renovação:&nbsp;As assinaturas possuem renovação automática a cada ano.<br /> Validade:&nbsp;As diárias terão validade de 12 meses para utilização a contar da data de início do contrato. Caso renove sua<br /> assinatura, as diárias passarão a ter validade de 24 meses.<br /> Utilização:&nbsp;As diárias já poderão ser utilizadas logo após o pagamento da 3ª parcela.<br /> Taxa de Adesão:&nbsp;Em contrapartida à isenção da Taxa de Adesão concedida, o cliente ficará sujeito ao cumprimento do<br /> prazo de permanência mínima de 12 (doze) meses, período no qual não poderá cancelar o plano contratado, sob pena de<br /> multa de até o valor da Taxa de Adesão.</span></td> </tr> <tr> <td style="background-color: rgb(221, 221, 221); width: 100%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>Enviado por Montreal Viagens</strong></span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">MONTREAL - HOTÉIS VIAGENS E TURISMO S.A. CNPJ 02.703.809/0001-05 SMAS, Área 6580, Trecho 1, ParkShopping</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">Corporate Torre 1, 3° andar -Guará, Brasília - DF, 71219-900</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>https://www.viagensmontreal.com/</strong></span></span></span></td> </tr> </tbody> </table> </td> </tr> </tbody> </table> </td> <td style="width: 15%;"> </td> </tr> </tbody></table>';
    // }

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

    public class DetalhesFaturaDTO {
        @AuraEnabled public List<FaturaDTO> faturas {get; set;}

        public DetalhesFaturaDTO() {
            this.faturas = new List<FaturaDTO>();
        }

        public void converterDa(FaturaVindiCallout.BillResponse billResponse) {
            for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
                FaturaDTO fatura = new FaturaDTO();
                fatura.valorParcela = setValorParcela(bill?.amount);
                fatura.valorParcelaEmDecimal = Decimal.valueOf(bill?.amount);
                fatura.status = bill?.status;
                fatura.statusClass = bill?.status;
                fatura.parcela = bill?.period?.cycle;
                fatura.id = bill?.id;
                if(bill?.status == CANCELADO) {
                    fatura.faturaCancelada = true;
                }

                for (FaturaVindiCallout.Charge charge : bill.charges) {
                    fatura.dataVencimento = charge?.due_at?.format().substringBefore(' ');
                    if (charge.status == PAGO) {
                        fatura.dataPagamento = charge?.paid_at?.format().substringBefore(' ');
                    }
                    else if (charge.status == PENDENTE || charge.status == PROCESSANDO) {
                        /* a Vindi não recomenda Reissue para cobranças em status processing, porém foi validado pelo PO */
                        fatura.idCobrancaAberta = charge?.id;
                        fatura.urlBoleto = charge?.print_url;
                        fatura.codigoDeBarras = charge?.last_transaction?.gateway_response_fields?.typable_barcode;

                        fatura.formaPagamento = charge?.payment_method?.code;

                        if (charge?.payment_method?.code == BOLETO) {
                            fatura.pagamentoEmBoleto = true;
                        }
                        else {
                            fatura.pagamentoEmBoleto = false;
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
    }

    public class FaturaDTO {
        @AuraEnabled public String dataVencimento {get; set;}
        @AuraEnabled public String idCobrancaAberta {get; set;}
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String dataPagamento {get; set;}
        @AuraEnabled public String valorParcela {get; set;}
        @AuraEnabled public Decimal valorParcelaEmDecimal {get; set;}
        @AuraEnabled public String status {get {return status;} set{status = deParaStatus(value);}}
        @AuraEnabled public String statusClass {get {return statusClass;} set{statusClass = deParaStatusClass(value);}}
        @AuraEnabled public String parcela {get; set;}
        @AuraEnabled public String urlBoleto {get; set;}
        @AuraEnabled public String codigoDeBarras {get; set;}
        @AuraEnabled public List<ProdutoDTO> produtos {get; set;}
        @AuraEnabled public String formaPagamento {get; set;}
        @AuraEnabled public Boolean pagamentoEmBoleto {get; set;}
        @AuraEnabled public Boolean faturaCancelada {get; set;}
        Map<String, String> statusMap = new Map<String,String>
        {
            'paid' => 'Paga',
            'pending' => 'Pendente',
            'canceled' => 'Cancelada',
            'processing' => 'Processando',
            'fraud_review' => 'Em revisão de fraude'
        };

        Map<String, String> statusClassMap = new Map<String,String>
        {
            'paid' => 'pagaStatusClass',
            'pending' => 'pendenteStatusClass',
            'canceled' => 'canceladaStatusClass'
        };

        public FaturaDTO() {
            produtos = new List<ProdutoDTO>();
        }

        public void converterDa(FaturaVindiCallout.BillExtension bill) {
            for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                ProdutoDTO produto = new ProdutoDTO();
                produto.nomeProduto = billItem?.product?.name;
                produto.valorProduto = setValorProduto(billItem?.amount);
                produto.valorProdutoEmDecimal = Decimal.valueOf(billItem?.amount);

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
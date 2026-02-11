public without sharing class PaginaAceiteController {
    public static final String STATUS_EXCECAO = 'EXCECAO';
    public static final String MENSAGEM_EXCECAO = 'Ocorreu um erro ao acessar o servidor: ';

    @AuraEnabled
    public static String obterInformacoesDoProcessoDeAssinaturaDoCliente(String quoteId) {
        try {
            SBQQ__Quote__c cotacao = new QuoteRepository().obterPorId(quoteId);
            if(cotacao == null)
                throw new GenericException('Cotação não encontrada!');

            Account conta = new AccountRepository().obterPorId(cotacao.SBQQ__Account__c);
            if(conta == null)
                throw new GenericException('Cotação não possui Conta vinculada!');

            List<SBQQ__QuoteLine__c> assinaturas = new QuoteLineRepository().obterPorCotacao(new List<String>{cotacao.Id});

            return JSON.serialize(new PaginaAceiteDTO(cotacao, conta, assinaturas), false);

        } catch (Exception e) {
            new Log().excecao(e);
            return JSON.serialize(new PaginaAceiteDTO().erro(MENSAGEM_EXCECAO + e.getMessage()),false);
        }
    }

    @AuraEnabled
    public static PerfilPagamentoVindiCallOut.ResultadoTokenizacao realizarTokenizacao(String body){
        try {
            PerfilPagamentoVindiCallOut perfilPagamentoVindiCallout = new PerfilPagamentoVindiCallOut();
            return perfilPagamentoVindiCallout.tokenizar(body);
        } catch (Exception e) {
            new Log().excecao(e);
            return null;
        }
    }

    @AuraEnabled
    public static RespostaDTO enviarDadosBancarios(PaginaAceiteDTO paginaAceite){
        try {
            EnvioDadosBancarioVindiUseCase.Resposta resposta;
            EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametros = paginaAceite.obterParametrosParaProcessoDeComunicacaoVindi();
            resposta = useCaseFactory(paginaAceite.dadosPagamento.tipoPagamento, parametros).iniciar();
            return new RespostaDTO().converterDa(resposta);
        } catch (Exception e) {
            new Log().excecao(e);
            return new RespostaDTO().erro(MENSAGEM_EXCECAO + e.getMessage());
        }
    }

    private static EnvioDadosBancarioVindiUseCase useCaseFactory(String formaPagamento, EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametros) {
        switch on formaPagamento {
            when 'Cartão de Crédito' {
                return new EnvioDadosCartaoCreditoVindiUseCase(parametros);
            }	
            when 'PIX' {		
                return new EnvioDadosPIXVindiUseCase(parametros);
            }
            when 'BB Realiza' {
                return new EnvioDadosBBRealizaVindiUseCase(parametros);
            }
            when 'Boleto' {
                return new EnvioDadosBoletoVindiUseCase(parametros);
            }
            when else {		  
                return new EnvioDadosDebitoContaVindiUseCase(parametros);
            }
        }
    }

    @AuraEnabled
    public static RespostaDTO atualizaContaEContatoAntesDaIntegracao(PaginaAceiteDTO paginaAceite){
        try {
            new EnvioDadosBancarioVindiUseCase(paginaAceite.obterParametrosParaPreenchimentoDeObjetosObrigatorios()).efetuarOperacoesSalesforce();
            return new RespostaDTO().sucessoAoEfetuarOperacoesSalesforce();

        } catch (DmlException e) {
            new Log().excecao(e);
            return new RespostaDTO().erro(MENSAGEM_EXCECAO + e.getDmlMessage(0));

        } catch (Exception e) {
            new Log().excecao(e);
            return new RespostaDTO().erro(MENSAGEM_EXCECAO + e.getMessage());
        }
    }

    public class PaginaAceiteDTO {
        @AuraEnabled public DadosCadastraisDTO dadosCadastrais {get; set;}
        @AuraEnabled public DadosPagamentoDTO dadosPagamento {get; set;}
        @AuraEnabled public List<DetalhesAssinaturaDTO> detalhesAssinatura {get; set;}
        @AuraEnabled public String totalGeral {get; set;}
        @AuraEnabled public String chavePublicaVindi {get; set;}
        @AuraEnabled public String endpointTokenizacao {get; set;}
        @AuraEnabled public String paymentProfileToken {get; set;}
        @AuraEnabled public String quoteId {get; set;}
        @AuraEnabled public Boolean clienteFidelizado {get; set;}
        @AuraEnabled public String status {get; set;}
        @AuraEnabled public String mensagem {get; set;}
        @AuraEnabled public Boolean dadosDePagamentoEnviado {get; set;}
        @AuraEnabled public String planoPagamentoEscolhido {get; set;}
        @AuraEnabled public String tipoDeRecorrencia {get; set;}
        @AuraEnabled public String parcelamento {get; set;}
        @AuraEnabled public String origemOportunidade {get; set;}



        public PaginaAceiteDTO(){}

        public PaginaAceiteDTO(SBQQ__Quote__c cotacao, Account conta, List<SBQQ__QuoteLine__c> assinaturas) {
            obterChavePublica();
            obterEndpointTokenizacao();
            montarDetalhesDaAssinatura(assinaturas);
            montarDadosCadastrais(conta);
            this.dadosDePagamentoEnviado = cotacao.Dados_Pagamento_Enviado_a_Vindi__c;
            this.planoPagamentoEscolhido = cotacao.Forma_de_Pagamento__c;
            this.tipoDeRecorrencia = cotacao.Recorrencia__c;
            this.parcelamento = cotacao.Parcelamento__c;
            this.origemOportunidade = cotacao.SBQQ__Opportunity2__r.Origem_da_Oportunidade__c; 
            this.dadosPagamento = new DadosPagamentoDTO();
            if(cotacao.DataProvavelVencimento__c != null){
                if(cotacao.DataProvavelVencimento__c >= Date.today()){
                    this.dadosPagamento.dataDoProvavelVencimento = String.valueOf(cotacao.DataProvavelVencimento__c);
                }else {
                    this.dadosPagamento.dataDoProvavelVencimento = String.valueOf(Date.today());
                }
                
                this.dadosPagamento.dataDoProvavelVencimentoPrePreenchida = true;
            }else {
                this.dadosPagamento.dataDoProvavelVencimento = String.valueOf(Date.today());
                this.dadosPagamento.dataDoProvavelVencimentoPrePreenchida = false;
            }
        }

        public void montarDetalhesDaAssinatura(List<SBQQ__QuoteLine__c> assinaturas) {
            Decimal somaTotal = 0;
            this.detalhesAssinatura = new List<DetalhesAssinaturaDTO>();
            for(SBQQ__QuoteLine__c assinatura : assinaturas) {
                somaTotal += assinatura.SBQQ__NetTotal__c;
                this.clienteFidelizado = assinatura.SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c;
                this.detalhesAssinatura.add(new DetalhesAssinaturaDTO(assinatura));
            }
            this.totalGeral = 'R$ '+ somaTotal.format();
        }

        public EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaPreenchimentoDeObjetosObrigatorios(){

            EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcesso = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();

            parametrosProcesso.nome = this.dadosCadastrais.nome;
            parametrosProcesso.sobreNome = this.dadosCadastrais.sobreNome;
            parametrosProcesso.cpf = this.dadosCadastrais.numeroDocumento;
            parametrosProcesso.email = this.dadosCadastrais.email;
            parametrosProcesso.celular = this.dadosCadastrais.celular;
            parametrosProcesso.dataNascimento = this.dadosCadastrais.dataNascimento;
            parametrosProcesso.cep = this.dadosCadastrais.cep;
            parametrosProcesso.logradouro = this.dadosCadastrais.logradouro;
            parametrosProcesso.numero = this.dadosCadastrais.numero;
            parametrosProcesso.bairro = this.dadosCadastrais.bairro;
            parametrosProcesso.complemento = this.dadosCadastrais.complemento;
            parametrosProcesso.cidade = this.dadosCadastrais.cidade;
            parametrosProcesso.estado = this.dadosCadastrais.estado;
            parametrosProcesso.quoteId = this.quoteId;

            return parametrosProcesso;
        }

        public void montarDadosCadastrais(Account conta) {
            this.dadosCadastrais = new DadosCadastraisDTO(conta);
        }

        public EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaProcessoDeComunicacaoVindi() {
            EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcesso = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();
            parametrosProcesso.paymentProfileToken = this.paymentProfileToken;
            parametrosProcesso.agencia = this.dadosPagamento.agencia;
            parametrosProcesso.conta = this.dadosPagamento.contaCorrente;
            parametrosProcesso.banco = this.dadosPagamento.banco;
            parametrosProcesso.dataDoProvavelVencimento = this.dadosPagamento.dataDoProvavelVencimento;
            parametrosProcesso.codigoOperacao = this.dadosPagamento.codigoOperacao;
            parametrosProcesso.incrementaCodigoOptanteBradesco = false;
            parametrosProcesso.codigoOptanteBradescoUseCase = new CodigoOptanteBradescoUseCase();

            parametrosProcesso.recorrencia = this.dadosPagamento.recorrenciaConvertida();
            parametrosProcesso.parcelamento = this.dadosPagamento.parcelamento;

            parametrosProcesso.quoteId = this.quoteId;
            parametrosProcesso.nome = this.dadosCadastrais.nome;
            parametrosProcesso.sobreNome = this.dadosCadastrais.sobreNome;
            parametrosProcesso.cpf = this.dadosCadastrais.numeroDocumento;
            parametrosProcesso.email = this.dadosCadastrais.email;
            parametrosProcesso.celular = this.dadosCadastrais.celular;
            parametrosProcesso.dataNascimento = this.dadosCadastrais.dataNascimento;
            parametrosProcesso.cep = this.dadosCadastrais.cep;
            parametrosProcesso.logradouro = this.dadosCadastrais.logradouro;
            parametrosProcesso.numero = this.dadosCadastrais.numero;
            parametrosProcesso.bairro = this.dadosCadastrais.bairro;
            parametrosProcesso.complemento = this.dadosCadastrais.complemento;
            parametrosProcesso.cidade = this.dadosCadastrais.cidade;
            parametrosProcesso.estado = this.dadosCadastrais.estado;
            return parametrosProcesso;
        }

        public void obterChavePublica() {
            this.chavePublicaVindi = ConfiguracaoEmpresaUtils.obterChavePublicaVindi();
        }

        public void obterEndpointTokenizacao() {
            this.endpointTokenizacao = ConfiguracaoEmpresaUtils.obterEndpointTokenizacaoVindi();
        }

        public PaginaAceiteDTO erro(String mensagem) {
            this.mensagem = mensagem;
            this.status = STATUS_EXCECAO;
            return this;
        }
    }

    public class DadosCadastraisDTO {
        @AuraEnabled public String nome {get; set;}
        @AuraEnabled public String sobreNome {get; set;}
        @AuraEnabled public String numeroDocumento {get; set;}
        @AuraEnabled public String tipoDocumento {get; set;}
        @AuraEnabled public String email {get; set;}
        @AuraEnabled public String celular {get; set;}
        @AuraEnabled public String dataNascimento {get; set;}
        @AuraEnabled public String cep {get; set;}
        @AuraEnabled public String logradouro {get; set;}
        @AuraEnabled public String numero {get; set;}
        @AuraEnabled public String bairro {get; set;}
        @AuraEnabled public String complemento {get; set;}
        @AuraEnabled public String cidade {get; set;}
        @AuraEnabled public String estado {get; set;}

        public DadosCadastraisDTO() {}

        public DadosCadastraisDTO(Account acc) {
            converterDaConta(acc);
        }

        public void converterDaConta(Account acc) {
            nome = acc.Name.substringBefore(' ');
            sobreNome = acc.Name.substringAfter(' ');
            numeroDocumento = acc.Numero_do_Documento_2__c;
            tipoDocumento = acc.Tipo_do_Documento__c;
            email = acc.Email__c;
            celular = acc.Celular__c;
            dataNascimento = String.valueOf(acc.Data_de_Nascimento__c);
            cep = acc.BillingPostalCode;
            logradouro = acc.BillingStreet;
            numero = acc.Numero_Local__c;
            bairro = acc.Bairro__c;
            complemento = acc.Complemento__c;
            cidade = acc.BillingCity;
            estado = acc.BillingState;
        }
    }

    public class DetalhesAssinaturaDTO {
        @AuraEnabled public String planoContratado {get; set;}
        @AuraEnabled public String numeroDiariasContratadas {get; set;}
        @AuraEnabled public String valorMensal {get; set;}
        @AuraEnabled public String valorTotal {get; set;}
        @AuraEnabled public String totalAdesao {get; set;}
        @AuraEnabled public String descontoAdicionalValor {get; set;}
        @AuraEnabled public String descontoAdicionalPercentual {get; set;}
        @AuraEnabled public Boolean produtoAdesao {get; set;}
        public DetalhesAssinaturaDTO() {}

        public DetalhesAssinaturaDTO(SBQQ__QuoteLine__c assinatura) {
            converterDoPlano(assinatura);
        }

        public void converterDoPlano(SBQQ__QuoteLine__c assinatura) {
            planoContratado = assinatura.SBQQ__ProductName__c;
            numeroDiariasContratadas = assinatura.SBQQ__Quantity__c?.format();
            valorMensal = 'R$ '+ assinatura.Valor_Mensal__c?.format();
            valorTotal = 'R$ '+ assinatura.SBQQ__NetTotal__c?.format();
            descontoAdicionalValor = 'R$ '+ assinatura.SBQQ__AdditionalDiscount__c?.format();
            descontoAdicionalPercentual = assinatura.SBQQ__Discount__c == null ? '0 %' : assinatura.SBQQ__Discount__c.format() + ' %';
            produtoAdesao = false;

            if(assinatura.SBQQ__ProductCode__c == ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO) {
                valorTotal = 'R$ '+ assinatura.SBQQ__NetTotal__c?.format();
                totalAdesao = 'R$ '+ assinatura.SBQQ__NetTotal__c?.format();
                produtoAdesao = true;
            }
        }
    }

    public class DadosPagamentoDTO {
        @AuraEnabled public String tipoPagamento {get; set;}
        @AuraEnabled public String nomeTitularCartao {get; set;}
        @AuraEnabled public String numeroCartao {get; set;}
        @AuraEnabled public String validadeCartao {get; set;}
        @AuraEnabled public String bandeiraCartao {get; set;}
        @AuraEnabled public String codigoSegurancaCartao {get; set;}
        @AuraEnabled public String banco {get; set;}
        @AuraEnabled public String contaCorrente {get; set;}
        @AuraEnabled public String agencia {get; set;}
        @AuraEnabled public String dataVencimentoDebitoConta {get; set;}
        @AuraEnabled public String dataDoProvavelVencimento {get; set;}
        @AuraEnabled public Boolean dataDoProvavelVencimentoPrePreenchida {get; set;}
        @AuraEnabled public String codigoOperacao {get; set;}
        @AuraEnabled public String recorrencia { get; set; }
        @AuraEnabled public String parcelamento { get; set; }

        public String recorrenciaConvertida() {
            if (recorrencia == 'Anual' && tipoPagamento == OpportunityPickListsValues.CARTAO_CREDITO) {
                return OpportunityPickListsValues.ANUAL_CARTAO_CREDITO;
            } 

            if (recorrencia == 'Anual' && tipoPagamento == OpportunityPickListsValues.PIX) {
                return OpportunityPickListsValues.ANUAL_PIX;
            }

            if (recorrencia == 'Anual' && tipoPagamento == OpportunityPickListsValues.BB_REALIZA) {
                return OpportunityPickListsValues.ANUAL_BB_REALIZA;
            }

            return recorrencia;
        }
    }

    public class RespostaDTO {
        @AuraEnabled public String status {get; set;}
        @AuraEnabled public String mensagem {get; set;}

        public RespostaDTO converterDa(EnvioDadosBancarioVindiUseCase.Resposta resposta) {
            this.status = resposta.status;
            this.mensagem = resposta.mensagem;
            return this;
        }

        public RespostaDTO erro(String mensagem) {
            this.mensagem = mensagem;
            this.status = STATUS_EXCECAO;
            return this;
        }

        // public RespostaDTO sucessoAoAlterarDescontoAdesaoDebitoConta() {
        //     this.status = 'SUCESSO';
        //     return this;
        // }

        public RespostaDTO sucessoAoEfetuarOperacoesSalesforce(){
            this.status = 'SUCESSO';
            return this;
        }
    }

}
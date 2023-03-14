/**
 * @Author: John Lima
 * @Descrição: Responável pelo envio dos dados de pagamento(Cartão Crédito/Débito em conta) do cliente para a vindi
 * @Data: 20/09/2021
 */
public virtual class EnvioDadosBancarioVindiUseCase {

    protected ClienteVindiCallout clienteVindiCallout;
    protected AssinaturaVindiCallout assinaturaVindiCallout;
    protected PerfilPagamentoVindiCallOut perfilPagamentoCallOut;

    public ParametrosProcesso parametrosProcesso;

    protected AccountRepository accountRepo;
    QuoteRepository quoteRepo;
    OpportunityRepository opportunityRepo;
    ContactRepository contactRepo;

    protected ContratoPaiRepository contratoPaiRepo;
    protected Contrato_Pai__c contratoPai;
    protected Account account;
    Contact contact;
    protected Opportunity opportunity;
    protected SBQQ__Quote__c quote;
    protected Resposta resposta;

    public EnvioDadosBancarioVindiUseCase(ParametrosProcesso parametrosProcesso) {
        this.parametrosProcesso = parametrosProcesso;
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.accountRepo = new  AccountRepository();
        this.quoteRepo = new QuoteRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.contactRepo = new ContactRepository();
        this.clienteVindiCallout = new ClienteVindiCallout();
        this.assinaturaVindiCallout = new AssinaturaVindiCallout();
        this.perfilPagamentoCallOut = new PerfilPagamentoVindiCallOut();
        this.resposta = new Resposta();
    }

    protected virtual void onBefore() {
        obterObjetosDoProcesso();
        this.parametrosProcesso.preencherAlteracoesNa(this.account);
        this.parametrosProcesso.preencherAlteracoesNo(this.contact);
    }

    public virtual Resposta iniciar() {
        return null;
    }

    public void efetuarOperacoesSalesforce(){
        obterObjetosDoProcesso();
        this.parametrosProcesso.preencherAlteracoesNa(this.account);
        this.parametrosProcesso.preencherAlteracoesNo(this.contact);
        this.accountRepo.atualizar(this.account);
        if(this.contact != null) {this.contactRepo.atualizar(this.contact);}
    }

    protected virtual void atualizarObjetosObrigatorios() {
        this.accountRepo.atualizar(this.account);
        if(this.contact != null) {this.contactRepo.atualizar(this.contact);}
        this.clienteVindiCallout.salvarLogs(this.quote);
        this.perfilPagamentoCallOut.salvarLogs(this.quote);
    }

    protected virtual void atualizarInformacoesDePagamento(String formaPagamento, String IdVindiPerfilPagamento) {
        opportunity.Forma_de_Pagamento__c = formaPagamento;
        opportunity.IdVindiPerfilPagamento__c = IdVindiPerfilPagamento;
        alterarFaseOportunidade();
        quote.Forma_de_Pagamento__c = formaPagamento;
        quote.Dados_Pagamento_Enviado_a_Vindi__c = true;
        quoteRepo.atualizar(quote);
     }
    
    private boolean isOportunidadeReativacaoValida(){
        return  account.Limite_Credito_Disponivel__c != null && 
            	account.Validade_da_Analise_de_Credito__c != null &&
            	opportunity.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO &&
            	account.Limite_Credito_Disponivel__c >= quote.SBQQ__NetAmount__c &&
            	System.today() <= account.Validade_da_Analise_de_Credito__c;
    }

    private void alterarFaseOportunidade() {
        try {
            if(isOportunidadeReativacaoValida()){ 
                if(opportunity.Forma_de_Pagamento__c == OpportunityPickListsValues.CARTAO_CREDITO){
                    Log log = new Log();
                    Opportunity oppPayload = new Opportunity(StageName = OpportunityPickListsValues.FECHADOGANHO,
                                                             SBQQ__Contracted__c = true,
                                                             Bypass_Validacao__c = true,
                                                             Forma_de_Pagamento__c = opportunity.Forma_de_Pagamento__c,
                                                             IdVindiPerfilPagamento__c = opportunity.IdVindiPerfilPagamento__c 
                                                            );
                    new OpportunityCallOut(log).atualizar(oppPayload, opportunity.Id);
                    log.salvar();
                }
                else if(opportunity.Forma_de_Pagamento__c == OpportunityPickListsValues.DEBITO_CONTA){                    
                    opportunity.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
                    opportunity.Bypass_Validacao__c = true;
                    opportunityRepo.atualizar(opportunity);
                }
            }
            else{
                    opportunity.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
                    opportunity.Bypass_Validacao__c = true;
                	opportunityRepo.atualizar(opportunity);
            }            
        } catch (Exception ex) {
            new Log().excecao(ex, quote);
        }
    }

    protected virtual ClienteVindiCallOut.CustomerResponse gerenciarClienteVindi() {

        ClienteVindiCallOut.CustomerResponse customerResponse = clienteVindiCallout.consultarPorCpf(account.Numero_do_Documento_1__c);
        ClienteVindiCallOut.Customer customer = customerResponse.obterPrimeiroCliente();
        if(clienteCadastradoNaVindi(customer)) {
            customer.preencherIdClienteVindiNa(this.account);
            customerResponse = clienteVindiCallout.atualizar(updateCustomer(this.account, customer));

            if(customerResponse.customer != null)
                customerResponse.customer.preencherIdsDeTelefoneNa(this.account);
       }else {
            customerResponse = clienteVindiCallout.cadastrar(newCustomer(this.account));
            if(customerResponse.customer != null) {
                customerResponse.customer.preencherIdClienteVindiNa(this.account);
                customerResponse.customer.preencherIdsDeTelefoneNa(this.account);
            }

       }
       return customerResponse;
    }

    public ClienteVindiCallOut.Customer newCustomer(Account account){
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(account);

        if(this.parametrosProcesso.banco == ContratoPaiPickListsValues.BANCO_DO_BRASIL)
            cliente.metadata.operacaoBB = account.Numero_do_Documento_1__c;
        else if(this.parametrosProcesso.banco == ContratoPaiPickListsValues.CAIXA)
            cliente.metadata.operacaoCaixa = this.parametrosProcesso.codigoOperacao;
        
        return cliente;
    }

    public ClienteVindiCallOut.Customer updateCustomer(Account account, ClienteVindiCallOut.Customer customerVindi){
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(account);

        if(this.parametrosProcesso.banco == ContratoPaiPickListsValues.BANCO_DO_BRASIL)
            cliente.metadata.operacaoBB = customerVindi?.metadata?.operacaoBB != null ? customerVindi.metadata.operacaoBB : account.Numero_do_Documento_1__c.leftPad(18, '0');
        else if(this.parametrosProcesso.banco == ContratoPaiPickListsValues.CAIXA) {
            cliente.metadata.operacaoCaixa = this.parametrosProcesso.codigoOperacao;
            cliente.metadata.operacaoCaixaReference = customerVindi?.metadata?.operacaoCaixaReference != null ? customerVindi.metadata.operacaoCaixaReference : account.Numero_do_Documento_1__c.leftPad(25, '0');
        } else if (this.parametrosProcesso.banco == ContratoPaiPickListsValues.BRADESCO) {
            if (customerVindi?.metadata?.operacaoBradesco != null) {
                cliente.metadata.operacaoBradesco = customerVindi.metadata.operacaoBradesco;
                this.parametrosProcesso.incrementaCodigoOptanteBradesco = false;
            } else {
                cliente.metadata.operacaoBradesco = obterCodigoOptanteBradesco().leftPad(7, '0');
                this.parametrosProcesso.incrementaCodigoOptanteBradesco = true;
            }
        }

        return cliente;
    }    

    private String obterCodigoOptanteBradesco() {
        List<Empresa__c> configsEmpresa = [SELECT Id, Valor__c FROM Empresa__c WHERE Name = 'CodigoOptanteBradesco' LIMIT 1];
        if (!configsEmpresa.isEmpty()) {
            Integer novoCodigoOptante = Integer.valueOf(configsEmpresa[0].Valor__c) + 1;
            configsEmpresa[0].Valor__c = String.valueOf(novoCodigoOptante);
            return configsEmpresa[0].Valor__c;
        }

        return null;
    }

    protected virtual void obterObjetosDoProcesso() {
        this.quote = this.quoteRepo.obterPorId(parametrosProcesso.quoteId);
        this.account = this.accountRepo.obterPorId(this.quote.SBQQ__Account__c);
        this.opportunity = this.opportunityRepo.obterPorId(this.quote.SBQQ__Opportunity2__c);
        this.contact = this.contactRepo.obterContatoPrincipalDa(this.account);
        System.debug('Contaco:'+ this.contact);
    }

    private Boolean clienteCadastradoNaVindi(ClienteVindiCallout.Customer cliente) { return cliente != null;}

    protected virtual PerfilPagamentoVindiCallOut.PaymentProfileRequest montarRequisicaoPerfilPagamento(ClienteVindiCallout.Customer clienteVindi) {
        return null;
    }


    public class ParametrosProcesso {
        /*cartão */
        public String paymentProfileToken {get; set;}
        /*cartão */

        /*Débito Conta */
        public String agencia {get; set;}
        public String conta {get; set;}
        public String banco {get; set;}
        public String dataVencimentoDebitoConta {get; set;}
        public String codigoOperacao { get; set; }
        public Boolean incrementaCodigoOptanteBradesco { get; set; }
        /*Débito Conta */

        public String quoteId {get; set;}
        
        public String clienteVindiId {get;set;}
        public String nome {get; set;}
        public String sobreNome {get; set;}
        public String cpf {get; set;}
        public String email {get; set;}
        public String celular {get; set;}
        public String dataNascimento {get; set;}
        public String cep {get; set;}
        public String logradouro {get; set;}
        public String numero {get; set;}
        public String bairro {get; set;}
        public String complemento {get; set;}
        public String cidade {get; set;}
        public String estado {get; set;}
        public String formaPagamento {get; set;}

        public void preencherAlteracoesNa(Account acc) {
            acc.Name = nome + ' ' + sobreNome;
            acc.Numero_do_Documento_1__c = cpf;
            acc.Email__c = email;
            acc.Celular__c = celular;
            acc.Data_de_Nascimento__c = Date.valueOf(dataNascimento);
            acc.BillingPostalCode = cep;
            acc.BillingStreet = logradouro;
            acc.Numero_Local__c = numero;
            acc.Bairro__c = bairro;
            acc.BillingCity = cidade;
            acc.BillingState = estado;
            acc.Complemento__c = complemento;
        }

        public void preencherAlteracoesNo(Contact contact) {
            if(contact == null)
                return;

            contact.FirstName = nome;
            contact.LastName = sobreNome;
            contact.Email = email;
            contact.MobilePhone = celular;
            contact.Birthdate = Date.valueOf(dataNascimento);
            contact.MailingPostalCode = cep;
            contact.MailingStreet = logradouro;
            contact.MailingCity = cidade;
            contact.MailingState = estado;
            contact.Numero__c = numero;
            contact.Bairro__c = bairro;
            contact.Complemento__c = complemento;
        }
    }

    public class Resposta {

        private final String MENSAGEM_VALIDACAO_CLIENTE = System.Label.msgValidacaoDadosPessoais;

        private final String STATUS_VALIDACAO = 'VALIDACAO';
        private final String MENSAGEM_DATA_ALTERACAO_INVALIDA = System.Label.msgBloqueioPeriodoAlteracaoFormaPgto;

        private final String STATUS_SUCESSO = 'SUCESSO';
        private final String MENSAGEM_SUCESSO = System.Label.msgPedidoEmAnaliseDeCredito;

        private final String MENSAGEM_CARTAO_INVALIDO = System.Label.msgCartaoCreditoInvalido;

        public String status = '';
        public String mensagem = '';

        public Resposta sucesso() {
            this.status = STATUS_SUCESSO;
            this.mensagem = MENSAGEM_SUCESSO;
            return this;
        }

        public Resposta cartaoInvalidoNaEntidadeEmissora() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_CARTAO_INVALIDO;
            return this;
        }

        public Resposta falhaAlteracaoPerfilPagamentoForaDaDataPermitida(){
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_DATA_ALTERACAO_INVALIDA;
            return this;
        }

        public Resposta falhaNaChamada(List<Error> errors) {
            status = STATUS_VALIDACAO;
            for(Error er : errors) {
                if(er.parameter == 'payment_company_id')
                    continue;
                mensagem += traduzir(er.parameter) + ':' + er.message + ' | ';
            }
            return this;
        }

        public Resposta falhaValidacaoDadosCliente() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_VALIDACAO_CLIENTE;
            return this;
        }

        private String traduzir(String parameter) {
            if(parameter == 'bank_branch') {
                return 'Agência';
            }else if(parameter == 'payment_company_code') {
                return 'Banco';
            }else if(parameter == 'bank_account') {
                return 'Conta Corrente';
            } else {
                return parameter;
            }
        }
    }
}
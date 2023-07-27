/**
 * @Author: Gabriel Oliveira / John Soares
 * @Descrição: Web Service para criação de Conta, Contato, Oportunidade e Cotação via Site Montreal. 
 * @Data: 08/10/2021
 */

global class AssinaturaMontrealViaSiteUseCase {

    Log log;
    public static final String MENSAGEM_SUCESSO = 'Informações inseridas com sucesso';
    public static final String MENSAGEM_ANALISE_DE_CREDITO = 'Já existe uma oportunidade em análise de crédito para esta conta';

    ContactRepository contactRepo;
    AccountRepository accountRepo;
    OpportunityRepository opportunityRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    ProductRepository produtoRepo;
    Response assinaturaResponse;

    public AssinaturaMontrealViaSiteUseCase() {
        this.contactRepo = new ContactRepository();
        this.accountRepo = new AccountRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.produtoRepo = new ProductRepository();
        this.log = new Log();
        this.assinaturaResponse = new Response();
    }

    public Response iniciar(Request assinaturaRequest) {
        try {
            String cpfRecebido = assinaturaRequest.dadosCliente.cpf;
            Account contaExistente = accountRepo.obterPeloCPF(cpfRecebido);

            if (isProspect(contaExistente)) {
                Contact contatoPrincipalDaContaExistente = contactRepo.obterContatoPrincipalDa(contaExistente);
                List<String> fases = new List<String>{OpportunityPickListsValues.ANALISE_CREDITO, OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, OpportunityPickListsValues.PENDENTE};
                List<Opportunity> oportunidadesExistentes = opportunityRepo.obterPor(contaExistente.Id, fases);

                if (oportunidadesExistentes.size() >= 1) {
                    assinaturaResponse.mensagem = MENSAGEM_ANALISE_DE_CREDITO;
                    assinaturaResponse.idOportunidade = oportunidadesExistentes[0].Id;
                    gravarLog(JSON.serialize(assinaturaRequest), null, JSON.serialize(assinaturaResponse));
                    return assinaturaResponse;
                }

                contaExistente = atualizarConta(assinaturaRequest, contaExistente);
                contatoPrincipalDaContaExistente = atualizarContato(assinaturaRequest, contatoPrincipalDaContaExistente);

                criarObjetos(contaExistente, contatoPrincipalDaContaExistente, assinaturaRequest, assinaturaResponse);
                return assinaturaResponse;
            }

            Account conta = criarConta(assinaturaRequest);
            criarObjetos(conta, null, assinaturaRequest, assinaturaResponse);

        } catch (Exception ex) {
            new Log().excecao(ex);
            assinaturaResponse.sucesso = false;
            assinaturaResponse.mensagem = ex.getMessage();
        }
        return assinaturaResponse;
   }

    private void criarObjetos(Account conta, Contact contato, Request assinaturaRequest, Response assinaturaResponse) {
        if(contato == null) {
            contato = criarContato(assinaturaRequest, conta);
        }

        Opportunity oportunidade = criarOportunidade(assinaturaRequest, conta, contato);

        SBQQ__Quote__c cotacao = criarCotacao(assinaturaRequest, oportunidade);
        SBQQ.TriggerControl.disable();
        inserirLinhasCotacao(assinaturaRequest, cotacao);
        SBQQ.TriggerControl.enable();

        assinaturaResponse.sucesso = true;
        assinaturaResponse.mensagem = MENSAGEM_SUCESSO;
        assinaturaResponse.idConta = conta.Id;
        assinaturaResponse.idOportunidade = oportunidade.Id;
        assinaturaResponse.idContato = contato.Id;
        assinaturaResponse.idCotacao = cotacao.Id;
        gravarLog(JSON.serialize(assinaturaRequest), cotacao.Id, JSON.serialize(assinaturaResponse));
    }

    private Boolean isProspect(Account conta){return conta != null && conta.Type == AccountPickListsValues.PROSPECT;}

    private void gravarLog(String body, Id quote, String bodyResposta) {
        log.add(LogTipo.INTEGRACAO_SITE_MONTREAL, body, quote, bodyResposta);
        log.salvar();
    }

    private Account criarConta(Request assinaturaRequest) {
        Account conta = new Account();
        conta.Name = assinaturaRequest.dadosCliente.nomeCompleto;
        conta.Email__c = assinaturaRequest.dadosCliente.email;
        conta.Numero_do_Documento_1__c = assinaturaRequest.dadosCliente.cpf;
        conta.Celular__c = assinaturaRequest.dadosCliente.celular;
        conta.Data_de_Nascimento__c = assinaturaRequest.dadosCliente.dataNascimento;
        conta.BillingPostalCode = assinaturaRequest.dadosCliente.cep;
        conta.BillingStreet = assinaturaRequest.dadosCliente.endereco;
        conta.BillingCity = assinaturaRequest.dadosCliente.cidade;
        conta.BillingState = assinaturaRequest.dadosCliente.estado;
        conta.BillingPostalCode = assinaturaRequest.dadosCliente.cep;
        conta.BillingCountry = assinaturaRequest.dadosCliente.pais;
        conta.Bairro__c = assinaturaRequest.dadosCliente.bairro;
        conta.Numero_Local__c = assinaturaRequest.dadosCliente.numero;
        conta.Complemento__c = assinaturaRequest.dadosCliente.complemento;
        conta.Codigo_IBGE__c = assinaturaRequest.dadosCliente.Codigo_IBGE_c;
        accountRepo.cadastrar(conta);
        return conta;
    }

    private Account atualizarConta(Request assinaturaRequest, Account conta) {
        conta.Name = assinaturaRequest.dadosCliente.nomeCompleto;
        conta.Email__c = assinaturaRequest.dadosCliente.email;
        conta.Numero_do_Documento_1__c = assinaturaRequest.dadosCliente.cpf;
        conta.Celular__c = assinaturaRequest.dadosCliente.celular;
        conta.Data_de_Nascimento__c = assinaturaRequest.dadosCliente.dataNascimento;
        conta.BillingPostalCode = assinaturaRequest.dadosCliente.cep;
        conta.BillingStreet = assinaturaRequest.dadosCliente.endereco;
        conta.BillingCity = assinaturaRequest.dadosCliente.cidade;
        conta.BillingState = assinaturaRequest.dadosCliente.estado;
        conta.BillingPostalCode = assinaturaRequest.dadosCliente.cep;
        conta.BillingCountry = assinaturaRequest.dadosCliente.pais;
        conta.Bairro__c = assinaturaRequest.dadosCliente.bairro;
        conta.Numero_Local__c = assinaturaRequest.dadosCliente.numero;
        conta.Complemento__c = assinaturaRequest.dadosCliente.complemento;
        conta.Codigo_IBGE__c = assinaturaRequest.dadosCliente.Codigo_IBGE_c;
        accountRepo.atualizar(conta);
        return conta;
    }

    private Contact criarContato(Request assinaturaRequest, Account conta) {
        Contact contato = new Contact();
        contato.AccountId = conta.Id;
        String nomeCompleto = assinaturaRequest.dadosCliente.nomeCompleto;
        contato.FirstName = nomeCompleto.substringBefore(' '); 
        contato.LastName = nomeCompleto.substringAfter(' ');
        contato.Email = assinaturaRequest.dadosCliente.email;
        contato.MobilePhone = assinaturaRequest.dadosCliente.celular;
        contato.Principal__c = true;
        contato.MailingPostalCode = assinaturaRequest.dadosCliente.cep;
        contato.MailingStreet = assinaturaRequest.dadosCliente.endereco;
        contato.MailingCity = assinaturaRequest.dadosCliente.cidade;
        contato.MailingCountry = assinaturaRequest.dadosCliente.pais;
        contato.MailingState = assinaturaRequest.dadosCliente.estado;
        contato.Numero__c = assinaturaRequest.dadosCliente.numero;
        contato.Bairro__c = assinaturaRequest.dadosCliente.bairro;
        contato.Complemento__c = assinaturaRequest.dadosCliente.complemento;
        contato.CPF__c = assinaturaRequest.dadosCliente.cpf;
        // contato.RecordTypeId = ConfiguracaoEmpresaUtils.PRINCIPAL_RT;
        contactRepo.cadastrar(contato);
        return contato;
    }

    private Contact atualizarContato(Request assinaturaRequest, Contact contato) {
        String nomeCompleto = assinaturaRequest.dadosCliente.nomeCompleto;
        contato.FirstName = nomeCompleto.substringBefore(' '); 
        contato.LastName = nomeCompleto.substringAfter(' ');
        contato.Email = assinaturaRequest.dadosCliente.email;
        contato.MobilePhone = assinaturaRequest.dadosCliente.celular;
        contato.Principal__c = true;
        contato.MailingPostalCode = assinaturaRequest.dadosCliente.cep;
        contato.MailingStreet = assinaturaRequest.dadosCliente.endereco;
        contato.MailingCity = assinaturaRequest.dadosCliente.cidade;
        contato.MailingCountry = assinaturaRequest.dadosCliente.pais;
        contato.MailingState = assinaturaRequest.dadosCliente.estado;
        contato.Numero__c = assinaturaRequest.dadosCliente.numero;
        contato.Bairro__c = assinaturaRequest.dadosCliente.bairro;
        contato.Complemento__c = assinaturaRequest.dadosCliente.complemento;
        contato.CPF__c = assinaturaRequest.dadosCliente.cpf;
        contactRepo.atualizar(contato);
        return contato;
    }

    private Opportunity criarOportunidade(Request assinaturaRequest, Account conta, Contact contato) {
        Opportunity oportunidade = new Opportunity();
        oportunidade.Name = assinaturaRequest.dadosCliente.nomeCompleto;
        oportunidade.AccountId = conta.Id;
        oportunidade.ContactId = contato.Id;
        oportunidade.StageName = OpportunityPickListsValues.AGUARDANDO_ACEITE;
        oportunidade.CloseDate = Date.today() + 10;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.SITE;
        oportunidade.CPF__c = assinaturaRequest.dadosCliente.cpf;
        oportunidade.Pricebook2Id = assinaturaRequest.dadosProduto.idPriceBook;
        opportunityRepo.cadastrar(oportunidade);
        return oportunidade;
    }

    private SBQQ__Quote__c criarCotacao(Request assinaturaRequest, Opportunity opp) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        SBQQ__Quote__c cotacaoRetorno = new SBQQ__Quote__c();
        cotacao.SBQQ__Account__c = opp.AccountId;
        cotacao.SBQQ__Opportunity2__c = opp.Id;
        //cotacao.Cliente_deseja_ser_fidelizado__c = assinaturaRequest.dadosProduto.fidelizacaoCliente;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__SubscriptionTerm__c = 12;
        cotacao.SBQQ__PricebookId__c = assinaturaRequest.dadosProduto.idPriceBook;
        //cotacao.Cupom__c = assinaturaRequest.dadosProduto.idCupom;
        //cotacao.SBQQ__Status__c = 'Approved';
        quoteRepo.cadastrar(cotacao);
        return cotacao;
    }

    private void inserirLinhasCotacao(Request assinaturaRequest, SBQQ__Quote__c cotacao) {
        Product2 produtoTaxaAdesao = this.produtoRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO);
        
        QuoteReader quoteReader = new QuoteReader();
        ProductReader productReader = new ProductReader();

        QuoteModel quoteModel = quoteReader.read(cotacao.Id);

        ProductModel productModel = productReader.read(assinaturaRequest.dadosProduto.idProduto, assinaturaRequest.dadosProduto.idPriceBook, 'BRL');
        ProductModel productModelTaxaAdesao = productReader.read(produtoTaxaAdesao.Id, assinaturaRequest.dadosProduto.idPriceBook, 'BRL');
        
        List<ProductModel> productModels = new List<ProductModel>();
        productModels.add(productModel);
        productModels.add(productModelTaxaAdesao);

        ProductAdder productAdder = new ProductAdder();

        QuoteModel cotacaoComProdutos = productAdder.add(quoteModel, productModels, 0);

        cotacaoComProdutos.lineItems[0].record.SBQQ__Quantity__c = assinaturaRequest.dadosProduto.quantidadeDiarias;
        cotacaoComProdutos.lineItems[1].record.SBQQ__Quantity__c = 1;
        cotacaoComProdutos.lineItems[1].record.SBQQ__Discount__c = 100;

        cotacaoComProdutos.record.Cliente_deseja_ser_fidelizado__c = assinaturaRequest.dadosProduto.fidelizacaoCliente;
        cotacaoComProdutos.record.Cupom__c = assinaturaRequest.dadosProduto.idCupom;
        cotacaoComProdutos.record.SBQQ__Status__c = 'Approved';
        
        QuoteCalculator quoteCalculator = new QuoteCalculator();
        quoteCalculator.calculate(cotacaoComProdutos, 'MyCallback');
        // List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();

        // SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
        // linha.SBQQ__Product__c = assinaturaRequest.dadosProduto.idProduto;
        // linha.SBQQ__Quantity__c = assinaturaRequest.dadosProduto.quantidadeDiarias;
        // linha.SBQQ__Quote__c = cotacao.Id;
        // linhas.add(linha);

        // // teste pra ser feito no site cadastrando a taxa de adesao com 100pct de desconto
        // Product2 produtoTaxaAdesao = this.produtoRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO);
        // SBQQ__QuoteLine__c linhaTaxaAdesao = new SBQQ__QuoteLine__c();
        // linhaTaxaAdesao.SBQQ__Product__c = produtoTaxaAdesao.Id;
        // linhaTaxaAdesao.SBQQ__Quantity__c = 1;
        // linhaTaxaAdesao.SBQQ__Quote__c = cotacao.Id;
        // linhaTaxaAdesao.SBQQ__Discount__c = 100;
        // linhas.add(linhaTaxaAdesao);
        
        // this.quoteLineRepo.cadastrar(linhas);
        
        // // aprova cotação depois de inserir a linha 
        // cotacao.SBQQ__Status__c = 'Approved';
        // quoteRepo.atualizar(cotacao);
    }

    global class Request {
        public DadosCliente dadosCliente;
        public DadosProduto dadosProduto;
    }

    global class DadosCliente {
        public String nomeCompleto;
        public String email;
        public String cpf;
        public Date dataNascimento;
        public String celular;
        public String cep;
        public String endereco;
        public String numero;
        public String bairro;
        public String cidade;
        public String estado;
        public String pais;
        public String complemento;
        public String Codigo_IBGE_c;
    }

    global class DadosProduto {
        public String idPriceBook;
        public String idProduto;
        public Integer quantidadeDiarias;
        public Boolean fidelizacaoCliente;
        public String idCupom;
    }

    global class Response {
        public Boolean sucesso;
        public String mensagem;
        public Id idConta;
        public String idContato;
        public String idOportunidade;
        public String idCotacao;
    }
}
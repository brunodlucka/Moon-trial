global class AssinaturaMontrealUseCase {

    Log log;
    public static final String MENSAGEM_SUCESSO = 'Informações inseridas com sucesso';
    public static final String MENSAGEM_ANALISE_DE_CREDITO = 'Já existe uma oportunidade em análise de crédito para esta conta';

    CupomRepository cupomRepo;
    ContactRepository contactRepo;
    AccountRepository accountRepo;
    OpportunityRepository opportunityRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    Response assinaturaResponse;
    PricebookRepository pricebookRepo;
    
    Id standardPricebookId;

    public AssinaturaMontrealUseCase() {
        this.cupomRepo = new CupomRepository();
        this.contactRepo = new ContactRepository();
        this.accountRepo = new AccountRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.log = new Log();
        this.assinaturaResponse = new Response();
        this.pricebookRepo = new PricebookRepository();
        this.standardPricebookId = pricebookRepo.obterPricebookPadrao().Id;
    }

    public Response iniciar(Request assinaturaRequest) {
        RestResponse response = RestContext.response;
        response.addHeader('Content-Type', 'application/json');

        try {
            String cpfRecebido = assinaturaRequest.dadosCliente.cpf;
            if(cpfRecebido == null || cpfRecebido == ''){
                response.statusCode = 400;
                assinaturaResponse.sucesso = false;
                assinaturaResponse.mensagem = 'Erro: Necessário informar um CPF.';
                return assinaturaResponse;
            }
            if (!cupomValidoParaProduto(assinaturaRequest.dadosProduto.idCupom, assinaturaRequest.dadosProduto.idProduto)) {
                response.statusCode = 400;
                assinaturaResponse.sucesso = false;
                assinaturaResponse.mensagem = 'O cupom escolhido é inválido para esse produto! Por favor, escolha outro cupom para prosseguir.';
                return assinaturaResponse;
            }

            Account contaExistente = accountRepo.obterPeloCPF(cpfRecebido);
            Boolean parceiroExterno = (assinaturaRequest.dadosOrigem != null);

            if (prospectOUCliente(contaExistente, parceiroExterno)) {
                Contact contatoPrincipalDaContaExistente = contactRepo.obterContatoPrincipalDa(contaExistente);
                List<String> fases = new List<String>{OpportunityPickListsValues.ANALISE_CREDITO, OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, OpportunityPickListsValues.PENDENTE};
                List<Opportunity> oportunidadesExistentes = opportunityRepo.obterPor(contaExistente.Id, fases);

                if (oportunidadesExistentes.size() >= 1) {
                    assinaturaResponse.mensagem = MENSAGEM_ANALISE_DE_CREDITO;
                    assinaturaResponse.idOportunidade = oportunidadesExistentes[0].Id;
                    gravarLog(assinaturaRequest, null, JSON.serialize(assinaturaResponse));
                    return assinaturaResponse;
                }

                contaExistente = atualizarConta(assinaturaRequest, contaExistente);
                contatoPrincipalDaContaExistente = atualizarContato(assinaturaRequest, contatoPrincipalDaContaExistente);

                criarObjetos(contaExistente, contatoPrincipalDaContaExistente, assinaturaRequest, assinaturaResponse);
                return assinaturaResponse;
            }

            Account conta = criarConta(assinaturaRequest);
            criarObjetos(conta, null, assinaturaRequest, assinaturaResponse);

            assinaturaResponse.sucesso = true;
            assinaturaResponse.mensagem = MENSAGEM_SUCESSO;
        } catch (Exception ex) {

            new Log().excecao(ex);
            response.statusCode = 422;
            assinaturaResponse.sucesso = false;
            if(ex instanceof DmlException){
                assinaturaResponse.mensagem = ex.getDmlMessage(0);
            }else{  
                assinaturaResponse.mensagem = ex.getMessage();
            }
            if(ex.getMessage().contains('DUPLICATES_DETECTED')){
                assinaturaResponse.mensagem = 'Erro: O cliente já está cadastrado na base de dados.';
                response.statusCode = 403;
            }
        }
        return assinaturaResponse;
   }

    private void criarObjetos(Account conta, Contact contato, Request assinaturaRequest, Response assinaturaResponse) {
        if(contato == null) {
            contato = criarContato(assinaturaRequest, conta);
        }

        Opportunity oportunidade = criarOportunidade(assinaturaRequest, conta, contato);
        SBQQ__Quote__c cotacao = criarCotacao(assinaturaRequest, oportunidade);
        inserirLinhasCotacao(assinaturaRequest, cotacao);
        assinaturaResponse.sucesso = true;
        assinaturaResponse.mensagem = MENSAGEM_SUCESSO;
        assinaturaResponse.idConta = conta.Id;
        assinaturaResponse.idOportunidade = oportunidade.Id;
        assinaturaResponse.idContato = contato.Id;
        assinaturaResponse.idCotacao = cotacao.Id;

        try {
            if(assinaturaRequest.idCarrinho != null) {

                CarrinhoDeReservaUseCase carrinhos = new CarrinhoDeReservaUseCase('token', assinaturaRequest.idCarrinho, conta.Id, null);

                carrinhos.criarAtualizarCarrinho();
            }
        } catch (Exception ex) {
            
        }

        gravarLog(assinaturaRequest, cotacao.Id, JSON.serialize(assinaturaResponse));
    }

    private Boolean prospectOUCliente(Account conta, Boolean parceiroExterno){
        return conta != null && (conta.Type == AccountPickListsValues.PROSPECT || conta.Type == AccountPickListsValues.EX_CLIENTE || (conta.Type == AccountPickListsValues.CLIENTE && parceiroExterno));
    }

    private void gravarLog(Request assinaturaRequest, Id quote, String bodyResposta) {
        String body = JSON.serialize(assinaturaRequest);
        String tipo = assinaturaRequest.dadosOrigem != null ? LogTipo.INTEGRACAO_PARCEIRO_EXTERNO : LogTipo.INTEGRACAO_SITE_MONTREAL;
        log.add(tipo, body, quote, bodyResposta);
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
        oportunidade.StageName = OpportunityPickListsValues.COTACAO_CRIADA;
        oportunidade.CloseDate = Date.today() + 10;
        oportunidade.CPF__c = assinaturaRequest.dadosCliente.cpf;
        oportunidade.Pricebook2Id = standardPricebookId;
        oportunidade.Cliente_indicante__c = assinaturaRequest?.indicante?.idConta;
        preencherDadosDeOrigem(oportunidade,assinaturaRequest);
            if (assinaturaRequest.FormaPagamento != null) {
                oportunidade.Forma_de_Pagamento__c = mapFormaPagamentoEnum(assinaturaRequest.FormaPagamento.TipoPagamento);
                if (assinaturaRequest.FormaPagamento.TipoPagamento == 0) {
                    oportunidade.Recorrencia__c = 'Mensal';
                    oportunidade.Parcelamento__c = '1';
                } else if (assinaturaRequest.FormaPagamento.TipoPagamento == 1) {
                    oportunidade.Recorrencia__c = 'Anual - Cartão de crédito';
                    oportunidade.Parcelamento__c = String.valueOf(assinaturaRequest.FormaPagamento.Parcelas);
                } else if (assinaturaRequest.FormaPagamento.TipoPagamento == 5) {
                    oportunidade.Recorrencia__c = 'Anual - PIX';
                    oportunidade.Parcelamento__c = '1';
                } else if (assinaturaRequest.FormaPagamento.TipoPagamento == 3) {
                    oportunidade.Recorrencia__c = 'Anual - BB Realiza';
                    oportunidade.Parcelamento__c = '1';
                } else {
                    oportunidade.Recorrencia__c = 'Mensal';
                    oportunidade.Parcelamento__c = '1';
                }
            }
        opportunityRepo.cadastrar(oportunidade);
        return oportunidade;
    }

    private void preencherDadosDeOrigem(Opportunity oportunidade, Request assinaturaRequest){
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.SITE;
        if(assinaturaRequest.dadosOrigem != null){
            oportunidade.Origem_da_Oportunidade__c = assinaturaRequest.dadosOrigem.codigoOrigem;
            oportunidade.Id_parceiro_externo__c    = assinaturaRequest.dadosOrigem.codigoParceiro;
            oportunidade.Id_vendedor_externo__c    = assinaturaRequest.dadosOrigem.codigoVendedor;
            oportunidade.Subsidiary__c             = assinaturaRequest.dadosOrigem.codigoFilial;
        }
    }

    private SBQQ__Quote__c criarCotacao(Request assinaturaRequest, Opportunity opp) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        cotacao.SBQQ__Account__c = opp.AccountId;
        cotacao.SBQQ__Opportunity2__c = opp.Id;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__SubscriptionTerm__c = 12;
        cotacao.SBQQ__PricebookId__c = standardPricebookId;
        cotacao.Cliente_deseja_ser_fidelizado__c = true;
        cotacao.Cupom__c = assinaturaRequest.dadosProduto.idCupom;
        cotacao.SBQQ__Status__c = 'Approved';
        if (assinaturaRequest.FormaPagamento != null) {

            cotacao.DataProvavelVencimento__c = assinaturaRequest.formaPagamento.provavelVencimento;

            cotacao.Forma_de_Pagamento__c = mapFormaPagamentoEnum(assinaturaRequest.FormaPagamento.TipoPagamento);
            
            if (assinaturaRequest.FormaPagamento.TipoPagamento == 1) {
                cotacao.Recorrencia__c = 'Anual - Cartão de crédito';
                cotacao.Parcelamento__c = String.valueOf(assinaturaRequest.FormaPagamento.Parcelas);
            } else if (assinaturaRequest.FormaPagamento.TipoPagamento == 5) {
                cotacao.Recorrencia__c = 'Anual - PIX';
                cotacao.Parcelamento__c = '1';
            } else if (assinaturaRequest.FormaPagamento.TipoPagamento == 3) {
                cotacao.Recorrencia__c = 'Anual - BB Realiza';
                cotacao.Parcelamento__c = '1';
            } else {
                cotacao.Recorrencia__c = 'Mensal';
                cotacao.Parcelamento__c = '1';
            }
        }
        quoteRepo.cadastrar(cotacao);
        return cotacao;
    }

    private String mapFormaPagamentoEnum(Integer tipoPagamento) {
        switch on tipoPagamento {
            when 0 { return 'Cartão de Crédito'; }
            when 1 { return 'Cartão de Crédito'; }
            when 2 { return 'Débito em Conta'; }
            when 3 { return 'BB Realiza'; }
            when 4 { return 'Boleto'; }
            when 5 { return 'PIX'; }
            when else { return null; }
        }
    }

    private void inserirLinhasCotacao(Request assinaturaRequest, SBQQ__Quote__c cotacao) {
        Cupom__c cupomDesconto = obterCupomDeDescontoAplicado(assinaturaRequest);
        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
        linha.SBQQ__Product__c = assinaturaRequest.dadosProduto.idProduto;
        linha.SBQQ__Quantity__c = assinaturaRequest.dadosProduto.quantidadeDiarias;
        linha.SBQQ__Quote__c = cotacao.Id;
        linha.Desconto_do_cupom__c = cupomDesconto != null ? cupomDesconto.Qntde_desconto__c : null;
        linha.SBQQ__Discount__c = cupomDesconto != null ? cupomDesconto.Qntde_desconto__c : null;
        this.quoteLineRepo.cadastrar(linha);
    }

    private Cupom__c obterCupomDeDescontoAplicado(Request assinaturaRequest) {
        if (assinaturaRequest?.dadosProduto?.idCupom != null) {
            return this.cupomRepo.obterCupomPorId(assinaturaRequest.dadosProduto.idCupom);
        }

        return null;
    }

    private Boolean cupomValidoParaProduto(String idCupom, String idProduto) {
        if (idCupom == null || idProduto == null) {
            return true; 
        }
        Cupom__c cupom = cupomRepo.obterCupomPorId(idCupom);
        if (cupom == null || cupom.ProdutosPermitidos__c == null) {
            return true;
        }
        List<String> produtosPermitidos = new List<String>();
        if (cupom.ProdutosPermitidos__c != null) {
            produtosPermitidos = cupom.ProdutosPermitidos__c.split(',|;');
        }
        String nomeProduto = obterNomeProdutoPorId(idProduto);
        for (String nome : produtosPermitidos) {
            if (nome.trim() == null || nome.trim() == '') continue;
            if (nome.trim().toLowerCase() == nomeProduto.trim().toLowerCase()) {
                return true;
            }
        }
        return false;
    }

    private String obterNomeProdutoPorId(String idProduto) {
        if (idProduto == null) return '';
        try {
            Product2 prod = [SELECT Name FROM Product2 WHERE Id = :idProduto LIMIT 1];
            return prod.Name;
        } catch (Exception e) {
            return '';
        }
    }

    global class Request {
        public AssinaturaRequest assinaturaRequest;

        public DadosCliente dadosCliente { get { return assinaturaRequest.dadosCliente; } }
        public DadosProduto dadosProduto { get { return assinaturaRequest.dadosProduto; } }
        public DadosOrigem dadosOrigem { get { return assinaturaRequest.dadosOrigem; } }
        public String idCarrinho { get { return assinaturaRequest.idCarrinho; } }
        public FormaPagamento formaPagamento { get { return assinaturaRequest.formaPagamento; } }
        public Indicante indicante { get { return assinaturaRequest.indicante; } }
    }

    global class AssinaturaRequest {
        public DadosCliente dadosCliente;
        public DadosProduto dadosProduto;
        public DadosOrigem dadosOrigem;
        public String idCarrinho;
        public FormaPagamento formaPagamento;
        public Indicante indicante;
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
        public String codigo_IBGE_c;
    }

    global class DadosProduto {
        public String idPriceBook;
        public String idProduto;
        public Integer quantidadeDiarias;
        public Boolean fidelizacaoCliente;
        public String idCupom;
    }

    global class DadosOrigem {
        public String codigoParceiro;
        public String codigoVendedor;
        public String codigoOrigem;
        public String codigoFilial;
    }

    global class Response {
        public Boolean sucesso;
        public String mensagem;
        public Id idConta;
        public String idContato;
        public String idOportunidade;
        public String idCotacao;
    }

    global class FormaPagamento {
        public Integer tipoPagamento;
        public Integer parcelas;
        public Date provavelVencimento;
    }

    global class Indicante {
        public String idConta;
    }
}
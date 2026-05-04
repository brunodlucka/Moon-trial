@isTest
public without sharing class TestUtils {

    public static Account criarConta(Boolean persistir) {
        return criarConta(persistir, 'email@test.com');
    }

    public static Account criarConta(Boolean persistir, String email) {
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Data_de_Nascimento__c = Date.valueOf('1990-01-01');
        acc.Tipo_do_Documento__c = 'CPF';
        acc.Numero_do_Documento_1__c = '47275101033';
        acc.Email__c = email;
        acc.Phone = '1154430348';
        acc.Extensao__c = '674643';
        acc.Celular__c = '11990029002';
        acc.BillingStreet = 'Avenida paulista';
        acc.BillingPostalCode = '12345678';
        acc.BillingCity ='São Paulo';
        acc.BillingState = 'SP';
       // acc.BillingCountry = 'BR';
        acc.Bairro__c = 'Centro';
        acc.Numero_Local__c = '666';
        acc.Codigo_IBGE__c = '3505708';
        acc.Type = 'Prospect';
        acc.Id_Vindi__c = '1260087';
        acc.Id_Assinatura_Vindi__c = '566857';
        if(persistir)
        {
            insert acc;
        } 
        return acc;
    }

    public static Resgate__c obterPrimeiraRessarcimentoEncontrado() {
        return  [SELECT Id,
                        Name,
                        Numero_da_reserva__c,
                        Caso__c,
                        Detalhes__c,
                        Diferenca__c,
                        Credito_convertido__c,
                        Valor_do_pacote__c,
                        Fatura__c,
                        IdVindiFatura__c,
                        Status__c,
                 		Administracao_Hotelaria__r.Name,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                 		Valor__c,
                        Check_in__c,
                        Check_out__c,
                        Data_Cancelamento_Gratis__c,
                        CancelamentoComMulta__c,
                 		CriadoNoSAP__c,
                        Conta__c,
                        Conta__r.Name,
                        Conta__r.Email__c,
                        Pontuacao_da_reserva__c,
                        RecordTypeId
                FROM Resgate__c 
                WHERE RecordTypeId =: ResgateTipoDeRegistro.RESSARCIMENTO
                LIMIT 1];
    }

    public static Contact criarContato(Account acc, Boolean persistir) {
        Contact contato = new Contact();
        contato.AccountId = acc.Id;
        contato.LastName = 'Test Contact';
        contato.Email = 'email@test.com';
        contato.MobilePhone = '11990029002';
        contato.Principal__c = true;
        contato.CPF__c = acc.Numero_do_Documento_1__c;
        contato.ContextoTeste__c = true;
        if(persistir)
        {
            insert contato;
        } 
        return contato;
    }

    public static User criarUsuarioPortal(Account conta, Contact contato, Boolean doInsert) 
    {
        Profile perfil = [SELECT Id,name FROM Profile where Name = 'Titular' AND UserType = 'CspLitePortal' limit 1];
        
        User usuarioPortal = new User();
        usuarioPortal.profileId = perfil.id;
        usuarioPortal.username = 'newUser@yahoo.com';
        usuarioPortal.email = 'pb@ff.com';
        usuarioPortal.emailencodingkey = 'UTF-8';
        usuarioPortal.localesidkey = 'en_US';
        usuarioPortal.languagelocalekey = 'en_US';
        usuarioPortal.timezonesidkey = 'America/Los_Angeles';
        usuarioPortal.alias='nuser';
        usuarioPortal.lastname='lastname';
        usuarioPortal.contactId = contato.id;

        if(doInsert)
        {
            insert usuarioPortal;
        }
        return usuarioPortal;
    }

    public static void criarTodosProdutos() {
        List<Product2> produtos = new List<Product2>();
        Product2 produto;
		
        produto = criarProduto(0, 161.37, 'BASICODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(0, 198.63, 'BASICOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(161.38, 271.26, 'COMPLETODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(198.64, 321.66, 'COMPLETOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(271.27, 381.15, 'IDEALDUPLO');
        produtos.add(produto);
        
        produto = criarProduto(312.67, 444.69, 'IDEALTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(381.16, 558.49, 'EXCLUSIVODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(447.70, 618.30, 'EXCLUSIVOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(558.49, 758.49, 'REQUINTEDUPLO');
        produtos.add(produto);
        
        produto = criarProduto(618.31, 818.31, 'REQUINTETRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(758.5, 958.5, 'PLUSDUPLO');
        produtos.add(produto);
                
        produto = criarProduto(818.32, 1018.32, 'PLUSTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(958.51, 1395, 'BLACKDUPLO');
        produtos.add(produto);
        
		produto = criarProduto(1018.33, 1460.09, 'BLACKTRIPLO');
        produtos.add(produto);
        
        insert produtos;
    }
    
    public static Product2 criarProduto(Decimal valorMinimo, Decimal valorMaximo, String codProduto) {
        return new Product2(
        		Valor_Minimo__c = valorMinimo,
        		Valor_Maximo__c = valorMaximo,
        		ProductCode = codProduto,
        		Name = codProduto,
        		isActive = true);
    }

    public static Opportunity criarOportunidade(Account acc, Contact contato, String formaDePagamento, Boolean persistir) {
        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.ContactId = contato.Id;
        opp.Name = 'Test Opp';
        opp.Produto_de_Interesse__c = 'Plano Básico';
        opp.CloseDate = Date.today().addMonths(12);
        opp.StageName = 'Oportunidade Nova';
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        opp.Bypass_Validacao__c = true;
        opp.Forma_de_Pagamento__c = formaDePagamento;
        opp.Recorrencia__c = OpportunityPickListsValues.MENSAL;
        opp.Parcelamento__c = '1';
        if(persistir)
        {
            insert opp;
        } 
        return opp;
    }
    
    public static Opportunity criarOportunidade(Account acc, String formaDePagamento, Boolean persistir) {
        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.Name = 'Test Opp';
        opp.Produto_de_Interesse__c = 'Plano Básico';
        opp.CloseDate = Date.today().addMonths(12);
        opp.StageName = 'Oportunidade Nova';
        opp.Bypass_Validacao__c = true;
        opp.Forma_de_Pagamento__c = formaDePagamento;
        if(persistir)
        {
            insert opp;
        } 
        return opp;
    }

    public static Opportunity criarOportunidadeEmAnaliseDeCredito(Id accountId, Contact contato, Boolean persistir) {
        Opportunity opp = new Opportunity();
        opp.AccountId = accountId;
        opp.ContactId = contato.Id;
        opp.Name = 'Test Opp';
        opp.Produto_de_Interesse__c = 'Plano Básico';
        opp.CloseDate = Date.today().addMonths(12);
        opp.StageName = 'Análise de Crédito';
        opp.Bypass_Validacao__c = true;
        if(persistir)
        {
            insert opp;
        } 
        return opp;
    }

    public static SBQQ__Quote__c criarCotacao(Opportunity opp, String formaDePagamento, Boolean persistir) {
        String recorrencia = '';

        if (formaDePagamento == 'Débito em Conta' || formaDePagamento == 'Boleto') {
            recorrencia = OpportunityPickListsValues.MENSAL;
        } else if (formaDePagamento == 'Cartão de Crédito') {
            recorrencia = OpportunityPickListsValues.ANUAL_CARTAO_CREDITO;
        } else if (formaDePagamento == 'PIX') {
            recorrencia = OpportunityPickListsValues.ANUAL_PIX;
        } else if (formaDePagamento == 'BB Realiza') {
            recorrencia = OpportunityPickListsValues.ANUAL_BB_REALIZA;
        }

        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Opportunity2__c = opp.Id;
        quote.SBQQ__Account__c = opp.AccountId;
        quote.SBQQ__Primary__c = true;//
        quote.SBQQ__SubscriptionTerm__c = 12;
        quote.Forma_de_Pagamento__c = formaDePagamento;
        quote.Recorrencia__c = recorrencia;
        quote.Parcelamento__c = '1';
        if(persistir)
        {
            insert quote;
        } 
        return quote;
    }

    public static SBQQ__Quote__c criarCotacao(Opportunity opp, String formaDePagamento, String tipo, Boolean persistir) {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Opportunity2__c = opp.Id;
        quote.SBQQ__Account__c = opp.Account.Id;
        quote.SBQQ__Primary__c = true;//
        quote.SBQQ__SubscriptionTerm__c = 12;
        quote.Forma_de_Pagamento__c = formaDePagamento;
        quote.SBQQ__Type__c = tipo;
        if(persistir)
        {
            insert quote;
        } 
        return quote;
    }

    public static SBQQ__Quote__c criarCotacaoSemOpp(Account conta, String formaDePagamento, Boolean persistir) {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Account__c = conta.Id;
        quote.SBQQ__Primary__c = true;//
        quote.SBQQ__SubscriptionTerm__c = 12;
        quote.Forma_de_Pagamento__c = formaDePagamento;
        if(persistir)
        {
            insert quote;
        } 
        return quote;
    }
    
    public static SBQQ__Quote__c criarCotacaoComPricebookId(Opportunity opp, String idPriceBook, Boolean persistir) {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Opportunity2__c = opp.Id;
        quote.SBQQ__Account__c = opp.Account.Id;
        quote.SBQQ__Primary__c = true;//
        quote.SBQQ__SubscriptionTerm__c = 12;
        quote.SBQQ__PricebookId__c = idPriceBook;
        if(persistir)
        {
            insert quote;
        } 
        return quote;
    }

    public static Contrato_Pai__c criarContratoPai(Account conta, Boolean persistir) {
        Contrato_Pai__c contratoPai = new Contrato_Pai__c();
        contratoPai.Conta__c = conta.Id;
        contratoPai.Forma_Pagamento__c = 'Cartão de Crédito';
        contratoPai.Status__c = 'Ativo';
        contratoPai.Data_Inicio__c = Date.today();
        contratoPai.Carencia__c = '1 Parcela';
        contratoPai.Em_Carencia_Contratual__c = false;
        if(persistir)
        {
            insert contratoPai;
        } 
        return contratoPai;
    }

    public static Contract criarContratoFilho(Boolean persistir, Account conta, Contrato_Pai__c contratoPai, Id pricebookId) {
        Contract contratoFilho = new Contract();
        contratoFilho.AccountId = conta.Id;
        contratoFilho.Contrato_Pai__c = contratoPai.Id;
        contratoFilho.Pricebook2Id = pricebookId;
        contratoFilho.StartDate = System.today();
        contratoFilho.ContractTerm = 12;
        contratoFilho.ID_Assinatura_SAP__c = '621079';
		contratoFilho.SBQQ__RenewalForecast__c = false;	
        if(persistir)
        {
            insert contratoFilho;
        } 
        return contratoFilho;
    }
    
    public static Contract criarContratoFilho(Boolean persistir, Account conta, Contrato_Pai__c contratoPai, Id pricebookId, String idQuote, String idOpportunity) {
        Contract contratoFilho = new Contract();
        contratoFilho.AccountId = conta.Id;
        contratoFilho.Contrato_Pai__c = contratoPai.Id;
        contratoFilho.Pricebook2Id = pricebookId;
        contratoFilho.StartDate = System.today();
        contratoFilho.ContractTerm = 12;
        contratoFilho.SBQQ__Opportunity__c = idOpportunity;
        contratoFilho.SBQQ__Quote__c = idQuote;
        if(persistir)
        {
            insert contratoFilho;
        } 
        return contratoFilho;
    }

    public static Contract criarContratoFilho(Boolean persistir, Account conta, Contrato_Pai__c contratoPai, Id pricebookId, String idQuote) {
        Contract contratoFilho = new Contract();
        contratoFilho.AccountId = conta.Id;
        contratoFilho.Contrato_Pai__c = contratoPai.Id;
        contratoFilho.Pricebook2Id = pricebookId;
        contratoFilho.StartDate = System.today();
        contratoFilho.ContractTerm = 12;
        contratoFilho.SBQQ__Quote__c = idQuote;
        if(persistir)
        {
            insert contratoFilho;
        } 
        return contratoFilho;
    }

    public static SBQQ__Subscription__c criarAssinatura(Boolean persistir, Account conta, Product2 produto, Contract contrato) {
        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = contrato.Id;
        assinatura.SBQQ__Product__c = produto.Id;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        if(persistir)
        {
            insert assinatura;
        } 
        return assinatura;
    }

    public static SBQQ__Subscription__c criarAssinatura(Boolean persistir, Account conta, Product2 produto, Contract contrato, SBQQ__QuoteLine__c linhaCotacao) {
        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = contrato.Id;
        assinatura.SBQQ__QuoteLine__c = linhaCotacao.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = linhaCotacao.Id;
        assinatura.SBQQ__Product__c = produto.Id;
        assinatura.SBQQ__Quantity__c = linhaCotacao.SBQQ__Quantity__c;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = linhaCotacao.SBQQ__ListPrice__c;
        assinatura.SBQQ__NetPrice__c = linhaCotacao.SBQQ__NetPrice__c;
        if(persistir)
        {
            insert assinatura;
        } 
        return assinatura;
    }

    public static Asset criarAtivo(Boolean persistir, Account conta, Product2 produto, SBQQ__Subscription__c assinatura) {
        Asset ativo = new Asset();
        ativo.AccountId = conta.Id;
        ativo.Name = 'Diária ' + produto.Name;
        ativo.Product2Id = produto.Id;
        ativo.Status = 'Disponível';
        ativo.Price = assinatura.SBQQ__NetPrice__c;
        ativo.SBQQ__CurrentSubscription__c = assinatura.Id;
        ativo.Data_Validade_Fim__c = Date.today().addDays(1);
        ativo.SBQQ__SubscriptionEndDate__c = assinatura.SBQQ__EndDate__c;
        if(persistir)
        {
            insert ativo;
        }
        return ativo;
    }

    public static List<Asset> criarListaDeAtivos(Boolean doInsert, Integer tamanhoLista, Account conta, Product2 produto, SBQQ__Subscription__c assinatura) {
        
        List<Asset> lstAsset = new List<Asset>();
        for(Integer i=0; i<tamanhoLista; i++)
        {
            lstAsset.add(criarAtivo(false, conta, produto, assinatura));
        }
       
        if(doInsert)
        {
            insert lstAsset;
        }
        return lstAsset;
    }    

    public static Entitlement criarDireito(Boolean persistir, Account conta) {
        Entitlement direito = new Entitlement();
        direito.Name = 'SLA 10 dias';
        direito.AccountId = conta.Id;
        if(persistir)
        {
            insert direito;
        }
        return direito;
    }

    public static Administracao_de_Assuntos__c criarAssunto(String nome, String IdExterno,String segmentacao,Boolean persistir){
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = nome;
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = IdExterno;
        assunto.Segmentacao_URA__c = segmentacao;

        if(persistir){
            insert assunto;
        }
        return assunto;
    }
    
    public static Administracao_de_Assuntos__c criarAssunto(Boolean persistir, Entitlement direito) {
        return criarAssunto(persistir, direito, CasePickListsValues.ASSUNTO_COBRANCA_MANUAL, null);
    }

    public static Administracao_de_Assuntos__c criarAssunto(Boolean persistir, Entitlement direito, String assunto, String nivelAtendimento) {
        Administracao_de_Assuntos__c admAssunto = new Administracao_de_Assuntos__c();
        admAssunto.Ativo__c = true;
        admAssunto.Fila__c = 'Cobrança';
        admAssunto.Name = assunto;
        admAssunto.Segmentacao_URA__c = 'Ouvidoria';
        admAssunto.Tipo_do_Webhook__c = 'charge_rejected';
        admAssunto.Status_inicial__c = 'Novo';
        admAssunto.Direito__c = direito.Id;
        
        if ( nivelAtendimento != null ){
            admAssunto.Nivel_de_atendimento__c = nivelAtendimento;
        }

        if(persistir)
        {
            insert admAssunto;
        }
        return admAssunto;
    }

    public static Administracao_de_Assuntos__c criarAssuntoRetaguarda(Boolean persistir, Entitlement direito) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Fila__c = 'Retaguarda';
        assunto.Name = 'Procon';
        assunto.Segmentacao_URA__c = 'SAC';
        assunto.Status_inicial__c = 'Novo';
        assunto.Direito__c = direito.Id;
        if(persistir)
        {
            insert assunto;
        }
        return assunto;
    }
    public static Administracao_de_Assuntos__c criarAssuntoAdicaoDeDiarias(Boolean persistir) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = 'Adição de diárias';
        assunto.Segmentacao_URA__c = 'Agência;Central de Reservas;Ouvidoria;SAC;Vendas';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0002';
        if(persistir)
        {
            insert assunto;
        }
        return assunto;
    }
    
    public static Administracao_de_Assuntos__c criarAssuntoCancelamentoDeReservaInadimplente(Boolean persistir) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Fila__c = 'Cobrança';
        assunto.Name = 'Cancelamento de Reserva - Cliente Inadimplente';
        assunto.Segmentacao_URA__c = 'Cobrança';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0102';
        if(persistir)
        {
            insert assunto;
        }
        return assunto;
    }

    public static Protocolo__c criarProtocolo(Boolean persistir, Account conta) {
        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        protocolo.Origem__c = 'Telefonia';
        protocolo.Segmentacao_URA__c = 'Central de atendimento';
        if(persistir)
        {
            insert protocolo;
        }
        return protocolo;
    }

    public static Case criarCaso(Boolean persistir, Account conta, Contact contato, Administracao_de_Assuntos__c assunto) {
        Case c = new Case();
        c.Status = CasePickListsValues.NOVO;
        c.Origin = CasePickListsValues.AUTOMATICO;
        c.Tipo_de_atendimento__c = CasePickListsValues.ATIVO;
        //c.Categoria__c = CasePickListsValues.AUTOMATICO;
        c.Assunto__c = assunto.Id;
        c.AccountId = conta.Id;
        c.ContactId = contato.Id;
        c.Description = 'Teste';
        c.EntitlementId = assunto.Direito__c;
        //c.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Padrão').getRecordTypeId();
        Protocolo__c p = new Protocolo__c();
        p.Conta__c = conta.Id;
        insert p;
        c.Protocolo__c = p.Id;
        if(persistir){
            insert c;
        }
        return c;
    }

    public static Case criarCaso(Boolean persistir, Account conta, Contact contato, Administracao_de_Assuntos__c assunto, SBQQ__Subscription__c assinatura) {
        Case caso = new Case();
        caso.Status = CasePickListsValues.NOVO;
        caso.Origin = CasePickListsValues.AUTOMATICO;
        caso.Tipo_de_atendimento__c = CasePickListsValues.ATIVO;
        caso.Categoria__c = CasePickListsValues.AUTOMATICO;
        caso.Assunto__c = assunto.Id;
        caso.AccountId = conta.Id;
        caso.Assinatura__c = assinatura.Id;
        caso.ContactId = contato.Id;
        caso.Description = 'Teste';
        caso.EntitlementId = assunto.Direito__c;
        Protocolo__c p = new Protocolo__c();
        p.Conta__c = conta.Id;
        insert p;
        caso.Protocolo__c = p.Id;
        if(persistir)
        {
            insert caso;
        }
        return caso;
    }

    public static Resgate__c criarResgate(Boolean persistir, Account conta, Case caso) {
        Resgate__c resgate = new Resgate__c();
        resgate.Caso__c = caso.Id;
        resgate.Conta__c = conta.Id;
        resgate.Status__c = 'Novo';
        resgate.RecordTypeId = ResgateTipoDeRegistro.CONVERSAO;
        resgate.Legado__c = false;
        resgate.CriadoNoSAP__c = false;
        if(persistir)
        {
            insert resgate;
        }
        return resgate;
    }

    public static Item_de_resgate__c criarItemDeResgate(Boolean persistir, Resgate__c resgate) {
        Item_de_resgate__c item = new Item_de_resgate__c();
        item.Resgate__c = resgate.Id;
        item.Valor__c = 8000;
        item.Item__c = 'Hospedagem';
        item.CNPJ__c= '25631341000196';
        item.Check_in__c = Date.today().addDays(30);
        item.Check_out__c = Date.today().addDays(35);
        if(persistir)
        {
            insert item;
        }
        return item;
    }

    public static Item_de_resgate__c criarQuartoDaReserva(Boolean persistir, Resgate__c resgate) {
        Item_de_resgate__c item = new Item_de_resgate__c();
        item.Resgate__c = resgate.Id;
        item.Nome_do_quarto__c = 'Quarto qualquer';
        item.Descricao_do_quarto__c = 'Descrição do quarto qualquer';
        item.Politica_de_cancelamento__c = 'Cancelamento grátis até 7 dias';
        item.Regime_de_alimentacao__c = 'Café da manhã incluso';
        item.RecordTypeId = ItemDeResgateTipoDeRegistro.HOTEL_RESERVA_CLUBE_MONTREAL;
        if(persistir)
        {
            insert item;
        }
        return item;
    }

    public static Hospede__c criarHospedeDaReserva(Boolean persistir, Resgate__c resgate, Item_de_resgate__c item, String nome, String tipo, Double idade) {
        Hospede__c hospede = new Hospede__c();
        hospede.Resgate__c = resgate.Id;
        hospede.Item_de_resgate__c = item.Id;
        hospede.Name = nome;
        hospede.Tipo__c = tipo;
        hospede.Idade__c = idade;
        if(persistir)
        {
            insert hospede;
        }
        return hospede;
    }

    public static Product2 criarProdutoComplemento(){
        return new Product2(
            Name = 'Complemento Reserva',
            ProductCode = 'COMPLEMENTO_RESERVA',
            IsActive = true,
            IdVindi__c = '161220',
            IdSap__c = '000524',
            Control_Account__c = 112010007
        );
    }
    
    public static Product2 criarProdutoBasicoDuplo(){
        return new Product2(
            Name = 'Básico Duplo',
            ProductCode = 'BASICODUPLO',
            Family = 'Duplo',
            SBQQ__DefaultQuantity__c = 7,
            SBQQ__NonDiscountable__c = true,
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__SubscriptionType__c = 'Renewable',
            IsActive = true,
            IdVindi__c = '159907',
            IdSap__c = '000398',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default',
            Categoria_SAP__c = '17',
            Control_Account__c = 112010008
        );
    }

    public static Product2 criarProdutoCompletoDuplo(){
        return new Product2(
            Name = 'Completo Duplo',
            ProductCode = 'COMPLETODUPLO',
            Family = 'Duplo',
            SBQQ__DefaultQuantity__c = 7,
            SBQQ__NonDiscountable__c = true,
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__SubscriptionType__c = 'Renewable',
            IsActive = true,
            IdVindi__c = '160011',
            IdSap__c = '000399',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default',
            Categoria_SAP__c = '9',
            Control_Account__c = 112010009
        );
    }

    public static Product2 criarProdutoBlackDuplo(){
        return new Product2(
            Name = 'Black',
            ProductCode = 'BLACKDUPLO',
            Family = 'Duplo',
            SBQQ__DefaultQuantity__c = 7,
            SBQQ__NonDiscountable__c = true,
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__SubscriptionType__c = 'Renewable',
            IsActive = true,
            IdVindi__c = '172758',
            IdSap__c = '0000002',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default',
            Categoria_SAP__c = '0004',
            Control_Account__c = 41000001
        );
    }

    public static Product2 criarProdutoMulta(){
        return new Product2(
            Name = 'Multa',
            ProductCode = 'MULTA',
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__NonDiscountable__c = true,
            SBQQ__SubscriptionType__c = 'One-time',
            IsActive = true,
            IdVindi__c = '177831',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            Control_Account__c = 321030001,
            SBQQ__AssetAmendmentBehavior__c = 'Default'
        );
    }

    public static Product2 criarProdutoTaxaDeAdesao(){
        return new Product2(
            Name = 'Taxa de Adesão',
            ProductCode = ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO,
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__Component__c = true,
            SBQQ__NonDiscountable__c = false,
            IsActive = true,

            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default'
        );
    }
    
    public static Product2 criarProdutoTaxaAdministrativo(){
        return new Product2(
            Name = 'Taxas Administrativo',
            ProductCode = ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO,
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__Component__c = true,
            SBQQ__NonDiscountable__c = false,
            IsActive = true,
            IdSAP__c = '000018',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default'
        );
    } 
    
    public static Product2 criarProdutoTaxaDeProrrogacao(){
        return new Product2(
            Name = 'Taxa de Prorrogação',
            ProductCode = ConfiguracaoEmpresaUtils.PRODUTO_TAXA_PRORROGACAO,
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__Component__c = true,
            SBQQ__NonDiscountable__c = false,
            IsActive = true,
            idVindi__c = '179450',

            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default'
        );
    }

    public static Product2 criarProdutoTaxaDeConversao(){
        return new Product2(
            Name = 'Taxa de Conversão',
            ProductCode = ConfiguracaoEmpresaUtils.PRODUTO_TAXA_CONVERSAO,
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__Component__c = true,
            SBQQ__NonDiscountable__c = false,
            IsActive = true,

            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__AssetAmendmentBehavior__c = 'Default'
        );
    }

    public static Pricebook2 criarPriceBookVazio () {
        return new PriceBook2(
            Name = 'Pricebook vazio',
            IsActive = true);
    }

    public static PricebookEntry criarPricebookEntry(Id catalogoId, Product2 produto, Decimal preco){
        return new PricebookEntry(
            IsActive = true,
            Pricebook2Id = catalogoId,
            Product2Id = produto.Id,
            UnitPrice = preco
        );
    }

    public static SBQQ__QuoteLine__c criarLinhaDeCotacao(SBQQ__Quote__c cotacao, Product2 produto, PricebookEntry entradaTabelaPreco, Integer diarias) {
        return new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = cotacao.Id,
            SBQQ__Product__c = produto.Id,
            SBQQ__PricebookEntryId__c = entradaTabelaPreco.Id,
            SBQQ__Quantity__c  = diarias,
            SBQQ__ListPrice__c = entradaTabelaPreco.UnitPrice,
            SBQQ__NetPrice__c = entradaTabelaPreco.UnitPrice
        );
    }

    public static Carta_de_Credito__c criarCartaDeCredito(Case caso, Decimal valorInicial) {
        return new Carta_de_Credito__c (
            Caso__c = caso.Id,
            Conta__c = caso.AccountId,
            Data_de_emissao__c = Date.today(),
            Valor_inicial__c = valorInicial
        );
    }

    public static Carta_de_Credito__c oterPrimeiraCartaDeCreditoEncontrada() {
        return [SELECT ID, 
                Caso__c,
                Origem__c,
                Data_de_emissao__c,
                Valor_disponivel__c,
                Status__c,
                Conta__c,
                Valor_inicial__c
                FROM Carta_de_Credito__c
                LIMIT 1];
    }
    
    public static Survey__c criarSurveyTelefoniaEChat(Boolean persistir){
        Survey__c survey = new Survey__c();
        survey.IdExterno__c = 'SF-0001';
        survey.Name = 'Avaliação de Atendimento Telefonia/Chat';

        if(persistir)
            insert survey;
        return survey;
    }

    public static Survey__c obterPrimeiraSurveyTelefoniaEChatEncontrada(){
        return [SELECT Id,
                    Name,
                    IdExterno__c
                    FROM Survey__c
                    LIMIT 1];
    }

    public static SurveyTaker__c obterPrimeiraSurveyTakerEncontrada(){
        return [SELECT Id, 
                    Survey__c, 
                    Protocolo__c, 
                    Contact__c, 
                    User__c, 
                    Completed__c 
                    FROM SurveyTaker__c LIMIT 1];
    }

    public static Survey_Question__c criarSurveyQuestion(Boolean persistir, String surveyId, String nome, String idExterno, Double orderNumber){
        Survey_Question__c question = new Survey_Question__c();
        question.Survey__c = surveyId;
        question.Name = nome;
        question.Required__c = true;
        question.Question__c = nome;
        question.IdExterno__c = idExterno;
        question.OrderNumber__c = orderNumber;

        if(persistir)
            insert question;
        return question;
    }

    public static Resgate_de_Credito__c criarResgateDeCredito(Resgate__c resgate, Carta_de_Credito__c carta, Account conta, Decimal valor, Boolean persistir) {
        Resgate_de_Credito__c resgateCredito = new Resgate_de_Credito__c(
            Resgate__c = resgate.Id,
            Carta_de_Credito__c = carta.Id,
            Conta__c = conta.Id,
            Valor_Resgatado__c = valor
        );
        if(persistir)
            insert resgateCredito;
        
        return resgateCredito;
    }

    public static Resgate_de_Credito__c criarResgateDeCredito(Resgate__c resgate, Account conta, Decimal valor, Boolean persistir) {
        Resgate_de_Credito__c resgateCredito = new Resgate_de_Credito__c(
            Resgate__c = resgate.Id,
            Conta__c = conta.Id,
            Valor_Resgatado__c = valor
        );
        if(persistir)
        {
            insert resgateCredito;
        }
        
        return resgateCredito;
    }

    public static Resgate_de_Credito__c oterPrimeiroResgateDeCreditoEncontrado() {
        return [SELECT ID, 
                Resgate__c,
                Carta_de_Credito__c,
                Conta__c,
                Valor_Resgatado__c
                FROM Resgate_de_Credito__c
                LIMIT 1];
    }
	
    public static Resgate__c criarResgate(Carta_de_Credito__c cartaCredito) {
        Resgate__c resgate = new Resgate__c();
        resgate.Conta__c = (String)cartaCredito.Conta__c;
        resgate.Caso__c = (String)cartaCredito.Caso__c;
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        resgate.recordTypeId = ResgateTipoDeRegistro.DESCONTO_MENSALIDADE;

        return resgate;
    }

    public static Resgate__c criarReserva(Boolean persistir, Account conta, Case caso, Administracao_Hotelaria__c hotel) {
        Resgate__c reserva = new Resgate__c();
        reserva.Conta__c = conta.Id;
        reserva.Caso__c = caso.Id;
        reserva.Administracao_Hotelaria__c = hotel.Id;
        reserva.Check_in__c = Datetime.newInstance(2022, 08, 20, 14, 0, 0);
        reserva.Check_out__c = Datetime.newInstance(2022, 08, 23, 12, 0, 0);
        reserva.Data_Cancelamento_Gratis__c = Date.newInstance(2022, 08, 19);
        reserva.Numero_da_reserva__c = 'RES051103-1059';
        reserva.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        if(persistir)
            insert reserva;

        return reserva;
    }

    public static SBQQ__Subscription__History criarHistoricoDeAssinatura(Boolean persistir, SBQQ__Subscription__c assinatura) {
        SBQQ__Subscription__History historicoAssinatura = new SBQQ__Subscription__History(
            ParentId = assinatura.Id,
            Field = 'Identificador_Multa__c'
        );
        if(persistir)
        {
            insert historicoAssinatura;
        }

        return historicoAssinatura;
    }

    public static Attachment criarAnexo(Boolean persistir, String parentId, String contentType) {
        Attachment anexo = new Attachment();
        anexo.Name = 'Teste Anexo';
        anexo.Body = Blob.valueOf('Fake');
        anexo.ParentId = parentId;
        anexo.ContentType = contentType;
        if(persistir)
        {
            insert anexo;
        }

        return anexo;
    }

    public static Administracao_Hotelaria__c criarAdministracaoDeHotelaria(Boolean persistir) {
        Administracao_Hotelaria__c admHotelaria = new Administracao_Hotelaria__c();
        admHotelaria.Ativo__c = true;
        admHotelaria.Cidade_Omnibees__c = 'Sao Paulo';
        admHotelaria.Pais_Omnibees__c = 'Brasil';
        admHotelaria.Estado_Omnibees__c = 'Sao Paulo';
        admHotelaria.Id_da_cidade_Omnibees__c = '123456';
        admHotelaria.Id_do_estado_Omnibees__c = '78910';
        admHotelaria.Id_do_pais_Omnibees__c = '40';
        if(persistir)
        {
            insert admHotelaria;
        }

        return admHotelaria;
    }

    public static Administracao_Hotelaria__c criarHotel(Boolean persistir, Administracao_Hotelaria__c localizacao) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();
        hotel.Localizacao__c = localizacao.Id;
        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;
        hotel.Ativo__c = true;
        hotel.Nome_padrao__c = 'Hotel Cert 1054';
        hotel.Hotel_Omnibees__c = 'Hotel Cert 1054';
        hotel.Endereco_do_hotel_Omnibees__c = 'Rua 1';
        hotel.Descricao_do_hotel_Omnibees__c = 'Descrição qualquer';
        hotel.Id_do_hotel_Omnibees__c = '1054';
        if(persistir)
        {
            insert hotel;
        }

        return hotel;
    }

    public static Sinonimo__c criarSinonimo(Boolean persistir, Id admHotelariaId) {
        Sinonimo__c sinonimo = new Sinonimo__c();
        sinonimo.Name = 'Sao Paulo';
        sinonimo.Administracao_Hotelaria__c = admHotelariaId;
        sinonimo.Sinonimo_principal__c = true;
        if(persistir)
        {
            insert sinonimo;
        } 

        return sinonimo;
    }

    public static SBQQ__QuoteLine__c obterPrimeiraQuoteLineEncontrada() {
        return [SELECT ID,
                SBQQ__Quote__c,
                SBQQ__Product__c,
                SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                SBQQ__PricebookEntryId__c,
                IdVindiItemAssinatura__c,
                SBQQ__Quantity__c,
                SBQQ__DefaultSubscriptionTerm__c,
                SBQQ__Product__r.IdVindi__c,
                SBQQ__Product__r.IdSAP__c,
                SBQQ__TotalDiscountAmount__c,
                SBQQ__ListPrice__c,
                IdVindiItemAssinaturaDesconto__c,
                SBQQ__Product__r.Categoria_SAP__c,
                DocEntry__c,
                DocNum__c,
                TransNum__c,
                SBQQ__Product__r.Control_Account__c,
                SBQQ__NetPrice__c,
                CiclosDePagamento__c,
                Ciclos_totais_Legado__c,
                Ciclos_passado_Legado__c,
                Ciclos_criados_Vindi__c
                FROM SBQQ__QuoteLine__c 
                LIMIT 1];
    }

 	public static List<SBQQ__QuoteLine__c> obterQuoteLinesEncontradas() {
        return [SELECT ID,
                SBQQ__Quote__c,
                SBQQ__Product__c,
                SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                SBQQ__PricebookEntryId__c,
                IdVindiItemAssinatura__c,
                SBQQ__Quantity__c,
                SBQQ__DefaultSubscriptionTerm__c,
                SBQQ__Product__r.IdVindi__c,
				SBQQ__Product__r.IdSAP__c,
                SBQQ__Product__r.Categoria_SAP__c,
                SBQQ__Product__r.Control_Account__c,
                SBQQ__TotalDiscountAmount__c,
                SBQQ__ListPrice__c,
                SBQQ__NetTotal__c,
                DocEntry__c,
                DocNum__c,
                DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                TransNum_Parcela_Unica_Diaria_Utilizada__c,
                TransNum__c,
                SBQQ__NetPrice__c,
                SBQQ__ListTotal__c,
                SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                SBQQ__Quote__r.SBQQ__Type__c,
                CiclosDePagamento__c,
                SBQQ__Quote__r.Recorrencia__c,
                Valor_Mensal__c,
                SBQQ__Product__r.Name,
                SBQQ__Quote__r.SBQQ__TotalCustomerDiscountAmount__c
                FROM SBQQ__QuoteLine__c 
                ];
    }
    
    public static Contract obterPrimeiroContratoEncontrado() {
       return [SELECT Id,
                 AccountId,
                 Contrato_Pai__c,
                 Contrato_Pai__r.Name,
                 ID_Assinatura_SAP__c,
                 ContractNumber,
                 SBQQ__Quote__c,
				 SBQQ__Opportunity__c,
                 StartDate,
               	 Data_do_ultimo_vencimento__c,
               	 Meses_de_congelamento__c,
               	 Data_inicio_congelamento__c,
               	 ContractTerm,
               	 EndDate,
                 Data_do_primeiro_vencimento__c,
                 TipoDeContrato__c
                 FROM Contract
                 LIMIT 1];
    }

    public static Resgate__c obterPrimeiroResgateEncontrado(){
        return [SELECT Id,
                    Name,
                    Caso__c,
                    Conta__c,
                    Detalhes__c,
                	Check_out__c,
                	Administracao_Hotelaria__c,
                	Administracao_Hotelaria__r.Name,
                    Administracao_Hotelaria__r.PrazoPagamento__c,
                    Diferenca__c,
                    Credito_convertido__c,
                    Valor_do_pacote__c,
                    Valor__c,
                    Fatura__c,
                    IdVindiFatura__c,
                	Resgates_de_credito__c,
                    Status__c,
                    Numero_da_reserva__c,
                    CriadoNoSAP__c,
                    Quantidade_de_ciclos_descontados__c,
                    RecordTypeId,
                    IdSAP__c,
                    Valor_de_reembolso__c,
                    Conta__r.Id_SAP__c,
                    Conta__r.Id_SAP_txt__c,
                    Conta__r.IdSAPFornecedor__c
                FROM Resgate__c
                LIMIT 1];
    }

    public static Resgate_de_Credito__c obterPrimeiroResgateDeCreditoEncontrado() {
        return [SELECT Id,
                        Conta__c,
                        Carta_de_credito__c,
                        Resgate__c,
                        Valor_resgatado__c
                FROM Resgate_de_Credito__c
                LIMIT 1];
    }

    public static Case obterPrimeiroCasoEncontrado() {
        return [SELECT Id,
                CaseNumber,
                Assunto__c,
                Assunto__r.Id_externo__c,
                Assinatura_gerada__c,
                AccountId,
                Contrato_filho_congelado__c,
                Status,
                Ciclos_descontados__c,
                Ciclos__c,
                Desconto__c,
                Desconto_aprovado__c,
                RecordTypeId,
                OwnerId,
                Protocolo__c,
                Id_Fatura_Vindi__c,
                Assunto__r.Name,
                Vencimento_da_fatura__c,
                Valor_da_Fatura__c,
                Forma_de_pagamento__c,
                IsentarMulta__c,
                Assinatura__c,
                DiariasAlteradas__c,
                Motivo_do_cancelamento__c
                FROM Case 
                LIMIT 1];
    }
    
    public static Contrato_Pai__c obterPrimeiroContratoPaiEncontrado() {
        return [SELECT Id,
                    Name,
                    Ultima_Atualizacao_Dia_Vencimento__c,
                    Dia_Vencimento__c,
                	Data_Inicio__c,
                	Carencia__c,
                	Contador_de_casos_de_inadimplencia__c,
                    Isento_Taxa_Adesao__c,
                    Status__c,
                    Data_Encerramento__c,
                    Forma_Pagamento__c,
                    Id_Assinatura_Vindi__c,
                    Data_de_Agendamento_Dia_Vencimento__c,
                    DataDoProvavelVencimento__c,
                    Banco__c
                FROM Contrato_Pai__c LIMIT 1];
    }

    public static Account obterPrimeiraContaEncontrada() {
        return [SELECT Id,
                    Id_Vindi__c,
                    Name,
                    Email__c,
                    Numero_do_Documento_1__c,
                    Data_Ulitma_Analise_Credito__c,
                    Data_de_Nascimento__c,
                    Numero_do_Documento_2__c,
                    Tipo_do_Documento__c,
                    Limite_Credito_Disponivel__c,
                    Limite_de_Credito__c, 
                    Limite_de_Credito_Utilizado__c,
                    Description,
                    BillingStreet,
                    BillingPostalCode,
                    BillingCity,
                    BillingState,
                    BillingCountry,
                    Bairro__c,
                    Numero_Local__c,
                    Phone,
                    IdFixo__c,
                    Celular__c,
                    IdCelular__c,
                    CreatedDate,
                    LastModifiedDate,
                    Extensao__c,
                    Id_Assinatura_Vindi__c,
                    Id_SAP__c,
                    Id_SAP_txt__c,
                    Complemento__c,
                    Cliente_Inserido_no_SAP__c,
                    Type,
                    Data_de_Ativacao__c,
                    Codigo_IBGE__c,
                    IDSAPFornecedor__c,
                    IDSAPFornecedorTxt__c
                FROM Account LIMIT 1];
    }

    public static Protocolo__c obterPrimeiroProtocoloEncontrado(){
        return [SELECT Id,
                       Conta__c,
                       Contato__c,
                       Name,
                       Origem__c,
                       Segmentacao_URA__c
                FROM Protocolo__c 
                LIMIT 1];
    }

    public static SBQQ__Quote__c obterPrimeiraCotacaoEncontrada() {
        return [SELECT  Id, 
                        SBQQ__Account__c,
                        CiclosDePagamento__c,
                        SBQQ__Opportunity2__c,
                        Dados_Pagamento_Enviado_a_Vindi__c,
                        SBQQ__NetAmount__c,
                        SBQQ__Status__c,
                		SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                        SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                        SBQQ__Opportunity2__r.Banco__c,
                        SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                        SBQQ__Opportunity2__r.Recorrencia__c,
                        Forma_de_Pagamento__c,
                        SBQQ__Opportunity2__r.id,
                        SBQQ__Type__c,
                        Recorrencia__c,
                        Parcelamento__c
                FROM SBQQ__Quote__c LIMIT 1];
    }

    public static SBQQ__Subscription__c obterPrimeiraAssinaturaEncontrada() {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__Contract__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__ProductName__c,
                        SBQQ__StartDate__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                		SBQQ__RenewalQuantity__c,
                		CreatedDate,
                		UnitPrice_SAP__c,
                        Valor_Total_Bruto_da_Assinatura__c,
                		Valor_Total_Liquido_da_Assinatura__c,
                        Valor_liquido_contabil__c,
                        SBQQ__QuoteLine__c,
                		SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                 		SBQQ__Product__r.Categoria_SAP__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.IdSAP__c,
                        Status__c,
                		Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                		SBQQ__SubscriptionType__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Account__r.Id_SAP_txt__c,
                        SBQQ__Account__r.Id_Vindi__c,
                		SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                        SBQQ__QuoteLine__r.SBQQ__NetTotal__c,
                        SBQQ__QuoteLine__r.SBQQ__Quantity__c,
                        SBQQ__QuoteLine__r.DocEntry__c,
                		Valor_do_desconto_por_diaria__c,
                        Id_Multa_Vindi__c,
                        SBQQ__Discount__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
                        SBQQ__OriginalQuoteLine__r.SBQQ__Quantity__c,
                        SBQQ__Contract__r.Meses_de_congelamento__c,
                        SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                        SBQQ__Contract__r.ID_Assinatura_SAP__c,
                        SBQQ__Contract__r.ContractNumber,
                        SBQQ__Contract__r.StartDate,
                        SBQQ__Contract__r.EndDate,
                        SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
                        SBQQ__ProductSubscriptionType__c,
                        AssinaturaFutura__c,
                        AssinaturaVigente__c,
                        CotacaoCupomPerene__c,
<<<<<<< HEAD
=======
                        SBQQ__TerminatedDate__c,
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                        (
                            SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                            FROM SBQQ__CoveredAssets__r
                            WHERE Status IN ('Reservado', 'Em conversão')
                        )
                FROM SBQQ__Subscription__c LIMIT 1];
    }
    
     public static List<SBQQ__Subscription__c> obterAssinaturasEncontradas() {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__Contract__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                		SBQQ__RenewalQuantity__c,
                        Status__c,
                		Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                		SBQQ__SubscriptionType__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                		SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                		Valor_do_desconto_por_diaria__c,
                        Id_Multa_Vindi__c
                FROM SBQQ__Subscription__c];
    }

    public static Opportunity obterPrimeiraOportunidadeEncontrada() {
        return [SELECT  Id, 
                        StageName,
                        AccountId,
                        Account.Id_Vindi__c,
                        Account.Id_Assinatura_Vindi__c,
                        IdVindiPerfilPagamento__c,
                        CiclosDePagamento__c,
                        Tipo_da_Oportunidade__c,
                        Forma_de_Pagamento__c,
                        Data_de_Vencimento__c,
                        SBQQ__PrimaryQuote__c,
                        Bypass_Validacao__c,
                        Parecer_do_Analista__c,
                        Limite_de_Credito__c,
                        Data_da_Analise__c,
                        Tipo_de_Pendencia__c,
                        Banco__c,
                        Origem_da_oportunidade__c,
                        Lead__c
                FROM Opportunity LIMIT 1];
    }

    public static Contact obterPrimeiroContatoEncontrado() {
        return  [SELECT Id,
                        LastName,
                        FirstName,
                        MailingStreet, 
                        MobilePhone,
                        MailingCity,
                        MailingState,
                        MailingPostalCode,
                        Email,
                        Birthdate,
                        Principal__c,
                        AccountId,
                        CPF__c,
                        RecordTypeId,
                        LeadSource
                FROM Contact
                LIMIT 1];
    }

    public static Resgate__c obterPrimeiraReservaEncontrada() {
        return  [SELECT Id,
                        Name,
                        Numero_da_reserva__c,
                        Caso__c,
                        Detalhes__c,
                        Diferenca__c,
                        Credito_convertido__c,
                        Valor_do_pacote__c,
                        Fatura__c,
                        IdVindiFatura__c,
                        Status__c,
                        Administracao_Hotelaria__r.Name,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.PrazoPagamento__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Administracao_Hotelaria__r.Pool__c,
                        Administracao_Hotelaria__r.CardCodeSAPFormula__c,
                        Valor__c,
                        Check_in__c,
                        Check_out__c,
                        Data_Cancelamento_Gratis__c,
                        CancelamentoComMulta__c,
                        CriadoNoSAP__c,
                        Conta__c,
                        Conta__r.Name,
                        Conta__r.Email__c,
                        Conta__r.Id_Assinatura_Vindi__c,
                        Conta__r.Id_SAP__c,
                        Conta__r.Id_SAP_txt__c,
                        Pontuacao_da_reserva__c,
                        Legado__c,
                        RecordTypeId,
                        ValorComplemento__c,
                        ValorComplementoSemMargem__c,
                        IdVindiComplemento__c,
                        QuantidadeParcelasComplemento__c
                FROM Resgate__c 
                WHERE RecordTypeId =: ResgateTipoDeRegistro.RESERVA
                LIMIT 1];
    }

    public static List<Resgate__c> obterTodasReservasEncontradas() {
        return  [SELECT Id,
                        Name,
                        Numero_da_reserva__c,
                        Caso__c,
                        Detalhes__c,
                        Diferenca__c,
                        Credito_convertido__c,
                        Valor_do_pacote__c,
                        Fatura__c,
                        IdVindiFatura__c,
                        Status__c,
                        Administracao_Hotelaria__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c,
                        Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                        Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                        Check_in__c,
                        Check_out__c,
                        Data_Cancelamento_Gratis__c,
                        CancelamentoComMulta__c,
                        Conta__c,
                        Conta__r.Name,
                        Conta__r.Email__c,
                        RecordTypeId
                FROM Resgate__c 
                WHERE RecordTypeId =: ResgateTipoDeRegistro.RESERVA];
    }
    
    public static Administracao_Hotelaria__c obterPrimeiroHotelAtivo () {
        return [
            SELECT  Id, 
                    Id_do_Pais_Omnibees__c,
                    Pais_Omnibees__c,
                    Id_do_Estado_Omnibees__c,
                    Estado_Omnibees__c,
                    Name,
                    Hotel_Omnibees__c,
                    Nome_padrao__c, 
                    Id_do_hotel_Omnibees__c,
                    Endereco_do_hotel_Omnibees__c,
                    CEP_hotel_Omnibees__c,
                    Cidade_Omnibees__c,
                    Sigla_do_estado_Omnibees__c,
                    Telefone_contato_1__c,
                    Telefone_contato_2__c,
                    Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                    Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c,
                    Localizacao__r.Cidade_Omnibees__c,
                    Pool__c
                FROM Administracao_Hotelaria__c
                WHERE Ativo__c = true 
                AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
                AND Localizacao__r.Ativo__c = true
                AND Pendente_sincronizacao_SAP__c = true LIMIT 1
        ];               
    }        
}
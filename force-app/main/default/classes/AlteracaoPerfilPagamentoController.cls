public without sharing class AlteracaoPerfilPagamentoController {
    public static final String STATUS_EXCECAO = 'EXCECAO';
    public static final String MENSAGEM_EXCECAO = 'Ocorreu um erro ao acessar o servidor:';
    public static CaseFactory caseFactory = new CaseFactory();
    public static ProtocoloFactory protocoloFactory = new ProtocoloFactory();
    public static CaseRepository caseRepository = new CaseRepository();
    public static ProtocoloRepository protocoloRepository = new ProtocoloRepository();
    public static AdministracaodeAssuntosRepository administracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();

    @AuraEnabled
    public static DadosAlteracaoDTO obterInformacoesDoPerfilDePagamento() {
        try {
            User usuarioLogado = new UserRepository().obterUsuarioLogado();
            if(usuarioLogado == null)
                throw new GenericException('Não possui Conta vinculada!');

            Account conta = new AccountRepository().obterPorId(usuarioLogado.AccountId);
            if(conta == null)
                throw new GenericException('Não possui Conta!');
            Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(usuarioLogado.AccountId);
            if(contratoPai == null)
                throw new GenericException('Não possui contrato pai');

            DadosAlteracaoDTO dados = new DadosAlteracaoDTO(contratoPai);

            dados.dadosPagamento = new DadosPagamentoDTO();
            dados.dadosCadastrais = new DadosCadastraisDTO(conta);

            return dados;
        } catch (Exception e) {
            new Log().excecao(e);
            return null;
        }
    }

    @AuraEnabled
    public static RespostaDTO enviarDadosAlterados(DadosAlteracaoDTO dadosAlterados){
        try {

            EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcessoVindi = dadosAlterados.obterParametrosParaProcessoDeComunicacaoVindi();

            AlteracaoPerfilPagamentoUseCase.Resposta resposta = new AlteracaoPerfilPagamentoUseCase(parametrosProcessoVindi, dadosAlterados.dadosPagamento.isTipoCartaoCredito()).iniciar();
            if(resposta.status == 'SUCESSO'){
                User usr = [SELECT Id,ContactId,Contact.AccountId FROM User WHERE Id =: System.UserInfo.getUserId()];
                Administracao_de_Assuntos__c assunto = administracaodeAssuntosRepository.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.ATUALIZAR_DADOS_BANCARIOS);
                Protocolo__c prototocolo = (Protocolo__c) protocoloRepository.cadastrar(protocoloFactory.criarProtocolo(
                    usr.Contact.AccountId, 
                    usr.ContactId,
                    ProtocoloPicklistsValues.PORTAL_DO_CLIENTE
                ));
                
                Case caso = caseFactory.criarCasoPortalFinanceiro(
                    usr.Contact.AccountId, 
                    usr.ContactId, 
                    prototocolo.Id, 
                    assunto.Id, 
                    CasePickListsValues.TEMA_FINANCEIRO, 
                    CasoTipoDeRegistro.FINANCEIRO
                );
                caseRepository.cadastrar(caso);
            }
            return new RespostaDTO().converterDa(resposta);
        } catch (Exception e) {
            new Log().excecao(e);
            return new RespostaDTO().erro(MENSAGEM_EXCECAO + e.getMessage());
        }
    }

    public class DadosAlteracaoDTO {
        @AuraEnabled public String perfilPagamentoAtual {get; set;}
        @AuraEnabled public DadosPagamentoDTO dadosPagamento {get; set;}
        @AuraEnabled public DadosCadastraisDTO dadosCadastrais {get; set;}
        @AuraEnabled public String endpointTokenizacao {get; set;}
        @AuraEnabled public String chavePublicaVindi {get; set;}
        @AuraEnabled public String paymentProfileToken {get; set;}
        @AuraEnabled public Date dataAlteracao {get; set;}
        @AuraEnabled public String dateAltOutput {get; set;}
        @AuraEnabled public Boolean showModal {get; set;}
        @AuraEnabled public String formaPagamento {get; set;}

        public DadosAlteracaoDTO(){}

        public DadosAlteracaoDTO(Contrato_Pai__c contratoPai) {
            perfilPagamentoAtual = contratoPai.Forma_Pagamento__c;
            obterChavePublica();
            obterEndpointTokenizacao();
        }

        public EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaProcessoDeComunicacaoVindi() {
            EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcesso = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();
            parametrosProcesso.paymentProfileToken = this.paymentProfileToken;
            parametrosProcesso.nome = this.dadosCadastrais.nome;
            parametrosProcesso.sobreNome = this.dadosCadastrais.sobreNome;
            parametrosProcesso.agencia = this.dadosPagamento.agencia;
            parametrosProcesso.conta = this.dadosPagamento.contaCorrente;
            parametrosProcesso.banco = this.dadosPagamento.banco;
            parametrosProcesso.dataVencimentoDebitoConta = this.dadosPagamento.dataVencimentoDebitoConta;
            parametrosProcesso.formaPagamento = this.dadosPagamento.tipoPagamento;
            parametrosProcesso.codigoOperacao = this.dadosPagamento.codigoOperacao;
            parametrosProcesso.incrementaCodigoOptanteBradesco = false;
            parametrosProcesso.codigoOptanteBradescoUseCase = new CodigoOptanteBradescoUseCase();

            parametrosProcesso.clienteVindiId = this.dadosCadastrais.clienteVindiId;
            parametrosProcesso.cpf = this.dadosCadastrais.cpf;
            return parametrosProcesso;
        }

       public void obterChavePublica() {
            this.chavePublicaVindi = ConfiguracaoEmpresaUtils.obterChavePublicaVindi();
        }

        public void obterEndpointTokenizacao() {
            this.endpointTokenizacao = ConfiguracaoEmpresaUtils.obterEndpointTokenizacaoVindi();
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
        @AuraEnabled public String codigoOperacao {get; set;}

        public Boolean isTipoCartaoCredito() {return tipoPagamento == OpportunityPickListsValues.CARTAO_CREDITO;}
    }

    public class DadosCadastraisDTO {
        @AuraEnabled public String cpf {get; set;}
        @AuraEnabled public String clienteVindiId {get; set;}
        @AuraEnabled public String nome {get; set;}
        @AuraEnabled public String sobreNome {get; set;}
        
        public DadosCadastraisDTO(){}
        
        public DadosCadastraisDTO(Account conta) {
            this.cpf = conta.Numero_do_Documento_1__c;
            this.clienteVindiId = conta.Id_Vindi__c;
            this.nome = conta.Name.substringBefore(' ');
            this.sobreNome = conta.Name.substringAfter(' ');
        }
    }

    public class RespostaDTO {
        @AuraEnabled public String status {get; set;}
        @AuraEnabled public String mensagem {get; set;}

        public RespostaDTO converterDa(AlteracaoPerfilPagamentoUseCase.Resposta resposta) {
            this.status = resposta.status;
            this.mensagem = resposta.mensagem;
            if(this.status == 'SUCESSO'){
                this.mensagem = System.Label.msgSucessoAlteracaoFormaPgto;
            }
            return this;
        }


        public RespostaDTO erro(String mensagem) {
            this.mensagem = mensagem;
            this.status = STATUS_EXCECAO;
            return this;
        }
    }
}
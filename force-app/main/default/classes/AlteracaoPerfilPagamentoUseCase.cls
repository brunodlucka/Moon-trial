public class AlteracaoPerfilPagamentoUseCase {
    private ContratoPaiRepository contratoPaiRepo;
    private AccountRepository accountRepo;
    private PerfilPagamentoVindiCallOut perfilPagamentoVindiCallOut;
    private ClienteVindiCallout clienteVindiCallout;
    private AssinaturaVindiCallout assinaturaVindiCallout;
    private Contrato_Pai__c contratoPai;
    private Account account;
    Resposta resposta;
    private EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcesso;
    private ClienteSAPCallout clienteSapCallOut;
    private Boolean isTipoCartaoCredito;
    Log log;

    public AlteracaoPerfilPagamentoUseCase(EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametrosProcesso, Boolean isTipoCartaoCredito) {
        this.log = new Log();
        this.perfilPagamentoVindiCallOut = new PerfilPagamentoVindiCallOut(log);
        this.parametrosProcesso = parametrosProcesso;
        this.isTipoCartaoCredito = isTipoCartaoCredito;
        this.resposta = new Resposta();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.accountRepo = new AccountRepository();
        this.clienteSapCallOut = new ClienteSAPCallout(log);
        this.clienteVindiCallout = new ClienteVindiCallout(log);
        this.assinaturaVindiCallout = new AssinaturaVindiCallout(log);
    }

    public Resposta iniciar() {
        this.account = this.accountRepo.obterPeloCPF(parametrosProcesso.cpf);
        this.contratoPai = this.contratoPaiRepo.obterPor(this.account.Id);

        if(this.contratoPai.Data_Ultima_Alteracao_Forma_Pagamento__c != null && this.contratoPai.Data_Ultima_Alteracao_Forma_Pagamento__c >= Date.today().addMonths(-3)){
            return this.resposta.falhaAlteracaoPerfilPagamentoForaDaDataPermitida();
        }

        if( ContratoPaiPickListsValues.CARTAO_CREDITO.equals(contratoPai.Forma_Pagamento__c) && !this.isTipoCartaoCredito){
            return this.resposta.falhaAlteracaoPerfilPagamentoDebitoQuandoJaEstaEmCartaoDeCredito();
        }

        EnvioDadosBancarioVindiUseCase.Resposta respostaVindi = alterarFormaPagamentoVindi();
        
        if(respostaVindi.status != 'SUCESSO') {
            return resposta.respostaVindi(respostaVindi);
        }

        clienteSapCallOut.atualizar(this.account, this.parametrosProcesso.formaPagamento, this.parametrosProcesso.banco);

        if(!clienteSapCallOut.responseSucesso()) {
            salvarLogs();
            return resposta.respostaSAP();
        }

        salvarLogs();
        atualizarInformacoesDoContratoPai(isTipoCartaoCredito);

        if (this.parametrosProcesso.incrementaCodigoOptanteBradesco) {
            this.parametrosProcesso.codigoOptanteBradescoUseCase.atualizarCodigoOptanteBradesco();
        }

        return resposta.sucesso();
    }

    private void salvarLogs() {
        this.log.salvar();
    }

    private void atualizarInformacoesDoContratoPai(Boolean isTipoCartaoCredito) {
        contratoPai.Forma_Pagamento__c = isTipoCartaoCredito ? ContratoPaiPickListsValues.CARTAO_CREDITO:ContratoPaiPickListsValues.DEBITO_CONTA;
        contratoPai.Data_Ultima_Alteracao_Forma_Pagamento__c = Date.today();
        if(!isTipoCartaoCredito){
            contratoPai.Banco__c = this.parametrosProcesso.banco;
        }
        contratoPaiRepo.atualizar(contratoPai);
     }

    private EnvioDadosBancarioVindiUseCase.Resposta alterarFormaPagamentoVindi() {
        EnvioDadosBancarioVindiUseCase.Resposta resposta;
        if(this.isTipoCartaoCredito) {
            resposta = new AlterarPerfilPagamentoCartaoVindiUseCase(this.parametrosProcesso, this.perfilPagamentoVindiCallOut, this.account, this.clienteVindiCallout, this.assinaturaVindiCallout).iniciar();
        }
        else {
            resposta = new AlterarPerfilPagamentoDebitoVindiUseCase(this.parametrosProcesso, this.perfilPagamentoVindiCallOut, this.account, this.clienteVindiCallout, this.assinaturaVindiCallout).iniciar();
        }
        return resposta;
    }

    public class Resposta {
        public String status = '';
        public String mensagem = '';
        private final String STATUS_VALIDACAO = 'VALIDACAO';
        private final String MENSAGEM_DATA_ALTERACAO_INVALIDA = System.Label.msgBloqueioPeriodoAlteracaoFormaPgto;
        private final String MENSAGEM_DATA_ALTERACAO_DEBITO = System.Label.msgBloqueioAlteracaoFormaPgtoParaDebito;
        private final String STATUS_SUCESSO = 'SUCESSO';
        private final String MENSAGEM_SUCESSO = System.Label.msgPedidoEmAnaliseDeCredito;

        public Resposta falhaAlteracaoPerfilPagamentoForaDaDataPermitida() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_DATA_ALTERACAO_INVALIDA;
            return this;
        }

        public Resposta falhaAlteracaoPerfilPagamentoDebitoQuandoJaEstaEmCartaoDeCredito() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_DATA_ALTERACAO_DEBITO;
            return this;
        }

        public Resposta respostaVindi(EnvioDadosBancarioVindiUseCase.Resposta respostaVindi) {
            this.status = respostaVindi.status;
            this.mensagem = respostaVindi.mensagem;
            return this;
        }

        public Resposta respostaSAP() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = 'Cliente não pode ser atualizado no momento.';
            return this;
        }

        public Resposta sucesso() {
            this.status = STATUS_SUCESSO;
            this.mensagem = MENSAGEM_SUCESSO;
            return this;
        }
    }
}
public class AlteracaoPerfilPagamentoUseCase {
    private ContratoPaiRepository contratoPaiRepo;
    private AccountRepository accountRepo;
    private PerfilPagamentoVindiCallOut perfilPagamentoVindiCallOut;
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
    }

    public Resposta iniciar() {
        this.account = this.accountRepo.obterPeloCPF(parametrosProcesso.cpf);
        this.contratoPai = this.contratoPaiRepo.obterPor(this.account.Id);

        if(this.contratoPai.Data_Ultima_Alteracao_Forma_Pagamento__c != null && this.contratoPai.Data_Ultima_Alteracao_Forma_Pagamento__c >= Date.today().addMonths(-3)){
            return this.resposta.falhaAlteracaoPerfilPagamentoForaDaDataPermitida();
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
            updateCodigoOptanteBradesco();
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

    private void updateCodigoOptanteBradesco() {
        List<Empresa__c> configsEmpresa = [SELECT Id, Valor__c FROM Empresa__c WHERE Name = 'CodigoOptanteBradesco' LIMIT 1];
        if (!configsEmpresa.isEmpty()) {
            Integer novoCodigoOptante = Integer.valueOf(configsEmpresa[0].Valor__c) + 1;
            configsEmpresa[0].Valor__c = String.valueOf(novoCodigoOptante);
            update configsEmpresa;
        }
    }

    private EnvioDadosBancarioVindiUseCase.Resposta alterarFormaPagamentoVindi() {
        EnvioDadosBancarioVindiUseCase.Resposta resposta;
        if(this.isTipoCartaoCredito) {
            resposta = new AlterarPerfilPagamentoCartaoVindiUseCase(this.parametrosProcesso, this.perfilPagamentoVindiCallOut, this.account).iniciar();
        }
        else {
            resposta = new AlterarPerfilPagamentoDebitoVindiUseCase(this.parametrosProcesso, this.perfilPagamentoVindiCallOut, this.account).iniciar();
        }
        return resposta;
    }

    public class Resposta {
        public String status = '';
        public String mensagem = '';
        private final String STATUS_VALIDACAO = 'VALIDACAO';
        private final String MENSAGEM_DATA_ALTERACAO_INVALIDA = System.Label.msgBloqueioPeriodoAlteracaoFormaPgto;
        private final String STATUS_SUCESSO = 'SUCESSO';
        private final String MENSAGEM_SUCESSO = System.Label.msgPedidoEmAnaliseDeCredito;

        public Resposta falhaAlteracaoPerfilPagamentoForaDaDataPermitida() {
            this.status = STATUS_VALIDACAO;
            this.mensagem = MENSAGEM_DATA_ALTERACAO_INVALIDA;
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
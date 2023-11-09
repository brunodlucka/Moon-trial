public class AlterarPerfilPagamentoCartaoVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    public AlterarPerfilPagamentoCartaoVindiUseCase(ParametrosProcesso parametrosProcesso, PerfilPagamentoVindiCallOut perfilPagamentoCallOut, Account account, ClienteVindiCallout clienteVindiCallout, AssinaturaVindiCallout assinaturaVindiCallout) {
        super(parametrosProcesso);
        this.perfilPagamentoCallOut = perfilPagamentoCallOut;
        this.account = account;
        this.clienteVindiCallout = clienteVindiCallout;
        this.assinaturaVindiCallout = assinaturaVindiCallout;
    }

    public override Resposta iniciar() {

        ClienteVindiCallOut.CustomerResponse customerResponse = this.clienteVindiCallout.consultarPorCpf(account.Numero_do_Documento_1__c);
        if(customerResponse.falhaNaChamada()) {
             atualizarObjetosObrigatorios();
             return this.resposta.falhaValidacaoDadosCliente();
        }

        PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse = this.perfilPagamentoCallOut.cadastrar(montarRequisicaoPerfilPagamento(null));
        if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        paymentResponse = this.perfilPagamentoCallOut.verificarCartaoCredito(paymentResponse.payment_profile.id);
        if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        if(!paymentResponse.validoNaEntidadeEmissora()) {
            this.perfilPagamentoCallOut.excluir(paymentResponse.transaction_z.payment_profile_id);
            atualizarObjetosObrigatorios();
            return this.resposta.cartaoInvalidoNaEntidadeEmissora();
        }

        AssinaturaVindiCallout.SubscriptionResponse assinaturaResponse = this.assinaturaVindiCallout.atualizar(montarRequisicao(paymentResponse), account.Id_Assinatura_Vindi__c);

        if(assinaturaResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(assinaturaResponse.errors);
        }

        return resposta.sucesso();
    }

    protected override void atualizarObjetosObrigatorios() {
        this.clienteVindiCallout.salvarLogs(this.account);
        this.perfilPagamentoCallOut.salvarLogs(this.account.Id);
        this.assinaturaVindiCallout.salvarLogs();
    }

    protected override PerfilPagamentoVindiCallOut.PaymentProfileRequest montarRequisicaoPerfilPagamento(ClienteVindiCallout.Customer clienteVindi) {
        PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest request = new PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest();
        request.customer_id = this.parametrosProcesso.clienteVindiId;
        request.gateway_token = this.parametrosProcesso.paymentProfileToken;
        request.payment_method_code = 'credit_card';
        return request;
    }

    private AssinaturaVindiCallout.PaymentProfile montarRequisicao(PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse){
        AssinaturaVindiCallout.PaymentProfile subscription = new AssinaturaVindiCallout.PaymentProfile();
        subscription.id = paymentResponse.transaction_z.payment_profile_id;
        return subscription;
    }
}
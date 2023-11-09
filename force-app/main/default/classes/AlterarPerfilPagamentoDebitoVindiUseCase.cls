public  class AlterarPerfilPagamentoDebitoVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    public AlterarPerfilPagamentoDebitoVindiUseCase(ParametrosProcesso parametrosProcesso, PerfilPagamentoVindiCallOut perfilPagamentoCallOut, Account account, ClienteVindiCallout clienteVindiCallout, AssinaturaVindiCallout assinaturaVindiCallout) {
        super(parametrosProcesso);
        this.perfilPagamentoCallOut = perfilPagamentoCallOut;
        this.account = account;
        this.clienteVindiCallout = clienteVindiCallout;
        this.assinaturaVindiCallout = assinaturaVindiCallout;
    }

    public override Resposta iniciar() {
        ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();
        if(customerResponse.falhaNaChamada()) {
             atualizarObjetosObrigatorios();
             return this.resposta.falhaValidacaoDadosCliente();
        }

        PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse = perfilPagamentoCallOut.cadastrar(montarRequisicaoPerfilPagamento(null));
         if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
             return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        AssinaturaVindiCallout.SubscriptionResponse assinaturaResponse = assinaturaVindiCallout.atualizar(montarRequisicao(paymentResponse), account.Id_Assinatura_Vindi__c, this.parametrosProcesso.banco);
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
        PerfilPagamentoVindiCallOut.PaymentProfileBankDebitRequest request = new PerfilPagamentoVindiCallOut.PaymentProfileBankDebitRequest();
        request.customer_id = this.parametrosProcesso.clienteVindiId;
        request.holder_name = this.parametrosProcesso.nome + ' '+ this.parametrosProcesso.sobreNome;
        request.registry_code = this.parametrosProcesso.cpf;
        request.bank_branch = this.parametrosProcesso.agencia;
        request.bank_account = this.parametrosProcesso.conta;
        request.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(this.parametrosProcesso.banco);
        request.payment_company_code = this.parametrosProcesso.banco;
        return request;
    }

    private AssinaturaVindiCallout.PaymentProfile montarRequisicao(PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse){
        AssinaturaVindiCallout.PaymentProfile paymentProfile = new AssinaturaVindiCallout.PaymentProfile();
        paymentProfile.id = paymentResponse.payment_profile.id;
        return paymentProfile;
    }
}
public  class AlterarPerfilPagamentoDebitoVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    public AlterarPerfilPagamentoDebitoVindiUseCase(ParametrosProcesso parametrosProcesso, PerfilPagamentoVindiCallOut perfilPagamentoCallOut, Account account) {
        super(parametrosProcesso);
        this.perfilPagamentoCallOut = perfilPagamentoCallOut;
        this.account = account;
    }

    public override Resposta iniciar() {
        ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();
        if(customerResponse.falhaNaChamada()) {
             atualizarObjetosObrigatorios();
             ClienteVindiCallout.salvarLogs(this.account);
             return this.resposta.falhaValidacaoDadosCliente();
        }

        PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse = perfilPagamentoCallOut.cadastrar(montarRequisicaoPerfilPagamento(null));
         if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
             return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        System.debug('payment EDUM' + paymentResponse);
        System.debug('payment EDUM' + paymentResponse.payment_profile.id);
        System.debug('payment EDUM' + account.Id_Assinatura_Vindi__c);

        AssinaturaVindiCallout.SubscriptionResponse assinaturaResponse = assinaturaVindiCallout.atualizar(montarRequisicao(paymentResponse), account.Id_Assinatura_Vindi__c);
        System.debug('payment EDUM' + assinaturaResponse.falhaNaChamada());
        if(assinaturaResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(assinaturaResponse.errors);
        }

        
        return resposta.sucesso();
     }

     protected override void atualizarObjetosObrigatorios() {
        this.perfilPagamentoCallOut.salvarLogs(null);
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
        System.debug('montarRequisicaoEDUM ' + paymentResponse.payment_profile.id);
        AssinaturaVindiCallout.PaymentProfile paymentProfile = new AssinaturaVindiCallout.PaymentProfile();
        System.debug('montarRequisicaoEDUM ');
        paymentProfile.id = paymentResponse.payment_profile.id;
        System.debug('montarRequisicaoEDUM ' + paymentProfile);
        return paymentProfile;
    }
}
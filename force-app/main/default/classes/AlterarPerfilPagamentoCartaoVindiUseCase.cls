public class AlterarPerfilPagamentoCartaoVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    public AlterarPerfilPagamentoCartaoVindiUseCase(ParametrosProcesso parametrosProcesso, PerfilPagamentoVindiCallOut perfilPagamentoCallOut, Account account) {
        super(parametrosProcesso);
        this.perfilPagamentoCallOut = perfilPagamentoCallOut;
        this.account = account;
    }

    public override Resposta iniciar() {

        ClienteVindiCallOut.CustomerResponse customerResponse = clienteVindiCallout.consultarPorCpf(account.Numero_do_Documento_1__c);
        if(customerResponse.falhaNaChamada()) {
             atualizarObjetosObrigatorios();
             return this.resposta.falhaValidacaoDadosCliente();
        }

        PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse = perfilPagamentoCallOut.cadastrar(montarRequisicaoPerfilPagamento(null));
        if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        paymentResponse = perfilPagamentoCallOut.verificarCartaoCredito(paymentResponse.payment_profile.id);
        if(paymentResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaNaChamada(paymentResponse.errors);
        }

        if(!paymentResponse.validoNaEntidadeEmissora()) {
            this.perfilPagamentoCallOut.excluir(paymentResponse.transaction_z.payment_profile_id);
            atualizarObjetosObrigatorios();
            return this.resposta.cartaoInvalidoNaEntidadeEmissora();
        }
        
        System.debug('payment EDUM' + paymentResponse);
        System.debug('payment EDUM' + paymentResponse.transaction_z.payment_profile_id);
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
        PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest request = new PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest();
        request.customer_id = this.parametrosProcesso.clienteVindiId;
        request.gateway_token = this.parametrosProcesso.paymentProfileToken;
        request.payment_method_code = 'credit_card';
        return request;
    }

    private AssinaturaVindiCallout.PaymentProfile montarRequisicao(PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse){
        System.debug('montarRequisicaoEDUM ' + paymentResponse.transaction_z.payment_profile_id);
        AssinaturaVindiCallout.PaymentProfile paymentProfile = new AssinaturaVindiCallout.PaymentProfile();
        System.debug('montarRequisicaoEDUM ');
        paymentProfile.id = paymentResponse.transaction_z.payment_profile_id;
        System.debug('montarRequisicaoEDUM ' + paymentProfile);
        return paymentProfile;
    }
}
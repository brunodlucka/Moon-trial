/**
 * @Author: John Lima
 * @Descrição: Responável pelo envio dos dados de pagamento de Cartão de Crédito do cliente para a vindi. Via tela de Aceite.
 * @Data: 20/09/2021
 */

public class EnvioDadosCartaoCreditoVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    public EnvioDadosCartaoCreditoVindiUseCase(ParametrosProcesso parametrosProcesso) {                
        super(parametrosProcesso); 
    }

    public override Resposta iniciar() {
       super.onBefore();

       ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();
       if(customerResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaValidacaoDadosCliente();
       }

        PerfilPagamentoVindiCallOut.PaymentProfileResponse paymentResponse = perfilPagamentoCallOut.cadastrar(montarRequisicaoPerfilPagamento(customerResponse.customer));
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
        
        atualizarInformacoesDePagamento(OpportunityPickListsValues.CARTAO_CREDITO, paymentResponse.transaction_z.payment_profile_id);
        atualizarObjetosObrigatorios();
        return resposta.sucesso();
    }

    protected override PerfilPagamentoVindiCallOut.PaymentProfileRequest montarRequisicaoPerfilPagamento(ClienteVindiCallout.Customer clienteVindi) {
        PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest request = new PerfilPagamentoVindiCallOut.PaymentProfileCreditCardRequest();
        request.customer_id = clienteVindi.id;
        request.gateway_token = this.parametrosProcesso.paymentProfileToken;
        request.payment_method_code = 'credit_card';
        return request;
    }

    public override void atualizarInformacoesDePagamento(String formaPagamento, String IdVindiPerfilPagamento) {
        opportunity.Data_de_Vencimento__c = this.parametrosProcesso.dataDoProvavelVencimento;
        super.atualizarInformacoesDePagamento(formaPagamento, IdVindiPerfilPagamento);
    }
}
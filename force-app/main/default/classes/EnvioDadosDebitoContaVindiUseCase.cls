/**
 * @Author: John Lima
 * @Descrição: Responável pelo envio dos dados de pagamento por Débito em Conta. Via tela de Aceite
 * @Data: 20/09/2021
 */

public class EnvioDadosDebitoContaVindiUseCase extends EnvioDadosBancarioVindiUseCase {

    FaturaVindiCallout faturaVindiCallout;

    public EnvioDadosDebitoContaVindiUseCase(ParametrosProcesso parametrosProcesso) {
        super(parametrosProcesso);
        this.faturaVindiCallout = new FaturaVindiCallout();
    }

    public override Resposta iniciar() {
        onBefore();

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
                
        atualizarInformacoesDePagamento(OpportunityPickListsValues.DEBITO_CONTA, paymentResponse.payment_profile.id);
        atualizarObjetosObrigatorios();

        if (this.parametrosProcesso.incrementaCodigoOptanteBradesco) {
            this.parametrosProcesso.codigoOptanteBradescoUseCase.atualizarCodigoOptanteBradesco();
        }

        return resposta.sucesso();
     }

     public override void atualizarInformacoesDePagamento(String formaPagamento, String IdVindiPerfilPagamento) {
        Date dateVencimento = Date.valueOf(this.parametrosProcesso.dataVencimentoDebitoConta);
    
        switch on this.parametrosProcesso.banco {
            when 'santander', 'caixa', 'banco_de_brasilia' {		
                opportunity.Data_de_Vencimento__c = String.valueOf(Date.valueOf(dateVencimento).addDays(-3));
            }	
            when 'banco_do_brasil', 'bradesco' {		
                opportunity.Data_de_Vencimento__c = String.valueOf(Date.valueOf(dateVencimento).addDays(-4));
            }
            when 'itau' {
                opportunity.Data_de_Vencimento__c = String.valueOf(Date.valueOf(dateVencimento).addDays(-6));
            }
            when else {		  
                opportunity.Data_de_Vencimento__c = this.parametrosProcesso.dataVencimentoDebitoConta;
            }
        }
        opportunity.Banco__c = this.parametrosProcesso.banco;
        super.atualizarInformacoesDePagamento(formaPagamento, IdVindiPerfilPagamento);
    }

     public override void atualizarObjetosObrigatorios() {
         super.atualizarObjetosObrigatorios();
         this.faturaVindiCallout.salvarLogs(quote);
     }

     protected override PerfilPagamentoVindiCallOut.PaymentProfileRequest montarRequisicaoPerfilPagamento(ClienteVindiCallout.Customer clienteVindi) {
        PerfilPagamentoVindiCallOut.PaymentProfileBankDebitRequest request = new PerfilPagamentoVindiCallOut.PaymentProfileBankDebitRequest();
        request.customer_id = clienteVindi.id;
        request.holder_name = this.parametrosProcesso.nome + ' '+ this.parametrosProcesso.sobreNome;
        request.registry_code = this.parametrosProcesso.cpf;
        request.bank_branch = this.parametrosProcesso.agencia;
        request.bank_account = this.parametrosProcesso.conta;
        request.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(this.parametrosProcesso.banco);
        request.payment_company_code = this.parametrosProcesso.banco;
        return request;
    }
}
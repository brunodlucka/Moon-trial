public class EnvioDadosBoletoVindiUseCase extends EnvioDadosBancarioVindiUseCase {
    public EnvioDadosBoletoVindiUseCase(ParametrosProcesso parametros) {
        super(parametros); 
    }

    public override Resposta iniciar() {
        super.onBefore();

        ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();

        if(customerResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaValidacaoDadosCliente();
        }
        
        opportunity.Data_de_Vencimento__c = this.parametrosProcesso.dataDoProvavelVencimento;
        atualizarInformacoesDePagamento(OpportunityPickListsValues.BOLETO, '');
        atualizarObjetosObrigatorios();
        return resposta.sucesso();
    }  
}
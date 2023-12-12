/**
 * Classe utilizada para enviar os dados de BB Realiza para a Vindi. 
 * Autor: Leonardo Barão
 * Data: 12/12/2023
 */
public class EnvioDadosBBRealizaVindiUseCase extends EnvioDadosBancarioVindiUseCase {
    public EnvioDadosBBRealizaVindiUseCase(ParametrosProcesso parametros) {
        super(parametros); 
    }

    public override Resposta iniciar() {
        super.onBefore();

        ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();

        if(customerResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaValidacaoDadosCliente();
        }
        
        atualizarInformacoesDePagamento(OpportunityPickListsValues.BB_REALIZA, '');
        atualizarObjetosObrigatorios();
        return resposta.sucesso();
    }  
}
/**
 * Classe utilizada para enviar os dados de PIX para a Vindi. 
 * Autor: Leonardo Barão
 * Data: 20/10/2023
 */
public class EnvioDadosPIXVindiUseCase extends EnvioDadosBancarioVindiUseCase {
    public EnvioDadosPIXVindiUseCase(ParametrosProcesso parametros) {
        super(parametros); 
    }

    public override Resposta iniciar() {
        super.onBefore();

        ClienteVindiCallOut.CustomerResponse customerResponse = gerenciarClienteVindi();

        if(customerResponse.falhaNaChamada()) {
            atualizarObjetosObrigatorios();
            return this.resposta.falhaValidacaoDadosCliente();
        }
        
        atualizarInformacoesDePagamento(OpportunityPickListsValues.PIX, '');
        atualizarObjetosObrigatorios();
        return resposta.sucesso();
    }  
}
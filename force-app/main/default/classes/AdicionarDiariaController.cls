/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe Controladora do botão de Adicionar Diária 
 *             (US 2392214 - Omnibees - Tela de resgate de diárias - Adicionar diárias)
 * @Data: 10/08/2022
 */
public class AdicionarDiariaController {

    @AuraEnabled
    public static String getProtocoloId(Id caseId){
        try {
            return String.valueOf(new CaseRepository().obterPorId(caseId).Protocolo__c);

        } catch (Exception e) {
            new Log().excecao(e);
            return e.getMessage();
        }
    }
}
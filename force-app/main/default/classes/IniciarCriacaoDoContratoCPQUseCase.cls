/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 04/10/2021
 */
public class IniciarCriacaoDoContratoCPQUseCase {
    public List<Opportunity> newRecordList;

    public IniciarCriacaoDoContratoCPQUseCase(List<Opportunity> newRecordList) {
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for(Opportunity opt : newRecordList) {
            if(opt.Ganhar_Opt_Cartao_Credito_via_Aprovacao__c && !opt.SBQQ__Contracted__c) {
                opt.SBQQ__Contracted__c = true;
                System.debug('Marquei o Contracted');
            }
        }
    }
}
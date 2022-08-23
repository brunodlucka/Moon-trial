/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de criação/execução de evento de contrato, para que assim dispare suas respectivas ações.
 * @Data: 26/04/2022
 */
public class EfetuarProcessosContratoUpdateUseCase {
    List<Contract> contratosAtualizados;
    Map<Id,Contract> contratosAntesDeAtualizar;
    OpportunityRepository OppRepo;

    public EfetuarProcessosContratoUpdateUseCase(List<Contract> contratosTrigger,Map<Id,Contract> contratosTriggerOld) {
        this.contratosAtualizados = contratosTrigger;
        this.contratosAntesDeAtualizar = contratosTriggerOld;
        oppRepo = new OpportunityRepository();
    }

    public void executar() {
        try {
            List<Contract> contratosCancelados = new List<Contract>();
            for(Contract contrato: contratosAtualizados) {
                if(contratoFoiCancelado(contrato, contratosAntesDeAtualizar)) {
                    contratosCancelados.add(Contrato);
                }
            }

            if(!contratosCancelados.isEmpty()) {
                perderOportunidadesDeRenovacao(contratosCancelados);
            }

        }catch(Exception ex){
            new Log().excecao(ex);
        }
    }

    public Boolean contratoFoiCancelado(Contract contratoAtualizado, Map<Id,Contract> contratosAntesDeAtualizar) {
        return contratoAtualizado.Status == ContratoFilhoPickListsValues.CANCELADO && 
        contratosAntesDeAtualizar.get(contratoAtualizado.Id).Status != ContratoFilhoPickListsValues.CANCELADO;
    }

    public void perderOportunidadesDeRenovacao(List<Contract> contratosCancelados) {
        List<Opportunity> oportunidadesDeRenovacao = oppRepo.obterOportunidadesDeRenovacaoDeContratosCancelados(contratosCancelados);
        if(oportunidadesDeRenovacao.isEmpty())
            return;

        for(Opportunity oportunidade : oportunidadesDeRenovacao) {
           oportunidade.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
            oportunidade.Motivo_do_Insucesso__c = OpportunityPickListsValues.CANCELAMENTO_CONTRATO_FILHO;
            oportunidade.Bypass_Validacao__c = true;
        }
        oppRepo.atualizar(oportunidadesDeRenovacao);

        for(Opportunity oportunidade: oportunidadesDeRenovacao) {
            oportunidade.Bypass_Validacao__c = false;
        }

        oppRepo.atualizar(oportunidadesDeRenovacao);
    }
}
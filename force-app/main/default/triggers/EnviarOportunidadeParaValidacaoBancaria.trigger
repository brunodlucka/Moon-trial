trigger EnviarOportunidadeParaValidacaoBancaria on EnviarOportunidadeParaValidacaoBancaria__e (after insert) {
    EnviarOppValidacaoBancariaUseCase.enviarOppParaValidacaoBancariaAsync(Trigger.new[0].OportunidadeId__c);
}
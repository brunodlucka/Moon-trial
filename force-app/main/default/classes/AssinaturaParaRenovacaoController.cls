/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 15/02/2022
 */
public class AssinaturaParaRenovacaoController {
    @InvocableMethod(label='AssinaturaParaRenovacaoController.executar' description='Atualizar a Assinatura Atual de acordo com a opção escolhida e criar uma nova assinatura')
    public static void executarFlow(List<FlowInput> inputs) {
        FlowInput input = inputs.get(0);
            SubscriptionRepository assinaturaRepo = new SubscriptionRepository();
            SBQQ__Subscription__c assinaturaAtual = assinaturaRepo.obterPorId(input.idAssinaturaAtual);
            SBQQ__Subscription__c assinaturaNova = assinaturaRepo.obterPorId(input.idAssinaturaNova);
            new AssinaturaParaRenovacaoUseCase(assinaturaAtual, assinaturaNova, input.assinaturaParaRenovacao, input.multaNaoCompensatoria, input.multaPermanenciaMinima, input.credito, input.idCaso, input.diariasAlteradas).executar();
    }

    public class FlowInput {
        @InvocableVariable(label='Assinatura para Renovação' description='Valor da PickList da Tela "Assinatura para Renovação"')
        public String assinaturaParaRenovacao;

        @InvocableVariable(label='idAssinaturaAtual' description='Id da Assinatura Original')
        public String idAssinaturaAtual;

        @InvocableVariable(label='idAssinaturaNova' description='Id da Assinatura Original')
        public String idAssinaturaNova;

        @InvocableVariable(label='idCaso' description='Id do caso principal')
        public String idCaso;

        @InvocableVariable(label='multaNaoCompensatoria' description='Multa Nao Compensatoria para atualização no caso')
        public Double multaNaoCompensatoria;

        @InvocableVariable(label='multaPermanenciaMinima' description='Multa Permanencia Mínima para atualização no caso')
        public Double multaPermanenciaMinima;

        @InvocableVariable(label='credito' description='Credito gerado para atualização no caso')
        public Double credito;

        @InvocableVariable(label='Diarias alteradas' description='Quando de diarias que sofrerao downgrade')
        public Integer diariasAlteradas;
    }
}
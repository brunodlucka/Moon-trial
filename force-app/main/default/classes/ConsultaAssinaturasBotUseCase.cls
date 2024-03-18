public class ConsultaAssinaturasBotUseCase {

    Id contaId;
    Account conta;
    SubscriptionRepository subscriptionRepo;

    public ConsultaAssinaturasBotUseCase(Account conta) {
        this.contaId = conta.Id;
        this.conta = conta;
        this.subscriptionRepo = new SubscriptionRepository();
    }

    public ConsultaAssinaturasBotUseCase(Id contaId) {
        this.contaId = contaId;
        this.subscriptionRepo = new SubscriptionRepository();
    }

    public DetalhesAssinatura consultar() {
        List<SBQQ__Subscription__c> subscriptions = this.subscriptionRepo.obterPor(this.contaId);

        DetalhesAssinatura detalhesAssinatura = new DetalhesAssinatura();
        detalhesAssinatura.converterDa(subscriptions);

        return detalhesAssinatura;
    }

    public class DetalhesAssinatura {
        public List<Assinatura> assinaturas;

        public DetalhesAssinatura() {
            this.assinaturas = new List<Assinatura>();
        }

        public void converterDa(List<SBQQ__Subscription__c> subscriptions) {
            for(SBQQ__Subscription__c sub : subscriptions) {
                Assinatura assinatura = new Assinatura();
                assinatura.id = sub.Id;
                assinatura.nome = sub.Name;
                assinatura.nomeProduto = sub.SBQQ__ProductName__c;
                assinatura.valorTotal = formatarPtBr(sub.Valor_Total_Liquido_da_Assinatura__c.format());
                assinatura.valorMensal = formatarPtBr(sub.Valor_Mensal_da_Assinatura__c.format());
                assinatura.quantidade = Integer.valueOf(sub.SBQQ__Quantity__c);
                assinatura.dataInicial = sub.SBQQ__StartDate__c.format().substringBefore(' ');
                assinatura.dataFinal = sub.SBQQ__EndDate__c.format().substringBefore(' ');

                this.assinaturas.add(assinatura);
            }
        }

        public String formatarPtBr(String valor) {
            String cents = valor.SubstringAfter(',');

            if(cents.length() == 0) {
                return 'R$ ' + valor + ',00';
            }

            if(cents.length() == 1) {
                cents = cents + '0';
            }
            valor = valor.substringBefore(',');

            return 'R$ ' + valor + ',' + cents;
        }
    }

    public class Assinatura {
        public String id;
        public String nome;
        public String nomeProduto;
        public String valorTotal;
        public String valorMensal;
        public Integer quantidade;
        public String dataInicial;
        public String dataFinal;
    }
}
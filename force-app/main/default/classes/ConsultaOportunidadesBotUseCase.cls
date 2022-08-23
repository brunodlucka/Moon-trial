public class ConsultaOportunidadesBotUseCase {

    OpportunityRepository opportunityRepo;

    public ConsultaOportunidadesBotUseCase() {
        this.opportunityRepo = new OpportunityRepository();
    }

    public DetalhesOportunidades consultarDa(Account conta) {
        List<Opportunity> opps = this.opportunityRepo.obterOportunidadesAbertasOuFechadasRecentementeDa(conta);
        DetalhesOportunidades detalhesOportunidades = new DetalhesOportunidades();
        detalhesOportunidades.converterDa(opps);

        return detalhesOportunidades;
    }

    public class DetalhesOportunidades {
        public List<Oportunidade> oportunidades;

        public DetalhesOportunidades() {
            this.oportunidades = new List<Oportunidade>();
        }

        public void converterDa(List<Opportunity> opps) {
            for(Opportunity opp : opps) {
                Oportunidade oportunidade = new Oportunidade();
                oportunidade.id = opp.Id;
                oportunidade.nome = opp.Name;
                oportunidade.fase = opp.StageName;
                oportunidade.tipoOportunidade = opp.Tipo_da_Oportunidade__c;
                oportunidade.valor = formatarPtBr(opp.SBQQ__PrimaryQuote__r.SBQQ__NetAmount__c.format());
                oportunidade.dataCriacao = opp.CreatedDate.format().substringBefore(' ');

                this.oportunidades.add(oportunidade);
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

    public class Oportunidade {
        public String id;
        public String nome;
        public String fase;
        public String tipoOportunidade;
        public String valor;
        public String dataCriacao;
    }
}
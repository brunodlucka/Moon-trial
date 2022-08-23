public class ConsultaCasosBotUseCase {

    CaseRepository caseRepo;

    public ConsultaCasosBotUseCase () {
        this.caseRepo = new CaseRepository();
    }

    public DetalhesCasosDTO consultarDa(Account conta) {
        List<Case> cases = this.caseRepo.obterCasosDeSegundoNivelAbertosOuFechadosRecentementeDa(conta, Date.today().addDays(-(ConfiguracaoEmpresaUtils.obterDiasParaBuscarCasosFinalizados())));
        DetalhesCasosDTO detalhesCasos = new DetalhesCasosDTO(); 
        detalhesCasos.converterDa(cases);

        return detalhesCasos;
    }

    public class DetalhesCasosDTO {
        public List<CasoDTO> casosDTO;

        public DetalhesCasosDTO() {
            this.casosDTO = new List<CasoDTO>();
        }

        public void converterDa(List<Case> cases) {
            for(Case caso : cases) {
                CasoDTO casoDTO = new CasoDTO();
                casoDTO.id = caso.Id;
                casoDTO.nome = caso.CaseNumber;
                casoDTO.protocolo = caso.Protocolo__r.Name;
                casoDTO.categoria = caso.Categoria__c;
                casoDTO.status = caso.Status;
                casoDTO.assunto = caso.Assunto__r.Name;
                casoDTO.dataCriacao = caso.CreatedDate.format().substringBefore(' ');
                casoDTO.dataFechamento = caso.isClosed ? caso.ClosedDate?.format().substringBefore(' ') : caso.Data_destino__c?.format().substringBefore(' ');
                if(String.isBlank(casoDTO.dataFechamento)) {
                    casoDTO.dataFechamento = '';
                }

                this.casosDTO.add(casoDTO);
            }
        }
    }

    public class CasoDTO {
        public String id;
        public String nome;
        public String protocolo;
        public String categoria;
        public String status;
        public String assunto;
        public String dataCriacao;
        public String dataFechamento;
    }
}